# Digital School Attendance Management System
**Project Group 7 • Technical & User Documentation**

---

## 1. System Overview
The **Digital School Attendance Management System** is a modern, high-performance mobile application built with **Flutter and Dart (Material 3)**. It replaces traditional paper-based attendance tracking with an intuitive, real-time electronic roll-call and monitoring system designed for schools, teachers, and administrators.

---

## 2. Authentication & Default Credentials

| Role | Email Address | Default Password | Staff ID / Role Tag |
| :--- | :--- | :--- | :--- |
| **School Administrator** | `karist@gmail.com` | `karist@2027` | `ADM-001` (ADMIN) |
| **Teacher** | `teacher@school.edu` | `password123` | `TCH-101` (TEACHER) |
| **Teacher 2** | `sarah@school.edu` | `password123` | `TCH-102` (TEACHER) |

> [!NOTE]
> Administrators have full authority to register new administrators and teachers, manage classes, assign roll calls, and view automated school-wide reports.

---

## 3. Core Features & Capabilities

### 🔑 Secure Role-Based Access Control (RBAC)
- **Role Isolation**: Teachers are restricted exclusively to their assigned classes and roll calls. School administration directories and management tools are strictly protected for Admins only.
- **Credential Management**: Admins can view, edit, and update email addresses and passwords for any staff member in the system.

### 📋 Teacher Portal & Electronic Roll Call
- **Assigned Roll Calls**: View assigned classes (e.g. *Form 1A*, *Form 2B*, *Grade 10 Math*).
- **Attendance Status Toggles**: Instantly mark students as **Present**, **Absent**, **Late**, or **Excused**.
- **Remark Notes**: Attach custom reasons/notes (e.g., *Sick leave*, *Bus delay*).
- **Parent Notifications**: Instant trigger for simulated phone calls and automated SMS alerts to parents of absent or late students.

### 📊 Real-Time Admin Monitoring & School Directory
- **KPI Summary Cards**: Real-time stats showing Total Students, Present Today, Absent Today, and Overall Attendance Percentage (%).
- **Live Submission Feed**: Real-time timeline feed showing which teacher submitted attendance for which class and at what time.
- **Staff & Admin Management**: Admins can add/register new Teachers or Administrators, auto-providing unique Staff IDs (`TCH-103`, `ADM-002`, etc.).

### 📈 Automated Reporting Module
- **Timeframe Filtering**: Filter by **Daily**, **Weekly**, and **Monthly** intervals.
- **Class & Student Filters**: Filter attendance reports by specific classes or overall school performance.
- **Export & Share**: Export summaries to CSV format or generate printable PDF report previews.

---

## 4. Project Folder Structure

```text
lib/
├── main.dart                          # Application entry point & Auth wrapper
├── models/
│   ├── user_model.dart                # User entity & role definitions
│   ├── school_class.dart              # Class & subject model
│   ├── student.dart                   # Student entity model
│   └── attendance_record.dart         # Attendance records & session models
├── services/
│   └── mock_database_service.dart     # Seed data, ID generators & CRUD database
├── providers/
│   ├── auth_provider.dart             # Authentication & role state manager
│   └── attendance_provider.dart       # Roll call, statistics & reporting provider
├── screens/
│   ├── login_screen.dart              # Secure sign-in & teacher registration UI
│   ├── teacher_dashboard.dart         # Teacher portal & date selector
│   ├── take_attendance_screen.dart    # Electronic roll-call interface
│   ├── admin_dashboard.dart           # Real-time monitoring & KPIs
│   ├── manage_data_screen.dart        # Admin directory (Students, Classes, Staff & Admins)
│   └── reports_screen.dart            # Automated reports & analytics
└── widgets/
    ├── app_drawer.dart                # Side navigation menu with RBAC security
    ├── summary_card.dart              # KPI dashboard summary card
    └── attendance_status_badge.dart   # Visual status badge
```

---

## 5. Setup & Running Instructions

1. Ensure the Flutter SDK is installed and configured.
2. Connect an Android emulator or physical phone.
3. Run dependencies fetch:
   ```bash
   flutter pub get
   ```
4. Launch the application:
   ```bash
   flutter run
   ```
