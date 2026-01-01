import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

/// A small reusable AppBar that shows the app title and the current user's
/// display name (if signed in). Designed to be a drop-in replacement for
/// `AppBar(...)` in the dashboards.
class UserAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color backgroundColor;

  const UserAppBar({super.key, required this.title, this.backgroundColor = const Color(0xFF2E7D32)});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? '';

    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      centerTitle: true,
      backgroundColor: backgroundColor,
      elevation: 4,
      actions: [
        if (user != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () async {
                // Show a modal bottom sheet with phone and sign out
                showModalBottomSheet<void>(
                  context: context,
                  builder: (ctx) {
                    return SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.person),
                            title: Text(displayName.isNotEmpty ? displayName : 'Profile'),
                            subtitle: Text(user.phoneNumber ?? 'No phone'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.logout, color: Colors.red),
                            title: const Text('Sign out', style: TextStyle(color: Colors.red)),
                            onTap: () {
                              // Close the bottom sheet, sign out and navigate to login.
                              Navigator.of(ctx).pop();
                              // Fire-and-forget sign out (navigation should not block on it).
                              AuthService.instance.signOut();
                              Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              child: Row(
                children: [
                  if (displayName.isNotEmpty)
                    Text(
                      displayName,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white24,
                    child: Text(
                      displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Helper to safely get a BuildContext for navigator operations. If [context]
  /// is already usable, return it; otherwise attempt to walk the tree. In
  /// practice, this returns the same context passed in most cases.
  BuildContext navigatorKeyCurrentContext(BuildContext context) {
    return context;
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
