# 🤖 Automark - Automated Marking App

> A Flutter-based mobile application that **automates the marking process of handwritten SPM English listening assessments** by combining image processing techniques and Handwritten Text Recognition (HTR).

---

## 📱 Overview

Manual assessment marking is time-consuming and may introduce human errors, especially during busy examination periods.

Automark aims to reduce teachers' marking workload by automating the processing, recognition, and marking of handwritten student answer sheets while allowing teachers to review and correct results when necessary.

The application supports:

- 👩‍🏫 Creating quizzes, uploading answer schemes, and performing automated marking
- 📝 Recognizing handwritten answers through image processing and HTR
- 📊 Managing student results, performance analysis, and report generation

The system was developed as a Final Year Project to explore the use of computer vision techniques in educational assessment automation.

---

## 🎬 Demo

### 📱 Mobile Application Demo

[![Automark Demo](https://img.youtube.com/vi/DVBZ6BLH1Ag/0.jpg)](https://www.youtube.com/watch?v=DVBZ6BLH1Ag)

The video showcases the complete workflow from quiz creation, answer scheme upload, automated marking, result review, and report export.

---

## ✨ Features

### 👤 User Account Management

- 🔐 User registration and login
- 🔑 Password reset
- 🔗 Google Sign-In support
- 👤 Profile management
- 🗑️ Account deletion with associated data removal

---

### 📝 Quiz Management

- ➕ Create new quizzes
- 📄 Upload answer schemes using Excel files as marking references
- ✏️ Update quiz information
- 🗑️ Delete quizzes

---

### 🤖 Automated Marking

- 📷 Capture answer sheet images using camera
- 🖼️ Upload answer sheet images from gallery
- 📚 Support batch image uploads
- ✍️ Extract handwritten answers automatically
- ✅ Compare recognized answers with answer schemes
- 📝 Display marking results with detected answers
- 👩‍🏫 Allow teachers to review and manually correct marking results when necessary

---

### 🧠 Handwritten Recognition Pipeline

The automated marking process consists of several stages:

```text
Student Answer Sheet Image

          ↓

Image Pre-processing
(OpenCV)

          ↓

Text Segmentation

          ↓

Handwritten Text Recognition
(Google Cloud Vision API)

          ↓

Post-processing

          ↓

Answer Matching

          ↓

Score Generation
```

#### Image Processing Techniques

Implemented preprocessing steps:

- ⚫ Adaptive thresholding (binarization)
- 📐 De-skewing using edge detection and Hough Line Transform
- 📏 Rule-line removal
- 🔗 Morphological closing for reconnecting broken strokes
- ✂️ Projection profile-based segmentation

---

### 📊 Student Results Management

- 👨‍🎓 Store marked student results
- 📄 View detailed answer sheet information
- ✏️ Edit student information and scores
- 🗑️ Delete marking records

---

### 📈 Performance Analysis & Export

The application provides:

- 📊 Average score
- 🏆 Highest and lowest marks
- 📌 Question accuracy analysis
- 📈 Mark distribution visualization
- 📄 Export results as PDF
- 📊 Export results as Excel

---

## 🏗️ System Architecture

<p align="center">
  <img src="architecture.png" alt="System Architecture" width="700">
</p>

---

## 🛠️ Technology Stack

### 📱 Mobile Application

- Flutter
- Dart

### 🔥 Backend Services

- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Firebase Functions

### 🧠 Image Processing & Recognition

- Python
- OpenCV
- Google Cloud Vision API

### 📦 Data Processing

- Excel file processing
- PDF report generation

---

## 🧪 Evaluation

A **heuristic evaluation based on Nielsen's usability heuristics** was conducted with 3 secondary school English teachers to evaluate the usability of Automark.

The 10 Nielsen usability heuristics were adapted into interview questions to collect user feedback during application testing. Teachers were observed while completing key tasks and provided feedback regarding the usability and functionality of Automark.

The evaluation involved key tasks including:
- Creating quizzes
- Uploading answer schemes
- Performing automated marking
- Reviewing marking results
- Exporting reports

All evaluators were able to complete the required tasks during testing. Feedback indicated that automated marking, result analysis, and report export features were useful in improving the efficiency of English listening assessment marking.

---

## 📂 Project Structure

```text
Automark

├── android                 # Android application
│
├── assets                  # Images and resources
│
├── functions               # Backend processing functions
│   ├── *.py
│   └── requirements.txt
│
├── lib                     # Flutter application source
│
├── pubspec.yaml            # Flutter dependencies
│
└── README.md
```

---

## 🔐 Configuration Notice

Sensitive configuration files and external service credentials have been removed from this repository.

This includes:

- Firebase configuration files
- Google Cloud service credentials
- API keys

The repository contains the application source code and project structure for demonstration purposes.

Additional configuration is required to connect external services.

---

## 🚀 Setup

### Requirements

- Flutter SDK
- Android Studio
- Android device/emulator

> 📱 Currently tested and developed for Android devices only.

### ⬇️ Installation

Clone the repository:
```bash 
git clone <repository>
cd automark
```

Install dependencies:
```bash 
flutter pub get
```

Run the application:
```bash 
flutter run
```

---

## ⚠️ Limitations

The current implementation has several limitations:

- Handwriting variations may affect recognition accuracy
- HTR errors may occur due to variations in handwriting styles or unclear handwriting
- Image quality and lighting conditions influence recognition results
- Current post-processing relies on predefined correction rules
- Processing time may increase for multiple answer sheets

---

## 🔮 Future Improvements

Possible improvements include:

- 🧠 Explore custom handwriting recognition models for improved accuracy
- 📱 Improve mobile-side image processing efficiency
- ⚡ Optimize marking processing time
- 📄 Improve report formatting based on examination structure
- 🖥️ Develop desktop/web version for easier result analysis

---

## 👤 Author

**Wai Jia Wen**

* 🐙 GitHub: https://github.com/jiawen9201
* 💼 LinkedIn: https://www.linkedin.com/in/jia-wen-wai/

---

## 📄 License

This project is intended for **academic and portfolio use**.