// lib/models/session.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceSession {
  final String id;
  final String courseCode;
  final String courseName;
  final String lecturerId;
  final String room;
  final DateTime startTime;
  final DateTime endTime;
  final String qrToken;
  final Map<String, DateTime> scannedStudents; // studentId -> scanTime
  final bool isActive;

  AttendanceSession({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.lecturerId,
    required this.room,
    required this.startTime,
    required this.endTime,
    required this.qrToken,
    this.scannedStudents = const {},
    this.isActive = true,
  });

  factory AttendanceSession.fromMap(Map<String, dynamic> map, String id) {
    return AttendanceSession(
      id: id,
      courseCode: map['courseCode'] ?? '',
      courseName: map['courseName'] ?? '',
      lecturerId: map['lecturerId'] ?? '',
      room: map['room'] ?? '',
      startTime: (map['startTime'] as Timestamp).toDate(),
      endTime: (map['endTime'] as Timestamp).toDate(),
      qrToken: map['qrToken'] ?? '',
      scannedStudents: Map<String, DateTime>.from(
        (map['scannedStudents'] ?? {})
            .map((key, value) => MapEntry(key, (value as Timestamp).toDate())),
      ),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseCode': courseCode,
      'courseName': courseName,
      'lecturerId': lecturerId,
      'room': room,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'qrToken': qrToken,
      'scannedStudents': scannedStudents
          .map((key, value) => MapEntry(key, Timestamp.fromDate(value))),
      'isActive': isActive,
    };
  }
}
