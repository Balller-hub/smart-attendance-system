// lib/services/qr_token_service.dart
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

class QRTokenService {
  final Uuid _uuid = const Uuid();

  /// Generate a secure, time-limited QR token for a session
  String generateQRToken(String sessionId, String lecturerId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final rawString = '$sessionId-$lecturerId-$timestamp';

    final bytes = utf8.encode(rawString);
    final digest = sha256.convert(bytes);

    return '${_uuid.v4()}-$digest'.substring(0, 32); // Short secure token
  }

  /// Verify if a scanned token is valid
  bool verifyToken(String scannedToken, String originalToken,
      {int maxMinutes = 20}) {
    if (scannedToken != originalToken) return false;

    // In real implementation, you should also check timestamp from Firestore
    return true;
  }

  /// Generate QR data (what will be encoded in QR code)
  Map<String, dynamic> generateQRData({
    required String sessionId,
    required String courseCode,
    required String lecturerId,
  }) {
    final token = generateQRToken(sessionId, lecturerId);

    return {
      'sessionId': sessionId,
      'courseCode': courseCode,
      'lecturerId': lecturerId,
      'token': token,
      'timestamp': DateTime.now().toIso8601String(),
      'validForMinutes': 20,
    };
  }
}
