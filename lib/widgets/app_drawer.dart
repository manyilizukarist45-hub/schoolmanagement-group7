import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/teacher_dashboard.dart';
import '../screens/admin_dashboard.dart';
import '../screens/manage_data_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/login_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final isAdmin = user?.isAdmin == true;

    return Drawer(
      child: Column(
        children: [
          // Drawer Header with User Profile & Role Security Badge
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: isAdmin ? const Color(0xFF0F172A) : const Color(0xFF1E293B),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: isAdmin ? Colors.indigo.shade600 : Colors.blue.shade700,
              child: Text(
                user?.name.isNotEmpty == true ? user!.name[0] : 'U',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            accountName: Row(
              children: [
                Expanded(
                  child: Text(
                    user?.name ?? 'User Profile',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isAdmin ? Colors.amber.shade700 : Colors.blueAccent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isAdmin ? 'ADMIN' : 'TEACHER',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            accountEmail: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(user?.email ?? 'user@school.edu'),
                const SizedBox(height: 2),
                Text(
                  'Staff ID: ${user?.staffId ?? 'STAFF-001'}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Common Dashboard Route
          ListTile(
            leading: const Icon(Icons.dashboard_outlined, color: Color(0xFF0F172A)),
            title: Text(isAdmin ? 'Admin Dashboard' : 'Teacher Portal'),
            subtitle: Text(isAdmin ? 'Real-time School Monitor' : 'Assigned Class Roll Calls'),
            onTap: () {
              Navigator.of(context).pop();
              if (isAdmin) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const AdminDashboard()),
                );
              } else {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const TeacherDashboard()),
                );
              }
            },
          ),

          // STRICT ROLE ISOLATION: School Directory is ONLY for Admins!
          if (isAdmin) ...[
            ListTile(
              leading: const Icon(Icons.security_outlined, color: Color(0xFF0F172A)),
              title: const Text('School Directory & Security'),
              subtitle: const Text('Manage Classes, Teachers & Roster'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ManageDataScreen()),
                );
              },
            ),
          ],

          // Reports View
          ListTile(
            leading: const Icon(Icons.analytics_outlined, color: Color(0xFF0F172A)),
            title: const Text('Automated Reports'),
            subtitle: const Text('Daily, Weekly, Monthly Summary'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReportsScreen()),
              );
            },
          ),

          const Divider(),

          // System Security Information
          ListTile(
            leading: const Icon(Icons.verified_user_outlined, color: Colors.green),
            title: const Text('System Status'),
            subtitle: const Text('Session Encrypted & Authenticated'),
            enabled: false,
          ),

          const Spacer(),
          const Divider(),

          // Security Sign Out Button
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title: const Text(
              'Secure Sign Out',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              auth.logout();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
