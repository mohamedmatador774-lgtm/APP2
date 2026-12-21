# LifeStream – Blood Donation Management System

**A Mobile Companion Application for Blood Donation Requests in Aswan Governorate**

## About the Project

LifeStream is a blood donation management system designed to connect blood donors, people in need of blood, and administrators through a reliable and organized platform.

During medical emergencies, people often depend on social media posts and phone calls to find suitable blood donors. This can lead to delays, incomplete information, and uncertainty about the hospital where blood is needed.

LifeStream aims to solve this problem by providing a centralized platform where users can create and view blood donation requests linked to verified hospitals.

The mobile application is designed as a companion to the existing LifeStream web system, providing easier access through Android and iOS devices.

## Project Objectives

- Provide a fast and reliable way to publish and view blood donation requests.
- Connect donors with patients who need specific blood types.
- Display requests using verified hospital locations.
- Help donors find relevant requests based on blood type and city.
- Improve communication and coordination during emergency cases.
- Provide administrators with tools to monitor and manage the system.
- Protect user accounts and maintain data security.

## User Roles

### 1. Donor
- View available blood donation requests.
- Check the required blood type and hospital details.
- Find requests through an interactive map.
- Identify requests relevant to their blood type and location.

### 2. Requester
- Create an account and sign in.
- Submit blood donation requests.
- Select the required blood type and a verified hospital.
- Add optional details about the medical case.

### 3. Administrator
- Monitor system statistics and activities.
- Manage blood donation requests.
- View registered users.
- Manage hospital records and locations.
- Review important system activities through audit logs.

## Key Features

- User Registration and Authentication
- Blood Donation Requests Management
- Blood Type Selection
- Verified Hospital Records
- Interactive Map Integration
- Request Status Management
- Admin Dashboard
- User and Hospital Management
- System Statistics and Monitoring
- Emergency Request Tracking

## Technologies Used

### Mobile Application
- Flutter
- Dart

### Existing Web System and Backend
- PHP
- MySQL

### Development Tools
- Visual Studio Code
- Git & GitHub

## System Security

LifeStream considers security and data integrity essential parts of the system.

The project requirements include:

- Secure password hashing.
- Prepared database statements to reduce SQL injection risks.
- Server-side input validation.
- CSRF protection for POST forms.
- Rate limiting for repeated failed login attempts.
- Role-based access control for administrative features.
- Audit logging for important system activities.
- Use of verified hospital coordinates instead of exposing users' personal locations.

## Getting Started

### Prerequisites

Before running the project, make sure you have installed:

- Flutter SDK
- Dart SDK
- Visual Studio Code or Android Studio
- Git

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/supermohamed55555-hash/LifeStreamAPP.git
   ```

2. Navigate to the project directory:

   ```bash
   cd LifeStreamAPP
   ```

3. Install the required dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application:

   ```bash
   flutter run
   ```

## Project Structure

The project is organized into feature-based folders to keep the code maintainable and easy to extend.

```text
LifeStreamAPP/
│
├── lib/
│   ├── features/
│   │   └── admin/
│   │
│   └── main.dart
│
├── assets/
├── test/
├── pubspec.yaml
└── README.md
```

*Note: The project structure may evolve as development continues.*

## Course Information

| Detail | Information |
|---|---|
| Course | Mobile Applications |
| Instructor | Dr. Besho Mark |
| Project | LifeStream – Blood Donation Management System |
| Target Area | Aswan Governorate, Egypt |

## Team Members

| # | Name |
|---|---|
| 1 | Mohamed Hamdy |
| 2 | Fawzy Ahmed |
| 3 | Mohamed Ahmed |
| 4 | Kerolos Ashraf |
| 5 | Mark Montasser |
| 6 | Shrouk Ezz |
| 7 | Nathalie Bishoy |
| 8 | Menna Allah Hegazy |
| 9 | Yousra Abdelrady |
| 10 | Nahed Ahmed |

## Project Status

**Under Development**

LifeStream is being developed to provide a more organized and accessible blood donation management experience, helping connect donors with people in need and supporting faster responses to emergency cases.

---

**LifeStream – Connecting Donors, Saving Lives.**