import 'package:cloud_firestore/cloud_firestore.dart';

/// Minimal Firestore service wrapper for the app.
///
/// Responsibilities:
/// - Provide helper methods for reading/writing user profiles and simple collections.
/// - Keep Firestore usage centralized so callers can mock/replace in tests.

class FirestoreService {
  FirestoreService._privateConstructor();
  static final FirestoreService instance = FirestoreService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users').withConverter<Map<String, dynamic>>(
        fromFirestore: (snap, _) => snap.data() ?? {},
        toFirestore: (model, _) => model,
      );

  /// Check whether a user document exists for [uid].
  Future<bool> userExists(String uid) async {
    try {
      final doc = await _users.doc(uid).get();
      final exists = doc.exists;
      // Helpful debug log - apps can remove or wire this to a logger.
      // ignore: avoid_print
      print('FirestoreService.userExists: uid=$uid exists=$exists');
      return exists;
    } catch (e, st) {
      // Log and return false to make callers resilient when Firestore is
      // unavailable (e.g., misconfigured GoogleService-Info.plist).
      // ignore: avoid_print
      print('FirestoreService.userExists ERROR for $uid: $e\n$st');
      return false;
    }
  }

  /// Get a user profile document for [uid]. Returns `null` if not found.
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      final doc = await _users.doc(uid).get();
      if (!doc.exists) return null;
      return doc.data();
    } catch (e) {
      rethrow;
    }
  }

  /// Create or replace a user profile for [uid].
  Future<void> setUserProfile(String uid, Map<String, dynamic> data) async {
    // Ensure server timestamps and canonical field names for interoperability
    final write = Map<String, dynamic>.from(data);
    write.putIfAbsent('created_at', () => FieldValue.serverTimestamp());
    write['updated_at'] = FieldValue.serverTimestamp();
    try {
      await _users.doc(uid).set(write);
      // ignore: avoid_print
      print('FirestoreService.setUserProfile: wrote user $uid');
    } catch (e, st) {
      // ignore: avoid_print
      print('FirestoreService.setUserProfile ERROR for $uid: $e\n$st');
      rethrow;
    }
  }

  /// Update a subset of fields on the user profile.
  Future<void> updateUserProfile(String uid, Map<String, Object?> data) async {
    final update = Map<String, Object?>.from(data);
    update['updated_at'] = FieldValue.serverTimestamp();
    await _users.doc(uid).update(update);
  }

  /// Delete a user profile document.
  Future<void> deleteUserProfile(String uid) async {
    await _users.doc(uid).delete();
  }
}
