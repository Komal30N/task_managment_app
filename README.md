# Project Management Web App

A full-stack, responsive Project Management application built to streamline team collaboration, task assignment, and progress tracking. 

## 🚀 Tech Stack

### Frontend (Mobile & Web)
* **Framework:** [Flutter](https://flutter.dev/)
* **Language:** Dart
* **State Management:** Provider
* **UI/UX:** Google Fonts (Poppins), Custom Themes (Glassmorphism, Light/Dark Modes)
* **Data Visualization:** `fl_chart` (Interactive Pie Charts & Progress Indicators)
* **Network:** `http` package for seamless REST API communication

### Backend (Server & API)
* **Framework:** [Django](https://www.djangoproject.com/)
* **API Layer:** [Django REST Framework (DRF)](https://www.django-rest-framework.org/)
* **Authentication:** JWT (JSON Web Tokens) via `djangorestframework-simplejwt`
* **Language:** Python 3
* **Architecture:** Model-View-ViewSet architecture with robust Router routing.

### Database
* **Database Management System:** MySQL
* **Relational Mapping:** Django ORM
* **Schema Highlights:** Complex relational mapping between Users, Projects, ProjectMembers, and Tasks.

## ✨ Key Features
* **Authentication:** Secure Signup/Login flow with JWT token persistence.
* **Role-Based Access Control (RBAC):** Distinct permissions for 'Admin' and 'Member' roles per project.
* **Project Workspaces:** Create projects, add team members, and manage your team.
* **Task Management:** Assign tasks, set due dates, and update statuses (Pending, In Progress, Completed).
* **Interactive Dashboard:** Live data visualization showing total tasks, completion ratios, and overdue alerts across all projects.
* **Smart Filtering:** Clickable metric tiles instantly filter your tasks.
* **Clean Architecture:** Fully scalable backend with a modular and responsive cross-platform frontend.

## 🛠️ Setup & Installation

### Backend Setup
1. Navigate to the `backend/` directory.
2. Create a virtual environment and activate it.
3. Install dependencies: `pip install django djangorestframework djangorestframework-simplejwt django-cors-headers mysqlclient`
4. Update `config/settings.py` with your local MySQL credentials.
5. Run migrations: `python manage.py migrate`
6. Start server: `python manage.py runserver`

### Frontend Setup
1. Navigate to the `frontend/` directory.
2. Install dependencies: `flutter pub get`
3. Make sure the backend is running on `localhost:8000`. (If running on Android emulator, the app automatically routes to `10.0.2.2`).
4. Run the app: `flutter run`
