
# Attendance Management System using Wi-Fi and Face Recognition

A mobile-based attendance management system designed to simplify classroom attendance through lecture sessions, Wi-Fi verification and face recognition.

## Project Overview

The system provides separate interfaces for administrators, teachers and students. Teachers can manage lecture attendance sessions, while students can join eligible active lectures and complete the attendance verification workflow.

## Technology Stack

| Component | Technology |
|---|---|
| Mobile Application | Flutter, Dart |
| Backend | Python, FastAPI |
| Database | MySQL |
| API Communication | REST API |
| Face Recognition | Python-based verification module |
| Development Tools | Android Studio, VS Code |

## Main Modules

### 1. Admin Module
- Manage students and teachers
- Manage departments, courses and subjects
- Manage classrooms
- Configure Wi-Fi settings
- View and manage lecture sessions

### 2. Teacher Module
- View assigned subjects
- Create and manage lecture sessions
- Start and stop attendance sessions
- View session details
- Manage attendance records

### 3. Student Module
- Student registration and login
- View active lecture sessions
- Join eligible lecture sessions
- Face registration workflow
- Attendance history and summary

### 4. Attendance Verification
- Wi-Fi verification workflow
- Face verification workflow
- Session-based attendance management
- Manual attendance management by teachers

**Note:** Actual device-level Wi-Fi and face verification depend on the configured environment and verification implementation. Wi-Fi connectivity alone does not guarantee a student's physical location.

## Project Structure

```text
Mini-project/
│
├── attendance_system/
│   ├── android/
│   ├── lib/
│   │   ├── config/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── utils/
│   │   └── widgets/
│   ├── test/
│   ├── pubspec.yaml
│   └── README.md
│
├── backend/
│   ├── database/
│   │   └── ams_final.sql
│   ├── src/
│   │   ├── dependencies/
│   │   ├── repositories/
│   │   ├── routes/
│   │   ├── services/
│   │   ├── config.py
│   │   ├── database.py
│   │   ├── main.py
│   │   └── models.py
│   ├── .env.example
│   └── requirements.txt
│
└── README.md
```

## Installation and Setup

### Prerequisites

- Flutter SDK
- Android Studio
- Python 3.10 or compatible version
- MySQL Server
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/sumitchandariya-dev/attendance-management-system-wifi-face-recognition.git
```

### 2. Setup the Database

1. Create a MySQL database.
2. Import `backend/database/ams_final.sql`.
3. Configure your database credentials in `backend/.env`.

### 3. Setup the Backend

```bash
cd backend

python -m venv venv
```

Activate the virtual environment:

Windows:

```powershell
venv\Scripts\activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Create your `.env` file using `.env.example` as a reference and configure your database credentials and secret key.

Start the FastAPI server:

```bash
uvicorn src.main:app --reload
```

API documentation:

```text
http://127.0.0.1:8000/docs
```

### 4. Setup the Flutter Application

Open another terminal:

```bash
cd attendance_system

flutter pub get
```

Run on Android Emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

For a physical Android device, configure `API_BASE_URL` with your computer's accessible LAN IP address.

## Database

The project includes a MySQL database schema and fictional demonstration records.

The database includes tables for:

- Users and roles
- Students and teachers
- Departments, courses and subjects
- Classrooms and lecture sessions
- Attendance records and reports
- Face and Wi-Fi verification records
- Wi-Fi settings and attendance audit logs

## Project Limitations

1. Wi-Fi verification cannot guarantee exact physical location.
2. Face recognition accuracy may vary with lighting, camera quality and face angle.
3. Network connectivity is required for server communication.
4. Device compatibility may affect verification functionality.
5. Manual attendance remains available as an alternative.

## Future Enhancements

- Improve face verification reliability.
- Strengthen Wi-Fi-based attendance validation.
- Improve reporting and analytics.
- Enhance application security.
- Expand automated testing.

## Author

**Sumit Chandariya**

GitHub: [sumitchandariya-dev](https://github.com/sumitchandariya-dev)

## License

This project is available for educational and learning purposes. A formal license has not yet been added.
