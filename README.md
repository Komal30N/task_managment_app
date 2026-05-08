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

## Railway Deployment (Backend + Frontend)

Deploy this repository to Railway as two services in one Railway project:

1. **backend** service (Django API)
2. **frontend** service (Flutter web static site)

### 1) Backend Service (Django)

In Railway, create a new service from this repo and set the root directory to `backend`.

Add these environment variables in the backend service:

- `DJANGO_SECRET_KEY`: a strong random secret
- `DJANGO_DEBUG`: `False`
- `DJANGO_ALLOWED_HOSTS`: backend Railway domain, for example `my-backend.up.railway.app`
- `CORS_ALLOWED_ORIGINS`: frontend URL, for example `https://my-frontend.up.railway.app`
- `CSRF_TRUSTED_ORIGINS`: frontend URL, for example `https://my-frontend.up.railway.app`
- `DATABASE_URL`: from Railway PostgreSQL plugin
- `DATABASE_SSL_REQUIRE`: `true`

Then attach a Railway PostgreSQL database plugin and reference its `DATABASE_URL` in this backend service.

### 2) Frontend Service (Flutter Web)

Create a second Railway service from the same repo and set the root directory to `frontend`.

Add this environment variable in the frontend service:

- `API_BASE_URL`: full backend API base URL, for example `https://my-backend.up.railway.app/api`

The frontend Docker build uses this value at build time.

### 3) Deploy Order

1. Deploy backend first and copy its public Railway URL.
2. Set frontend `API_BASE_URL` to that backend URL + `/api`.
3. Redeploy frontend.

### 4) Verify

- Open frontend Railway URL.
- Create a user, log in, and verify dashboard/projects/tasks endpoints.
- If browser shows CORS/CSRF errors, confirm backend `CORS_ALLOWED_ORIGINS` and `CSRF_TRUSTED_ORIGINS` exactly match the frontend origin.
