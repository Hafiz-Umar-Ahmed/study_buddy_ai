# study_buddy_ai

##🚀 Overview

Study Buddy AI helps learners stay on track by generating detailed study timelines tailored to their needs.
Whether you upload a PDF course outline, provide a course name, or enter exact topics, the app uses Gemini LLM to build a structured, day-by-day schedule — complete with summaries, checklists, and notifications.

##✨ Features

- AI-Powered Scheduling – Generates timelines using Gemini LLM
- Multiple Input Modes:
- Upload a PDF (auto topic extraction)
- Enter course/module name (AI topic generation)
- Provide exact topics (further subdivided into subtopics)
- Reminders – Timely push notifications with flutter_local_notifications
- Multi-Course & Multi-Module Support
- Data Persistence – Secure cloud storage with Firebase
- Cross-Platform – Android & iOS with a single codebase
- Modular Architecture – Built using BLoC for scalability and clean separation of concerns
- Auth Options – Firebase email/password & Google authentication


https://github.com/user-attachments/assets/d5c249e9-a81a-4290-8fc6-eaa6dae1a923


##🛠 Tech Stack

###Layer	    -> Technology

Frontend      -> Flutter (Dart), BLoC State Management
Backend	      -> Python FastAPI
AI Model      -> Google Gemini API
Storage	      -> Firebase Firestore
Auth	        -> Firebase Auth, Google Sign-In
Notifications	-> flutter_local_notifications
Architecture	-> BLoC Structure

##📱 User Flow

1. Sign Up / Log In (Email or Google Auth)
2. Create a Course (e.g., "OOP") – Multiple courses allowed
3. Add Modules (e.g., Final Prep, Quiz Prep, Deep Dive)
4. Choose Topic Input Method:
5. pload PDF of course outline
6. Enter course/module name
7. Enter exact topics manually
8. Generate Timeline – Backend processes input, sends request to Gemini API, formats result, returns structured JSON to frontend
9. View Schedule – Detailed UI with dates, summaries (100–120 words each), checklists, and study days
10. Get Reminders – Notifications ensure you complete tasks on tim

##📂 Project Structure

```
study_buddy_ai/
├── lib/
│   ├── bloc/           # BLoC state management
│   ├── models/
|   ├── data/           # Data handling 
|        ├── data_provider/
|        ├── data_repository/

https://github.com/user-attachments/assets/6d88b79d-b8c4-41be-bc4f-1c312e0563aa



https://github.com/user-attachments/assets/f5dca727-0267-4e16-94b6-fbef25398ae6


│   ├── presentation/    # Presentation handling
│   ├── utils/
│   └── pubspec.yaml
│
├──assets/
│   ├──fonts/
│   └──images/
├── backend/               # FastAPI server
│   ├── main.py             # API entry point
│   ├── model_caller.py
│   ├── model_timeline.py
│   ├── model_parser.py
│   └──.env
│                   
└── README.md               # This file

```

##⚙️ Installation & Setup

###1️⃣ Backend Setup (FastAPI)

```pyhton Fast API
Clone repo
git clone https://github.com/yourusername/study-buddy-ai.git
cd study-buddy-ai/backend

Create virtual environment
python -m venv venv
source venv/bin/activate   # (Mac/Linux)
venv\Scripts\activate      # (Windows)

Install dependencies
pip install -r requirements.txt

Run server
uvicorn main:app --reload

```
### Frontend Setup

```Dart
# Install dependencies
flutter pub get

# Run on emulator/device
flutter run
```
