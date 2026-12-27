# Module 2: System Architecture & Tech Stack
**Presenter Focus**: Technical Foundation, Frameworks & Folder Structure

---

## 1. Technology Stack
- **Framework**: Flutter & Dart (Cross-platform mobile & web development).
- **Design System**: Material 3 (M3) with a polished color palette (Deep Navy `#0F172A`, Indigo accent `#6366F1`).
- **State Management**: Provider (`ChangeNotifier`) for reactive, predictable state updates.
- **Date & Formatting**: `intl` package for date formatting and timeline calculations.

---

## 2. Project Architecture (`lib/` structure)
- `models/`: Immutable domain data structures (`User`, `SchoolClass`, `Student`, `AttendanceSession`).
- `services/`: Data access layer and mock database with auto-ID generators.
- `providers/`: Business logic layer managing session state, authentication, and statistics.
- `screens/`: Feature screens (`LoginScreen`, `TeacherDashboard`, `TakeAttendanceScreen`, `AdminDashboard`, `ManageDataScreen`, `ReportsScreen`).
- `widgets/`: Reusable components (`AppDrawer`, `SummaryCard`, `AttendanceStatusBadge`).
