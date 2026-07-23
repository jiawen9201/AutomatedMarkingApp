# Filename: quiz.py
# Description:
# This module handles quiz-level operations for the automated marking system.
# It includes a Cloud Function to delete a quiz and its associated answer sheets
# from both Firestore and Firebase Storage.

from firebase_vision_init import db, bucket
from user_account import delete_subcollections

def delete_quiz_data(req):
    """
    Firebase callable function to delete a quiz, including:
    - Its Firestore document
    - Its answerSheets subcollection
    - Its associated image files in Firebase Storage
    """
    try:
        userId = req.auth.uid
        if not userId:
            return {"success": False, "message": "Missing or invalid Authorization header"}

        quizId = req.data.get('quizId')
        if not quizId:
            return {"success": False, "message": "Quiz ID is required."}

        # Reference to the quiz document
        quiz_ref = db.collection("users").document(userId).collection("quizzes").document(quizId)

        # Check if quiz exists
        if not quiz_ref.get().exists:
            return {"success": False, "message": "Quiz not found."}

        # Recursively delete all subcollections (e.g., answerSheets)
        delete_subcollections(quiz_ref)

        # Delete the main quiz document
        quiz_ref.delete()

        # Delete any related images from Firebase Storage
        delete_quiz_storage(userId, quizId)

        return {"success": True, "message": f"Quiz {quizId} deleted"}

    except Exception as e:
        return {"success": False, "message": str(e)}

def delete_quiz_storage(userId, quizId):
    """
    Deletes all image files stored in Firebase Storage under:
    answer_sheets/{userId}/{quizId}/
    """
    blobs = bucket.list_blobs(prefix=f"answer_sheets/{userId}/{quizId}/")  # Adjust path if needed

    for blob in blobs:
        blob.delete()
