import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class GuestService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<void> trackGuest() async {
    if (_auth.currentUser != null) return;

    final prefs = await SharedPreferences.getInstance();
    String? guestId = prefs.getString('guest_id');

    if (guestId == null) {
      guestId = 'gst-${const Uuid().v4().substring(0, 13)}';
      await prefs.setString('guest_id', guestId);

      await _firestore.collection('guests').doc(guestId).set({
        'createdAt': FieldValue.serverTimestamp(),
        'lastActive': FieldValue.serverTimestamp(),
        'platform': 'mobile',
      });
    } else {
      await _firestore.collection('guests').doc(guestId).update({
        'lastActive': FieldValue.serverTimestamp(),
      }).catchError((_) {});
    }
  }

  static Future<void> clearGuestOnLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final guestId = prefs.getString('guest_id');

    if (guestId != null) {
      await _firestore.collection('guests').doc(guestId).delete().catchError((_) {});
      await prefs.remove('guest_id');
    }
  }
}