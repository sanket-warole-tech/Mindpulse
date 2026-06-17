import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user id
  String? get userId => _auth.currentUser?.uid;

  // ── Save scan result to database ──────────────────────────

  Future<bool> saveScanResult({
    required String scanType,
    required Map<String, dynamic> report,
  }) async {
    try {
      if (userId == null) return false;

      await _db.collection('users').doc(userId).collection('scans').add({
        'scan_type': scanType,
        'report': report,
        'created_at': FieldValue.serverTimestamp(),
        'date': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Get scan history ──────────────────────────────────────

  Future<List<Map<String, dynamic>>> getScanHistory({
    int limit = 30,
  }) async {
    try {
      if (userId == null) return [];

      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('scans')
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } catch (e) {
      return [];
    }
  }

  // ── Save user profile ─────────────────────────────────────

  Future<bool> saveUserProfile({
    required String name,
    required String email,
    String? age,
    String? gender,
  }) async {
    try {
      if (userId == null) return false;

      await _db.collection('users').doc(userId).set({
        'name': name,
        'email': email,
        'age': age ?? '',
        'gender': gender ?? '',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Get user profile ──────────────────────────────────────

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      if (userId == null) return null;

      final doc = await _db.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  // ── Save appointment ──────────────────────────────────────

  Future<bool> saveAppointment({
    required String hospitalName,
    required String hospitalAddress,
    required String patientName,
    required String patientPhone,
    required String appointmentDate,
    required String appointmentTime,
    String? reason,
  }) async {
    try {
      if (userId == null) return false;

      await _db.collection('users').doc(userId).collection('appointments').add({
        'hospital_name': hospitalName,
        'hospital_address': hospitalAddress,
        'patient_name': patientName,
        'patient_phone': patientPhone,
        'appointment_date': appointmentDate,
        'appointment_time': appointmentTime,
        'reason': reason ?? '',
        'status': 'pending',
        'created_at': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Get appointments ──────────────────────────────────────

  Future<List<Map<String, dynamic>>> getAppointments() async {
    try {
      if (userId == null) return [];

      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('appointments')
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } catch (e) {
      return [];
    }
  }

  // ── Save daily boost progress ─────────────────────────────

  Future<bool> saveDailyBoostProgress({
    required String taskId,
    required String taskName,
    required int points,
  }) async {
    try {
      if (userId == null) return false;

      final today = DateTime.now().toIso8601String().substring(0, 10);

      await _db
          .collection('users')
          .doc(userId)
          .collection('daily_boost')
          .doc(today)
          .set({
        'date': today,
        'tasks': FieldValue.arrayUnion([
          {
            'task_id': taskId,
            'task_name': taskName,
            'points': points,
            'completed': true,
            'time': DateTime.now().toIso8601String(),
          }
        ]),
        'total_points': FieldValue.increment(points),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Get total pulse points ────────────────────────────────

  Future<int> getTotalPulsePoints() async {
    try {
      if (userId == null) return 0;

      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('daily_boost')
          .get();

      int total = 0;
      for (var doc in snapshot.docs) {
        total += (doc.data()['total_points'] as num? ?? 0).toInt();
      }
      return total;
    } catch (e) {
      return 0;
    }
  }

  // ── Get streak count ──────────────────────────────────────

  Future<int> getStreakCount() async {
    try {
      if (userId == null) return 0;

      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('daily_boost')
          .orderBy('date', descending: true)
          .limit(30)
          .get();

      if (snapshot.docs.isEmpty) return 0;

      int streak = 0;
      DateTime day = DateTime.now();

      for (var doc in snapshot.docs) {
        final docDate = DateTime.parse(doc.data()['date']);
        final diff = day.difference(docDate).inDays;

        if (diff <= 1) {
          streak++;
          day = docDate;
        } else {
          break;
        }
      }

      return streak;
    } catch (e) {
      return 0;
    }
  }

  // ── Get weekly scan data for progress chart ───────────────

  Future<List<Map<String, dynamic>>> getWeeklyScanData() async {
    try {
      if (userId == null) return [];

      final weekAgo = DateTime.now().subtract(const Duration(days: 7));

      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('scans')
          .where('created_at', isGreaterThan: weekAgo)
          .orderBy('created_at')
          .get();

      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } catch (e) {
      return [];
    }
  }
}
