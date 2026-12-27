# Module 4: Authentication & Security RBAC
**Presenter Focus**: Secure Sign-In, Teacher Registration & Role-Based Access Control

---

## 1. Authentication System
- **Default Admin Account**: `karist@gmail.com` | Password: `karist@2027`
- **Default Teacher Account**: `teacher@school.edu` | Password: `password123`
- **Teacher Self-Registration**: New educators can sign up with their name, email, and password directly from the login screen.

---

## 2. Role-Based Access Control (RBAC)
- **Teacher Isolation**: Teachers are restricted exclusively to their assigned classes and roll-call screens.
- **Admin Lock**: Management directories (`ManageDataScreen`) verify `currentUser.isAdmin`. Non-admin users are blocked with an **Access Denied** security screen.
- **Password Privacy**: Admin directory masks staff passwords (`••••••••`) with an explicit reveal toggle.
