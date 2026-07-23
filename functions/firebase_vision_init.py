# Filename: firebase_vision_init.py
# Description:
# This script initializes Firebase Admin SDK for use in a Python backend system.
# It sets up Firestore for database access and Firebase Storage for file operations.
# This is typically used in conjunction with Cloud Functions for OCR processing
# and other backend tasks related to automated answer sheet marking.

from firebase_admin import credentials, firestore, storage, initialize_app
import firebase_admin
import os

# Set the environment variable to specify the path for Google Vision API credentials
os.environ['GOOGLE_APPLICATION_CREDENTIALS'] = r'your_Google_Vision_API_credentials.json'

# Get the absolute path of the current directory
current_dir = os.path.dirname(os.path.abspath(__file__))

# Construct the correct path to the Firebase Admin SDK service account key file
service_account_path = os.path.join(current_dir, "your_key_file.json")

# Check if the service account file exists before proceeding
if not os.path.exists(service_account_path):
    raise FileNotFoundError(f"Service account file not found: {service_account_path}")

# Initialize the Firebase Admin SDK only if it's not already initialized
if not firebase_admin._apps:
    cred = credentials.Certificate(service_account_path)
    initialize_app(cred, {
        'storageBucket': 'your_bucket_id.firebasestorage.app'
    })

# Create Firestore database client
db = firestore.client()

# Create Firebase Storage bucket reference
bucket = storage.bucket()