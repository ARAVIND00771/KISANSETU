import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  String _role = 'buyer';
  bool _isLoading = true;
  bool _isSaving = false;

  User? _user;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    setState(() {
      _user = user;
    });
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final doc = await FirestoreService.instance.getUserProfile(user.uid);
      if (doc != null) {
        _nameController.text = (doc['displayName'] as String?) ?? '';
        _role = (doc['role'] as String?) ?? 'buyer';
      } else {
        // fallback to Firebase user displayName
        _nameController.text = user.displayName ?? '';
      }
    } catch (e) {
      // ignore: avoid_print
      print('ProfileScreen._loadProfile error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a display name')),
      );
      return;
    }
    if (_user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No authenticated user.')), 
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      try {
        await _user!.updateDisplayName(name);
        await _user!.reload();
      } catch (e) {
        // ignore: avoid_print
        print('ProfileScreen: failed to update displayName on auth user: $e');
      }

      await FirestoreService.instance.updateUserProfile(_user!.uid, {
        'displayName': name,
        'role': _role,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved')),
      );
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
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Display name'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _role,
                    items: const [
                      DropdownMenuItem(value: 'buyer', child: Text('Buyer')),
                      DropdownMenuItem(value: 'seller', child: Text('Seller')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _role = v);
                    },
                    decoration: const InputDecoration(labelText: 'Role'),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    child: Text(_isSaving ? 'Saving...' : 'Save'),
                  ),
                ],
              ),
            ),
    );
  }
}
