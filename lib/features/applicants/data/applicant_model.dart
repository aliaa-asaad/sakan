import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicantModel {
  final String id;
  final String trackingCode;
  final String gender;
  final String fullName;
  final int age;
  final String city;
  final String nationality;
  final String educationLevel;
  final String occupation;
  final String maritalStatus;
  final bool hasChildren;
  final String phoneNumber;
  final String? aboutMe;
  final String? partnerPreferences;
  final String status;
  final String? adminNotes;
  final DateTime createdAt;

  const ApplicantModel({
    required this.id,
    required this.trackingCode,
    required this.gender,
    required this.fullName,
    required this.age,
    required this.city,
    required this.nationality,
    required this.educationLevel,
    required this.occupation,
    required this.maritalStatus,
    required this.hasChildren,
    required this.phoneNumber,
    this.aboutMe,
    this.partnerPreferences,
    required this.status,
    this.adminNotes,
    required this.createdAt,
  });

  factory ApplicantModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ApplicantModel(
      id: doc.id,
      trackingCode: d['trackingCode'] ?? '',
      gender: d['gender'] ?? 'male',
      fullName: d['fullName'] ?? '',
      age: (d['age'] as num?)?.toInt() ?? 0,
      city: d['city'] ?? '',
      nationality: d['nationality'] ?? '',
      educationLevel: d['educationLevel'] ?? '',
      occupation: d['occupation'] ?? '',
      maritalStatus: d['maritalStatus'] ?? '',
      hasChildren: d['hasChildren'] ?? false,
      phoneNumber: d['phoneNumber'] ?? '',
      aboutMe: d['aboutMe'],
      partnerPreferences: d['partnerPreferences'],
      status: d['status'] ?? 'pending',
      adminNotes: d['adminNotes'],
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'trackingCode': trackingCode,
    'gender': gender,
    'fullName': fullName,
    'age': age,
    'city': city,
    'nationality': nationality,
    'educationLevel': educationLevel,
    'occupation': occupation,
    'maritalStatus': maritalStatus,
    'hasChildren': hasChildren,
    'phoneNumber': phoneNumber,
    'aboutMe': aboutMe,
    'partnerPreferences': partnerPreferences,
    'status': status,
    'adminNotes': adminNotes,
    'createdAt': FieldValue.serverTimestamp(),
  };

  ApplicantModel copyWith({String? status, String? adminNotes}) {
    return ApplicantModel(
      id: id,
      trackingCode: trackingCode,
      gender: gender,
      fullName: fullName,
      age: age,
      city: city,
      nationality: nationality,
      educationLevel: educationLevel,
      occupation: occupation,
      maritalStatus: maritalStatus,
      hasChildren: hasChildren,
      phoneNumber: phoneNumber,
      aboutMe: aboutMe,
      partnerPreferences: partnerPreferences,
      status: status ?? this.status,
      adminNotes: adminNotes ?? this.adminNotes,
      createdAt: createdAt,
    );
  }

  static String generateTrackingCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = List.generate(8, (i) => chars[DateTime.now().microsecondsSinceEpoch % chars.length]);
    return 'SKN-${rand.join()}';
  }
}
