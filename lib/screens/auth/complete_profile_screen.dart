import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';

class CompleteProfileScreen extends StatefulWidget {
  final User? user;
  final String? role;

  const CompleteProfileScreen({super.key, required this.user, this.role});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _nameController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a display name')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final user = widget.user ?? FirebaseAuth.instance.currentUser;
      // Debug: log user presence and uid
      // ignore: avoid_print
      print('CompleteProfileScreen._saveProfile: user=${user?.uid}');
      if (user != null) {
        try {
          await user.updateDisplayName(name);
          await user.reload();
          // ignore: avoid_print
          print('CompleteProfileScreen: updated displayName for ${user.uid}');
        } catch (e, st) {
          // ignore: avoid_print
          print('CompleteProfileScreen: failed to update displayName for ${user.uid}: $e\n$st');
        }
      } else {
        // If user is null, show error and abort write
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No authenticated user found.')),
          );
        }
        return;
      }

      // Save profile to Firestore as well so the app can detect existing users.
      try {
        if (user != null) {
          final data = {
            'uid': user.uid,
            'displayName': name,
            'phoneNumber': user.phoneNumber,
            'role': widget.role ?? 'buyer',
          };
          await FirestoreService.instance.setUserProfile(user.uid, data);
        }
      } catch (e) {
        // Non-fatal: log/show a message but continue to navigate.
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to write profile to Firestore: ${e.toString()}')),
          );
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved')),
      );

      // Navigate to role-specific dashboard if role is provided, otherwise
      // pop to let callers decide.
      if (widget.role != null) {
        if (widget.role == 'seller') {
          Navigator.pushReplacementNamed(context, '/seller');
        } else {
          Navigator.pushReplacementNamed(context, '/buyer');
        }
      } else {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save profile: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Welcome! Please complete your profile to continue.'),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Display name'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveProfile,
              child: Text(_isSaving ? 'Saving...' : 'Save and Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
