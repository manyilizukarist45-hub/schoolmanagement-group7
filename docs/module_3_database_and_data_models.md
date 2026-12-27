# Module 3: Database & Data Models
**Presenter Focus**: Entity Design, Mock Database Service & Auto-ID Generation

---

## 1. Core Data Models
- **`User`**: Represents staff members (Teachers or Administrators) with properties `id`, `staffId` (e.g. `TCH-101`, `ADM-001`), `name`, `email`, `password`, `role`, and `assignedClassIds`.
- **`SchoolClass`**: Represents academic classes with `id` (`CLS-101`), `name` (*Form 1A*), `subject`, and `teacherId`.
- **`Student`**: Represents enrolled learners with `id`, `rollNumber` (`101`, `102`), `name`, `classId`, `gender`, and `parentContact`.
- **`ClassAttendanceSession`**: Represents a submitted roll-call record containing date, timestamp, and a list of `StudentAttendance` items.

---

## 2. Auto-Generation Algorithms
- **Roll Number Auto-Generator**: Automatically computes the next sequential roll number for new students.
- **Staff ID Auto-Generator**: Generates unique `TCH-10X` and `ADM-XXX` IDs upon staff registration.
