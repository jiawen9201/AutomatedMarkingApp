# Filename: user_account.py
# Description:
# This module handles user-level cleanup operations for the automated marking system.
# It includes a Cloud Function to delete a user account along with all associated
# quizzes, answer sheets (from Firestore), and files stored in Firebase Storage.

from firebase_vision_init import db, bucket

def delete_user_data(req):
    """
    Firebase callable function to delete a user's data, including:
    - Their Firestore user document
    - All quizzes and answer sheets (recursively)
    - All related files in Firebase Storage
    """
    try:
        userId = req.auth.uid
        if not userId:
            return {"success": False, "message": "Missing or invalid Authorization header"}
        
        user_ref = db.collection("users").document(userId)

        # Check if the user document exists
        if not user_ref.get().exists:
            return {"success": False, "message": "User not found."}

        # Recursively delete all subcollections (e.g., quizzes → answerSheets)
        delete_subcollections(user_ref)

        # Delete the user document itself
        user_ref.delete()

        # Delete user’s files from Firebase Storage
        delete_user_storage(userId)

        return {"success": True, "message": f"User {userId} deleted"}
    except Exception as e:
        return {"success": False, "message": str(e)}

def delete_subcollections(doc_ref):
    """
    Recursively deletes all subcollections under a given Firestore document.
    Used for deleting nested structures like:
    users/{userId}/quizzes/{quizId}/answerSheets/{sheetId}
    """
    collections = doc_ref.collections()
    for collection in collections:
        docs = collection.stream()
        for doc in docs:
            delete_subcollections(doc.reference) # Recursive call for nested subcollections
            doc.reference.delete() # Delete the document itself

def delete_user_storage(userId):
    """
    Deletes all files stored under the user’s directory in Firebase Storage:
    answer_sheets/{userId}/
    """
    blobs = bucket.list_blobs(prefix=f"answer_sheets/{userId}/")
    
    for blob in blobs:
        blob.delete()