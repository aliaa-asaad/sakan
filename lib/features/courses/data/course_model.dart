import 'package:cloud_firestore/cloud_firestore.dart';

class CourseModel {
  final String id;
  final String title;
  final String description;
  final String youtubeUrl;
  final String instructor;
  final String duration;

  const CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.youtubeUrl,
    required this.instructor,
    required this.duration,
  });

  factory CourseModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CourseModel(
      id: doc.id,
      title: d['title'] ?? '',
      description: d['description'] ?? '',
      youtubeUrl: d['youtubeUrl'] ?? '',
      instructor: d['instructor'] ?? '',
      duration: d['duration'] ?? '',
    );
  }
}
