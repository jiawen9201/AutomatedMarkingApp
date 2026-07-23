# Filename: ocr.py
# Description:
# This module handles the full pipeline for automated marking of handwritten answer sheets.
# It includes Firebase integration, image preprocessing using OpenCV, handwriting OCR using
# Google Cloud Vision API, answer extraction, strict answer matching, and data storage in Firestore.

import string
import tempfile
import cv2
import numpy as np
import math
import base64
import io
from google.cloud import vision_v1
import re
from firebase_admin import firestore
from firebase_vision_init import db, bucket

###############################
# Cloud Functions Entry Points #
###############################

def perform_marking(req):
    """
    Firebase callable function that processes a base64-encoded image of a handwritten answer sheet,
    performs OCR, matches answers with the answer scheme, and stores results in Firestore.
    """
    try:
        userId = req.auth.uid
        if not userId:
            return {"success": False, "message": "Missing or invalid Authorization header"}

        # Expect base64-encoded image in JSON and quiz ID
        quizId = req.data.get('quizId')
        image_b64 = req.data.get('image')
        if not quizId or not image_b64:
            return {"success": False, "message": "Answer sheet image and Quiz ID are required."}
        
        image_bytes = base64.b64decode(image_b64)

        # Fetch quiz from Firebase
        quiz = fetch_quiz(userId, quizId)
        if not quiz:
            return {"success": False, "message": "Quiz not found."}

        # Write the image to a temporary file
        with tempfile.NamedTemporaryFile(suffix=".jpg", delete=False) as tmp:
            tmp.write(image_bytes)
            tmp_path = tmp.name

        # Preprocessing
        oriImage, image, image_height, image_width = load_image(tmp_path)
        image = binarize_image(image)
        image, oriImage = deskew_image(image, oriImage)
        image = remove_lines(image)
        image = reconnect_vertical_parts(image)
        image, left_offset = crop_to_text_columns(image)
        segments = horizontal_projection_profile(image, left_offset)

        if len(segments) == 0:
            return {"success": False, "message": "No segments detected in the answer sheet."}
        
        # OCR + Grouping
        all_grouped = []
        for idx, segment_data in enumerate(segments):
            segment = segment_data["image"]
            bbox = segment_data["bbox"]
            segment_for_ocr = cv2.bitwise_not(segment)
            words = ocr_google(segment_for_ocr)
            grouped_text = group_words_into_lines(words, bbox, image_height, image_width)
            all_grouped.append(grouped_text)
        
        # Extract student name and answers
        studentName, answers = clean_and_extract_name_answers(all_grouped)
        studentName= studentName.strip() if studentName and studentName.strip() else "No Name"

        # Match answers with answer key
        matching_results, marks = match_answers_strictly(quiz["answerKey"], answers)
        
        # Save results
        sheetID = save_to_firestore(userId, quizId, oriImage, studentName, matching_results, marks)
        return {"success": True, "message": "Answer sheet marked successfully", "sheetID": sheetID}

    except Exception as e:
        return {"success": False, "message": str(e)}

def remark_answer_sheet(req):
    """
    Firebase callable function to re-mark all answer sheets under a given quiz
    using the latest answer scheme.
    """
    try:
        userId = req.auth.uid
        if not userId:
            return {"success": False, "message": "Missing or invalid Authorization header"}

        quizId = req.data.get('quizId')
        if not quizId:
            return {"success": False, "message": "Quiz ID is required."}

        # Fetch updated quiz/answer scheme
        quiz = fetch_quiz(userId, quizId)
        if not quiz or 'answerKey' not in quiz:
            return {"success": False, "message": "Quiz or answer scheme not found."}
        answer_key = quiz['answerKey']

        # Fetch all answer sheets under the quiz
        answer_sheets_ref = db.collection("users").document(userId).collection("quizzes").document(quizId).collection("answerSheets")
        answer_sheets = answer_sheets_ref.stream()

        batch = db.batch()

        for doc in answer_sheets:
            sheet_data = doc.to_dict()
            if 'answers' not in sheet_data or 'studentName' not in sheet_data or 'sheetImage' not in sheet_data:
                continue  # Skip malformed entries

            student_answers = sheet_data['answers']

            # Re-evaluate with fuzzy logic
            updated_answers, score = match_answers_strictly(answer_key, student_answers)

            # Update the document in Firestore
            batch.update(doc.reference, {
                "answers": updated_answers,
                "marks": score
            })

        batch.commit()

        return {"success": True, "message": f"All answer sheets for quiz {quizId} re-marked."}

    except Exception as e:
        return {"success": False, "message": str(e)}

########################
# Preprocessing Module #
########################

def load_image(image_path):
    """Loads an image in color and grayscale. Returns both versions and their dimensions."""
    color_image = cv2.imread(image_path, cv2.IMREAD_COLOR)
    gray_image = cv2.cvtColor(color_image, cv2.COLOR_BGR2GRAY)
    image_height, image_width = gray_image.shape[:2]
    return color_image, gray_image, image_height, image_width

def binarize_image(image):
    """Binarizes the image using adaptive thresholding (inverted)."""
    return cv2.adaptiveThreshold(image, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C, 
                                 cv2.THRESH_BINARY_INV, 15, 21)  # Inverted for better line removal

def deskew_image(image, oriImage):
    """Corrects image skew using horizontal Hough Line detection."""
    edges = cv2.Canny(image, 50, 150, apertureSize=3)
    lines = cv2.HoughLines(edges, 1, np.pi / 180, 150)

    angles = []

    if lines is not None:
        for rho, theta in lines[:, 0]:
            angle = math.degrees(theta)
            if 80 < angle < 100:  # focus only on near-horizontal lines
                angles.append(angle - 90)

        if angles:
            median_angle = np.median(angles)
            (h, w) = image.shape
            center = (w // 2, h // 2)
            M = cv2.getRotationMatrix2D(center, median_angle, 1.0)
            image = cv2.warpAffine(image, M, (w, h), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
            oriImage = cv2.warpAffine(oriImage, M, (w, h), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    
    return image, oriImage

def remove_lines(image):
    """Removes long straight lines using morphological operations."""
    h, w = image.shape

    # Detect horizontal lines
    horizontal_kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (w // 25, 1))
    detect_horizontal = cv2.morphologyEx(image, cv2.MORPH_OPEN, horizontal_kernel, iterations=1)

    # Detect vertical lines
    vertical_kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (1, h // 25))
    detect_vertical = cv2.morphologyEx(image, cv2.MORPH_OPEN, vertical_kernel, iterations=1)

    # Combine line detections
    line_mask = cv2.bitwise_or(detect_horizontal, detect_vertical)
    result = cv2.subtract(image, line_mask)

    return result

def reconnect_vertical_parts(image):
    """Reconnects vertically broken characters using morphological closing."""
    kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (1, 3))  # (width=1, height=3)
    closed = cv2.morphologyEx(image, cv2.MORPH_CLOSE, kernel, iterations=1)
    return closed

def crop_to_text_columns(image, extra_space=20):
    """Detects text column range and crops the image horizontally."""
    projection = np.sum(image, axis=0)
    smooth_proj = np.convolve(projection, np.ones(15) / 15, mode='same')
    threshold = np.max(smooth_proj) * 0.05

    is_text = smooth_proj > threshold
    indices = np.where(is_text)[0]

    if len(indices) == 0:
        return image, 0  # No text detected, return full image bounds

    start = max(0, indices[0] - extra_space)
    end = min(image.shape[1], indices[-1] + extra_space)

    cropped = image[:, start:end]
    return cropped, start

def horizontal_projection_profile(image, left_offset, padding=10):
    """Segments the image into horizontal blocks (lines of text) using projection profile."""
    projection = np.sum(image, axis=1)
    
    smooth_proj = np.convolve(projection, np.ones(15)/15, mode='same')
    threshold = np.max(smooth_proj) * 0.05
    is_blank = smooth_proj < threshold
    
    segments = []
    start = None
    for i, val in enumerate(is_blank):
        if not val and start is None:
            start = i
        elif val and start is not None:
            MIN_LINE_HEIGHT = 10
            if i - start > MIN_LINE_HEIGHT:
                top = max(0, start - padding)
                bottom = min(image.shape[0], i + padding)
                segment = image[top:bottom, :]
                bbox = {
                    "top": int(top),
                    "bottom": int(bottom),
                    "left": left_offset,
                    "right": int(image.shape[1]) + left_offset
                }
                segments.append({"image": segment, "bbox": bbox})
            start = None

    if start is not None and (len(image) - start > 10):
        top = max(0, start - padding)
        bottom = image.shape[0]
        segment = image[top:bottom, :]
        bbox = {
            "top": int(top),
            "bottom": int(bottom),
            "left": left_offset,
            "right": int(image.shape[1]) + left_offset
        }
        segments.append({"image": segment, "bbox": bbox})

    return segments

########################
# OCR and Text Parsing #
########################

# OCR client init
client = vision_v1.ImageAnnotatorClient()

def ocr_google(image):
    """Uses Google Cloud Vision API to extract handwritten words and bounding boxes."""
    # Convert the OpenCV image to a format Google OCR can understand
    _, encoded_image = cv2.imencode('.png', image)
    content = encoded_image.tobytes()

    # Create an Image object for Google Vision
    image = vision_v1.Image(content=content)

    image_context = vision_v1.ImageContext(
        language_hints=['en'],  # Adjust language as needed
    )

    # Call the Google Cloud Vision API
    response = client.document_text_detection(image=image, image_context=image_context)
    
    # Handle errors
    if response.error.message:
        raise Exception(f"Google Vision API Error: {response.error.message}")
    
    result = []

    for page in response.full_text_annotation.pages:
        for block in page.blocks:
            for paragraph in block.paragraphs:
                for word in paragraph.words:
                    word_text = ''.join([symbol.text for symbol in word.symbols])
                    vertices = [(v.x, v.y) for v in word.bounding_box.vertices]

                    result.append({
                        "text": word_text,
                        "bounding_box": vertices
                    })

    return result

def group_words_into_lines(words, bbox, image_height, image_width, vertical_center_thresh=0.5, horizontal_gap_multiplier=3.5):
    """Groups OCR words into logical lines based on alignment and spacing."""
    segment_left = bbox['left']
    segment_top = bbox['top']

    heights, widths = [], []
    for word in words:
        xs = [pt[0] for pt in word['bounding_box']]
        ys = [pt[1] for pt in word['bounding_box']]
        widths.append(max(xs) - min(xs))
        heights.append(max(ys) - min(ys))
    med_height = np.median(heights) if heights else 1
    med_width = np.median(widths) if widths else 1
    words.sort(key=lambda w: (min(pt[0] for pt in w['bounding_box'])))

    lines = []
    used = set()

    for i, word1 in enumerate(words):
        if i in used:
            continue

        line_words = [word1]
        used.add(i)

        bbox1 = word1['bounding_box']
        right_edge = max(pt[0] for pt in bbox1)
        center1 = (min(pt[1] for pt in bbox1) + max(pt[1] for pt in bbox1)) / 2

        added = True
        while added:
            added = False
            for j, word2 in enumerate(words):
                if j in used:
                    continue

                bbox2 = word2['bounding_box']
                left2 = min(pt[0] for pt in bbox2)
                center2 = (min(pt[1] for pt in bbox2) + max(pt[1] for pt in bbox2)) / 2

                vertical_distance = abs(center1 - center2)

                if vertical_distance <= med_height * vertical_center_thresh:
                    gap = left2 - right_edge
                    if gap <= med_width * horizontal_gap_multiplier:
                        line_words.append(word2)
                        used.add(j)

                        right_edge = max(right_edge, max(pt[0] for pt in bbox2))
                        center1 = (center1 + center2) / 2
                        added = True

        # Sort words left to right
        line_words.sort(key=lambda w: min(pt[0] for pt in w['bounding_box']))
        combined_text = ' '.join(w['text'] for w in line_words)

        all_x = [pt[0] for w in line_words for pt in w['bounding_box']]
        all_y = [pt[1] for w in line_words for pt in w['bounding_box']]
        min_x, max_x = min(all_x), max(all_x)
        min_y, max_y = min(all_y), max(all_y)

        combined_bbox = {
            "top": (min_y + segment_top) / image_height,
            "bottom": (max_y + segment_top) / image_height,
            "left": (min_x + segment_left) / image_width,
            "right": (max_x + segment_left) / image_width,
        }

        lines.append({"text": combined_text, "bounding_box": combined_bbox})

    return merge_open_ended_lines(lines)

def merge_open_ended_lines(lines):
    """Merges question numbers like '30.' with the next line if separated."""
    merged = []
    i = 0
    while i < len(lines):
        line = lines[i]
        if re.match(r'\d+\.\s*$', line['text']) and i + 1 < len(lines):
            next_line = lines[i + 1]

            # Merge text and bounding boxes
            new_text = line['text'] + ' ' + next_line['text']
            new_bbox = {
                "top": min(line['bounding_box']['top'], next_line['bounding_box']['top']),
                "bottom": max(line['bounding_box']['bottom'], next_line['bounding_box']['bottom']),
                "left": min(line['bounding_box']['left'], next_line['bounding_box']['left']),
                "right": max(line['bounding_box']['right'], next_line['bounding_box']['right']),
            }
            merged.append({"text": new_text, "bounding_box": new_bbox})
            i += 2
        else:
            merged.append(line)
            i += 1
    return merged

def clean_text(raw_text):
    """Removes unwanted characters from OCR output text."""
    cleaned_text = re.sub(r'[^a-zA-Z0-9\s\.\(\)\[\]\-]', '', raw_text)
    return cleaned_text

def normalize_question_number_prefix(text):
    """Fixes common misread question numbers and formatting artifacts."""
    substitutions = {
        'i': '1', 'I': '1', 'l': '1', 'L': '1',
        's': '5', 'S': '5'
    }

    # Step 1: Fix misread characters at the start like "l C" or "i B"
    match = re.match(r'^\s*([iIlLsS])[\.\:\-\)\]]?\s+(.+)', text)
    if match:
        digit_guess = substitutions.get(match.group(1), match.group(1))
        rest = match.group(2).strip()
        text = f"{digit_guess} {rest}"

    # Step 2: Remove noise before number
    text = re.sub(r'^[^\d]*\s*[\.\:\-\)\]\(\[\}]*\s*(\d{1,3}.*)', r'\1', text)

    # Step 3: Remove all punctuation blocks between number and answer (handles "5 ) . A", "9 . ) B")
    text = re.sub(r'(\d{1,3})(?:\s*[\.\:\-\)\]\(\[\}]+\s*)+([A-Za-z])', r'\1 \2', text)

    # Step 4: Handle decimal like 9.1B → 9 B
    text = re.sub(r'\b(\d{1,3})\.\d+\s*([A-Za-z])', r'\1 \2', text)

    # Step 5: Final cleanup: trailing junk
    text = re.sub(r'(\d{1,3})\s*[\.\:\-\)\]\(\[\}]+$', r'\1', text)

    return text.strip()

def fix_dot_zero_confusion(text):
    """Fixes confusion between '.0' and 'O' in answers like '15.0'."""
    return re.sub(r'\b(\d+)\.0\b', r'\1. O', text)

def clean_and_extract_name_answers(grouped_segments):
    """
    Extracts student name and answer entries from grouped OCR segments.
    Returns: (student name, list of answer objects).
    """
    name = None
    answers = []
    seen_ids = set()  # Keep track of seen question IDs

    # Precompiled improved answer pattern
    answer_pattern = re.compile(
        r'^\s*[\[\(]?\s*(\d{1,3})\s*[\.\:\-\)\]]?\s*([A-Za-z].*)\s*$',
        re.IGNORECASE
    )


    for segment in grouped_segments:
        for entry in segment:
            raw_text = entry['text'].strip()
            cleaned_text = clean_text(raw_text)
            text = fix_dot_zero_confusion(cleaned_text)

            bbox = entry['bounding_box']

            # Extract name
            if not name and re.search(r'\bname\b', text, re.IGNORECASE):
                name_match = re.search(r'name\s*[:\-]?\s*(.+)', text, re.IGNORECASE)
                if name_match:
                    raw_name = name_match.group(1).strip()

                    # Keep only alphanumeric words (letters + digits), remove symbols/punctuation
                    name = raw_name.translate(str.maketrans('', '', string.punctuation))

            # Match against improved pattern
            corrected_text = normalize_question_number_prefix(text)
            match = answer_pattern.match(corrected_text)
            if match:
                ans_id = match.group(1)
                if ans_id.isdigit() and ans_id not in seen_ids:
                    seen_ids.add(ans_id)  # Mark as seen
                    ans_raw = match.group(2) or ""
                    first_word = ans_raw.strip().split()[0] if ans_raw.strip() else ""
                    punct_to_remove = string.punctuation.replace('-', '')  # remove all except hyphen
                    first_word = first_word.translate(str.maketrans('', '', punct_to_remove))
                    if first_word and ans_id not in {a["ansID"] for a in answers}:
                        answers.append({
                            "ansID": int(ans_id),
                            "ans": first_word,
                            "correct": False,
                            "bbx": bbox
                        })

    answers.sort(key=lambda x: int(x["ansID"]))
    return name, answers

######################
# Matching & Storage #
######################

def fetch_quiz(userId, quizId):
    """Fetches quiz document from Firestore."""
    try:
        doc = db.collection("users").document(userId).collection("quizzes").document(quizId).get()
        
        if doc.exists:
            return doc.to_dict()  # Return answer scheme
        else:
            return None
    except Exception as e:
        return None

def match_answers_strictly(answer_key, student_answers):
    """Compares student answers with correct answers (case-insensitive exact match)."""
    correct_count = 0  # Initialize counter for correct answers
    updated_answers = []

    for key in answer_key:
        ans_id = key['ansID']
        correct_ans_list = key['ans']

        # Find the student answer for this question
        student_answer = next((ans for ans in student_answers if ans['ansID'] == ans_id), None)

        if student_answer:
            student_ans = student_answer['ans'].strip().lower() if student_answer['ans'] else ''
            is_correct = False

            # If the student's answer is not empty, check exact match ignoring case
            if student_ans:
                # Check if any correct answer matches exactly (case insensitive)
                is_correct = any(student_ans == correct.lower() for correct in correct_ans_list)

            student_answer['correct'] = is_correct
            if is_correct:
                correct_count += 1
            updated_answers.append(student_answer)
        else:
            # If no answer provided, mark incorrect
            updated_answers.append({
                'ansID': ans_id,
                'ans': '',
                'correct': False
            })

    return updated_answers, correct_count

def upload_image_to_storage(image_bytes, userId, quizId, answerSheetId):
    """Uploads processed image to Firebase Storage and returns the public URL."""
    blob_path = f'answer_sheets/{userId}/{quizId}/{answerSheetId}.jpg'
    blob = bucket.blob(blob_path)

    # Upload image content
    blob.upload_from_string(image_bytes.getvalue(), content_type='image/jpg')

    # Make it publicly accessible (or set appropriate access rules)
    blob.make_public()

    return blob.public_url

def save_to_firestore(userId, quizId, image, student_name, matching_results, score):
    """Saves marking result to Firestore with uploaded image URL and metadata."""
    doc_ref = db.collection("users").document(userId).collection("quizzes").document(quizId).collection("answerSheets").document()
    _, buffer = cv2.imencode(".jpg", image)
    image_bytes = io.BytesIO(buffer)
    image_url = upload_image_to_storage(image_bytes, userId, quizId, doc_ref.id)

    sheet_data = {
        "studentName": student_name,
        "numOfAnswer": len(matching_results),
        "marks": score,
        "sheetImage": image_url,
        "createdAt": firestore.SERVER_TIMESTAMP,
        "answers": matching_results
    }

    doc_ref.set(sheet_data)

    return doc_ref.id