// File: text_strings.dart
// This file contains all the reusable text strings used across screens and components,
// supporting localization and consistent UI messaging throughout the app.

// Welcome Screen Text
const String welcomeScreenTitle = "Automated Marking Application";
const String welcomeScreenSubtitle =
    "Save your time by automating the marking of handwritten assessments.";

// Email Verification Screen
const String emailVerificationTitle = "Verify your email address";
const String emailVerificationSubtitle =
    "We have just sent an email verification link on your email. Please check email and click on the link to verify your Email address.\n\nIf not auto redirected after verification, click on the Continue button.";
const String continueEmailVerification = "Continue";
const String resendEmailLink = "Resend Email Link";
const String backToWelcomePage = "Back to Welcome Page";

// Forgot Password Screen
const String forgotPasswordTitle = "Forgot Password";
const String emailVerification = "Enter your registered Email to receive reset password link";
const String sendRequest = "Send Request";
const String backToLogin = "Back to Login";

// Login Screen Text
const String loginScreenTitle = "Welcome Back";
const String email = "Email";
const String password = "Password";
const String forgotPassword = "Forgot Password?";
const String login = "Log In";
const String or = "Or";
const String signInWithGoogle = "Sign-In With Google";
const String dontHaveAnAccount = "Don't have an Account? ";
const String signup = "Sign Up";

// Register Screen Text
const String signUpScreenTitle = "Create Your Account";
const String fullName = "Full Name";
const String confirmPassword = "Confirm Password";
const String alreadyHaveAnAccount = "Already have an Account? ";

// Homepage Screen
const String automark = "Automark";
const String newQuiz = "New Quiz";
const String noQuizCreatedSubtitle =
    "You have no quiz created.\n\nUse the + button at the top to add a new quiz and start marking.";
const String totalQuiz = "Total Quiz";
const String created = "Created:";
const String youAreOffline =
    "You are offline. The page will refresh automatically when you are back online.";
const String relatedQuiz = "Related Quiz";
const String searchByQuizTitle = "Search by quiz title";

// Settings Screen
const String settings = "Settings";
const String support = "Support";
const String darkMode = "Dark Mode";
const String brightMode = "Bright Mode";
const String systemDefault = "System Default";
const String appearance = "Appearance";
const String selectThemeMode = "Select theme mode";
const String logout = "Logout";
const String logoutConfirm = "Confirm to log out of your account?";
const String yes = "Yes";
const String no = "No";
const String accountInformation = "Account Information";
const String accountSecurity = "Account Security";

// Support Screen
const String supportScreenTitle = "Contact Us";
const String supportScreenSubtitle = "Reach support through";
const String guidelines = "Guidelines";
const String supportEmailAdress = "waiwen@graduate.utm.my";

// Account Information Screen
const String emailAddress = "Email Address";
const String accountCreatedOn = "Account Created On";

// Account Security Screen
const String deleteAccount = "Delete Account";
const String deleteAccountConfirm =
    "Are you sure you want to delete your account? This action cannot be undone.";
const String reauthentication = "Reauthentication";
const String changePassword = "Change Password";
const String changeEmail = "Change Email";

// Change Password Screen
const String currentPassword = "Current Password";
const String newPassword = "New Password";
const String passwordChangeDisabled =
    "Password change is disabled because you signed in with Google SSO.";

// Change Email Screen
const String emailChangeDisabled =
    "Email change is disabled because you signed in with Google SSO. If you want to change email, please add Email/Password Login to your account first.";
const String newEmail = "New Email";
const String addEmailPasswordLogin = "Add Email/Password Login";
const String addEmailPasswordLoginSubtitle =
    "Set up a password to enable email/password login for your account.";
const String confirm = "Confirm";

// Create New Quiz Screen
const String createNewQuiz = "Create New Quiz";
const String quizTitle = "Quiz Title";
const String numberOfQuestions = "Number of Questions";
const String answerKey = "Answer Key";
const String uploadAnswerScheme = "Upload Answer Scheme";
const String number = "No.";
const String answers = "Answers";
const String create = "Create";
const String uploadFileSubtitle =
    "Upload an Excel (.xlsx) file. For reliable results, edit and save using Microsoft Excel only. Other apps (like WPS) may cause issues.";
const String click = "Click";
const String here = "here";
const String uploadFileSubtitle2 =
    "to download the sample answer scheme template.";
const String chooseAFile = "Choose a File";
const String cancel = "Cancel";
const String ok = "OK";
const String fileUploadSuccess = "File uploaded successfully.";
const String fileUploadFail =
    "File must be in Microsoft Excel (.xlsx) format and follow the template.";
const String quizCreateSucess = "Quiz created successfully.";
const String quizCreateFail =
    "Quiz creation failed, please check the information entered.";
const String instructionForMultipleAnswersPerQuestion =
    "Separate multiple answers with commas, e.g., Option A, Option B, Option C.";

// Created Quiz Screen
const String details = "Details";
const String performMarking = "Perform Marking";
const String viewAnalysis = "View Analysis";
const String noAnswerSheetMarkedSubtitle =
    "You have no answer sheet marked.\n\nUse the 'Perform Marking' button above to start marking.";
const String totalAnswerSheet = "Total Answer Sheet";
const String name = "Name";
const String marks = "Marks";
const String selectImageToUpload = "Select the image upload method.";
const String captureUsingCamera = "Capture Using Camera";
const String chooseFromGallery = "Upload Multiple from Gallery";
const String markingResult = "Marking Result";
const String markAnotherPaper = "Mark Another Paper";
const String marked = "Marked:";
const String markingInProgress = "Marking in Progress";
const String relatedAnswerSheet = "Related Answer Sheet";
const String searchByStudentName = "Search by student name";

// View Analysis Screen
const String quizAnalysis = "Quiz Analysis";
const String exportReport = "Export Report";
const String exportReportSubtitle =
    "Select the report type and file format to download.";
const String export = "Export to Download";
const String chooseReportType = "Choose Report Type:";
const String summaryLabel = "Summary (Only overall scores)";
const String detailedLabel = "Detailed (Scores + per-question answers)";
const String chooseFileFormat = "Choose File Format:";
const String pdfLabel = "PDF";
const String excelLabel = "Excel (XLXS)";
const String totalSheets = "Total Sheets";
const String averageMarks = "Average Marks";
const String highestMarks = "Highest Marks";
const String lowestMarks = "Lowest Marks";
const String perQuestionAccuracyGraphLabel = "Per-Question Accuracy";
const String question = "Question";
const String percentageOfCorrect = "Percentage of Correct (%)";
const String marksDistributionGraphLabel = "Marks Distribution";
const String marksRange = "Marks Range";
const String numberOfStudents = "Number of Students";
const String generatingPreview = "Generating Preview";
const String generatingReport = "Generating Report";
const String preview = "Report Preview";
const String includeGraphs = "Include Graphs";

// Report Printing
const String questionsAnsweredCorrectly = "Questions Answered Correctly";
const String quizSummaryReportTitle = "Quiz Summary Report";
const String quizDetailedReportTitle = "Quiz Detailed Report";
const String generatedAt = "Generated At";

// Answer Sheet Details Screen
const String answerSheetDetails = "Answer Sheet Details";
const String deleteAnswerSheet = "Delete Answer Sheet";
const String deleteAnswerSheetSubtitle =
    "Are you sure you want to delete the answer sheet of ";

const String questionMark = "?";
const String delete = "Delete";
const String close = "Close";
const String open = "Open";
const String downloading = "Downloading";
const String instructionForMarkedAnswerSheet =
    "Green indicates a correct answer, red indicates a wrong answer, and (✓) means the answer was marked as forced correct.";

// Edit Answer Sheet Details Screen
const String editAnswerSheetDetails = "Edit Answer Sheet Details";
const String correctAnswer = "Correct Answer";
const String studentAnswer = "Student Answer";
const String answerPosition = "Answer's Position";
const String forceCorrect = "Force Correct";
const String edit = "Edit";
const String add = "Add";

// Quiz Details Screen
const String quizDetails = "Quiz Details";
const String editQuiz = "Edit Quiz";
const String editQuizDetails = "Edit Quiz Details";
const String deleteQuiz = "Delete Quiz";
const String deleteQuizSubtitle = "Are you sure you want to delete the quiz ";
const String thisActionCannotBeUndone = "This action cannot be undone.";

// Edit Quiz Details Screen
const String save = "Save";
const String quizUpdateSucess = "Quiz updated successfully.";
const String quizUpdateFail =
    "Quiz update failed, please check the information entered.";
