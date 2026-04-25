import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/alert.dart';
import '../../domain/repositories/shared_access_repository.dart';

class SharedAccessRepositoryImpl implements SharedAccessRepository {
  final FirebaseFirestore _firestore;

  SharedAccessRepositoryImpl({required FirebaseFirestore firestore})
    : _firestore = firestore;

  // =============================
  // ALERT ID GENERATION
  // =============================
  @override
  String generateAlertId() {
    return _firestore.collection('alerts').doc().id;
  }

  @override
  Future<bool> alertExists(String alertId) async {
    final doc = await _firestore.collection('alerts').doc(alertId).get();
    return doc.exists;
  }

  // =============================
  // INVITATION CODES
  // =============================
  @override
  Future<Map<String, dynamic>> createInvitationCode({
    required String elderlyUserId,
  }) async {
    final existing = await getActiveInvitationCode(elderlyUserId);
    if (existing != null) return existing;

    // generate 6-char code
    final tmpRef = _firestore.collection("invitation_codes").doc();
    final code = tmpRef.id.substring(0, 6);
    final expiresAt = DateTime.now().add(const Duration(minutes: 10));

    await _firestore.collection("invitation_codes").doc(code).set({
      "elderlyUserId": elderlyUserId,
      "expiresAt": Timestamp.fromDate(expiresAt),
      "used": false,
    });

    return {"code": code, "expiresAt": expiresAt};
  }

  @override
  Future<Map<String, dynamic>?> getActiveInvitationCode(
    String elderlyUserId,
  ) async {
    final now = Timestamp.now();

    final snap = await _firestore
        .collection("invitation_codes")
        .where("elderlyUserId", isEqualTo: elderlyUserId)
        .where("used", isEqualTo: false)
        .where("expiresAt", isGreaterThan: now)
        .orderBy("expiresAt")
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return null;

    final doc = snap.docs.first;
    final data = doc.data();

    return {
      "code": doc.id,
      "expiresAt": (data["expiresAt"] as Timestamp).toDate(),
    };
  }

  @override
  Future<String> validateAndConsumeInvitationCode(String code) async {
    final ref = _firestore.collection("invitation_codes").doc(code);
    final snap = await ref.get();

    if (!snap.exists) throw Exception("INVALID_CODE");

    final data = snap.data()!;
    final expiry = (data["expiresAt"] as Timestamp).toDate();
    final used = data["used"] as bool? ?? false;

    if (used) throw Exception("CODE_USED");
    if (DateTime.now().isAfter(expiry)) throw Exception("CODE_EXPIRED");

    await ref.update({"used": true});
    return data["elderlyUserId"] as String;
  }

  // =============================
  // TRUSTED ACCESS
  // =============================
  @override
  Future<void> linkTrustedUser({
    required String elderlyUserId,
    required String trustedUserId,
  }) async {
    final batch = _firestore.batch();

    final elderlyRef = _firestore
        .collection("shared_access")
        .doc(elderlyUserId)
        .collection("trusted_users")
        .doc(trustedUserId);

    final trustedRef = _firestore
        .collection("trusted_access")
        .doc(trustedUserId)
        .collection("elderly_users")
        .doc(elderlyUserId);

    final trustedUserDoc = _firestore.collection("Users").doc(trustedUserId);

    batch.set(elderlyRef, {
      "trustedUserId": trustedUserId,
      "linkedAt": Timestamp.now(),
    });

    batch.set(trustedRef, {
      "elderlyUserId": elderlyUserId,
      "linkedAt": Timestamp.now(),
    });

    batch.set(trustedUserDoc, {"isTrustedUser": true}, SetOptions(merge: true));

    await batch.commit();
  }

  @override
  Future<List<String>> getLinkedElderlyUsers(String trustedUserId) async {
    final snap = await _firestore
        .collection("trusted_access")
        .doc(trustedUserId)
        .collection("elderly_users")
        .get();

    return snap.docs.map((d) => d.id).toList();
  }

  @override
  Future<List<String>> getTrustedUsers(String elderlyUserId) async {
    final snap = await _firestore
        .collection("shared_access")
        .doc(elderlyUserId)
        .collection("trusted_users")
        .get();

    return snap.docs.map((d) => d.id).toList();
  }

  @override
  Future<void> removeTrustedUser({
    required String elderlyUserId,
    required String trustedUserId,
  }) async {
    final batch = _firestore.batch();

    batch.delete(
      _firestore
          .collection("shared_access")
          .doc(elderlyUserId)
          .collection("trusted_users")
          .doc(trustedUserId),
    );

    batch.delete(
      _firestore
          .collection("trusted_access")
          .doc(trustedUserId)
          .collection("elderly_users")
          .doc(elderlyUserId),
    );

    await batch.commit();
  }

  // =============================
  // 🔔 ALERTS
  // =============================
  @override
  Future<void> createAlert(Alert alert) async {
    debugPrint("📝 createAlert() writing to Firestore: ${alert.id}");

    await _firestore.collection('alerts').doc(alert.id).set({
      "elderlyUserId": alert.elderlyUserId,
      "type": alert.type.toFirestore(),
      "title": alert.title,
      "message": alert.message,
      "amount": alert.amount,
      "trustedUserIds": alert.trustedUserIds,
      "createdAt": FieldValue.serverTimestamp(),
      "isRead": alert.isRead,
    }, SetOptions(merge: true));

    debugPrint("✅ Firestore write DONE: ${alert.id}");
  }

  @override
  Future<int> countAlerts({
    required String elderlyUserId,
    required DateTime since,
  }) async {
    final snap = await _firestore
        .collection("alerts")
        .where("elderlyUserId", isEqualTo: elderlyUserId)
        .where("createdAt", isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .get();

    return snap.docs.length;
  }

  @override
  Future<int> countSpendingLimitAlertsForToday({
    required String elderlyUserId,
    required DateTime since,
  }) async {
    final snap = await _firestore
        .collection('alerts')
        .where('elderlyUserId', isEqualTo: elderlyUserId)
        .where('type', isEqualTo: 'spending_limit')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .get();

    return snap.docs.length;
  }

  @override
  Future<List<Alert>> getAlertsForTrustedUser({
    required String trustedUserId,
  }) async {
    final snap = await _firestore
        .collection("alerts")
        .where("trustedUserIds", arrayContains: trustedUserId)
        .orderBy("createdAt", descending: true)
        .get();

    return snap.docs
        .map((doc) => Alert.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  // =============================
  // USER INFO
  // =============================
  @override
  Future<String> getElderlyName(String elderlyUserId) async {
    final doc = await _firestore.collection("Users").doc(elderlyUserId).get();
    return (doc.data()?["name"] ?? "Unknown").toString();
  }

  @override
  Future<Map<String, dynamic>> getUserData(String userId) async {
    final doc = await _firestore.collection("Users").doc(userId).get();
    return doc.data() ?? {};
  }
}
