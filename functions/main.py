# Filename: main.py
# Description:
# This is the main entry point for the Firebase Cloud Functions written in Python.
# It registers callable HTTPS functions for user account deletion, quiz deletion,
# performing automated marking, and remarking answer sheets.
# These functions can be invoked from the frontend via Firebase Callable Functions.

from firebase_functions import https_fn  # type: ignore
from user_account import delete_user_data
from quiz import delete_quiz_data
from ocr import perform_marking, remark_answer_sheet

###### delete user account ######
# Registers a callable function to delete a user’s Firestore and storage data
delete_user_data = https_fn.on_call()(delete_user_data)

###### delete quiz ######
# Registers a callable function to delete a quiz and its related Firestore records
delete_quiz_data = https_fn.on_call()(delete_quiz_data)

###### perform marking ######
# Registers a callable function that processes an answer sheet and performs OCR-based marking
perform_marking = https_fn.on_call()(perform_marking)

###### remark answer sheet ######
# Registers a callable function to reprocess and re-mark an existing answer sheet
remark_answer_sheet = https_fn.on_call()(remark_answer_sheet)
