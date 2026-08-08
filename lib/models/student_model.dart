// lib/models/student.dart
class Student {
  final String id;
  final String matricule;
  final String fullName;
  final String department;
  final String email;
  final double attendanceRate; // percentage
  final bool isActive;
  final DateTime? lastSeen;
  final String? deviceId; // for device binding

  Student({
    required this.id,
    required this.matricule,
    required this.fullName,
    required this.department,
    required this.email,
    this.attendanceRate = 0.0,
    this.isActive = true,
    this.lastSeen,
    this.deviceId,
  });

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] ?? '',
      matricule: map['matricule'] ?? '',
      fullName: map['fullName'] ?? '',
      department: map['department'] ?? '',
      email: map['email'] ?? '',
      attendanceRate: (map['attendanceRate'] ?? 0.0).toDouble(),
      isActive: map['isActive'] ?? true,
      lastSeen:
          map['lastSeen'] != null ? DateTime.parse(map['lastSeen']) : null,
      deviceId: map['deviceId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'matricule': matricule,
      'fullName': fullName,
      'department': department,
      'email': email,
      'attendanceRate': attendanceRate,
      'isActive': isActive,
      'lastSeen': lastSeen?.toIso8601String(),
      'deviceId': deviceId,
    };
  }
}
