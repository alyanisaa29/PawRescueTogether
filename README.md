# 🐾 Paw Rescue Together

## Project Overview

Paw Rescue Together is a mobile application developed to support
animal rescue efforts. The application allows users to report
animals in need, view rescue cases through an interactive map
and monitor rescue progress.

The system consists of a Flutter mobile application, a Laravel
backend, a MySQL database and a web-based administration portal.

## Course Information

- Course: ICT602 – Mobile Technology
- Programme: Bachelor of Computer Science (Hons.)
  Netcentric Computing (CS251)
- Institution: Universiti Teknologi MARA (UiTM)

## Application Features

### Mobile Application

- User authentication and login session management
- Current GPS location detection
- Animal rescue report submission
- Photograph upload
- Interactive OpenStreetMap rescue map
- Rescue case markers and status indicators
- Case filtering and automatic map refresh
- Detailed animal rescue case information
- User profile and personal report statistics
- About page and developer information
- Logout functionality

### Administration Portal

- Administrator authentication
- Administrative dashboard
- Animal rescue report management
- Report filtering and status updates
- Shelter and rescue centre management

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Mobile application programming |
| Laravel | Backend development and REST API |
| PHP | Server-side programming |
| MySQL | Database management |
| Laravel Sanctum | API token authentication |
| OpenStreetMap | Interactive map services |
| Geolocator | GPS location services |
| Shared Preferences | Local session information |
| GitHub | Version control and project collaboration |

## System Architecture

Flutter Mobile Application
        |
        | HTTP / REST API
        |
Laravel Backend
        |
        |
MySQL Database

The mobile application communicates with the Laravel backend
through REST API requests. The backend retrieves and stores
information in the MySQL database.

The administration portal uses the same backend and database
to manage animal rescue reports and shelter information.

## Project Structure

```text
PawRescueTogether/
├── assets/
│   └── images/
├── lib/
│   ├── main.dart
│   ├── theme.dart
│   ├── config.dart
│   ├── home.dart
│   ├── login.dart
│   ├── session_gate.dart
│   ├── map.dart
│   ├── report.dart
│   ├── profile.dart
│   ├── case_details.dart
│   └── about.dart
├── backend/
│   ├── app/
│   ├── database/
│   ├── resources/
│   └── routes/
├── pubspec.yaml
└── README.md
```

## Installation and Setup

### Prerequisites

- Flutter SDK
- Android Studio or Visual Studio Code
- Android device or emulator
- PHP 8.2 or later, compatible with the project dependencies
- Composer
- XAMPP with MySQL or MariaDB
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/alyanisaa29/PawRescueTogether.git
cd PawRescueTogether
```

### 2. Install Backend Dependencies

```bash
cd backend
composer install
```

Create a `.env` file from `.env.example` if one does
not already exist.

For Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

Generate the application key for a new installation:

```bash
php artisan key:generate
```

### 3. Configure the Database

Start MySQL using XAMPP and create an empty database
named `paw_rescue_db` for a new installation.

Configure the backend `.env` file using the appropriate
local database credentials:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=paw_rescue_db
DB_USERNAME=root
DB_PASSWORD=
```

For a new, empty database, run:

```bash
php artisan migrate
php artisan db:seed
php artisan storage:link
```

If an existing project database is already configured,
do not reset or reseed it unnecessarily.

Sample administrator and member accounts are created
through the project's database seeders.

### 4. Start the Laravel Server

From the backend directory:

```bash
php artisan serve
```

The local administration portal can be accessed at:

http://127.0.0.1:8000/admin/login

Keep the Laravel server running while using the mobile application.

### 5. Run the Flutter Application

Open another terminal in the main project directory:

```bash
flutter pub get
```

Connect an Android device with USB debugging enabled.

For USB testing with Android Debug Bridge:

```bash
adb reverse tcp:8000 tcp:8000
```

Run the mobile application:

```bash
flutter run --dart-define=PAW_API_URL=http://127.0.0.1:8000
```

The API URL should be adjusted according to the
development environment and device connection method.

## Project Developers

| Name | Student ID | Responsibilities |
|---|---|---|
| Khayrien Nuur Alyanisaa Binti Khairul Yazid | 2024269102 | Project leadership, application structure, user interface design, animal report submission and video presentation |
| Nuha Zafirah Binti Azmi | 2024237022 | Database management, server-side development and web-based administration |
| Nur Aisyah Binti Suhaimi | 2024211216 | Interactive rescue map, GPS location services, map markers, filtering and automatic refresh |
| Nur Syairah Binti Mohmad Azman | 2024271888 | User authentication, session management, user profile, animal case details, About page and GitHub documentation |

## Project Repository

[View Paw Rescue Together on GitHub](https://github.com/alyanisaa29/PawRescueTogether)

## Copyright

© 2026 Paw Rescue Together.

Developed for ICT602 – Mobile Technology,
Universiti Teknologi MARA (UiTM).

All Rights Reserved.