import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';
import '../../../core/constants/app_constants.dart';

final coursesProvider = StreamProvider<List<Course>>((ref) {
  return FirebaseFirestore.instance
      .collection(AppConstants.coursesCollection)
      .where('isPublished', isEqualTo: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => Course.fromFirestore(doc.id, doc.data())).toList());
});

final courseByIdProvider = StreamProvider.family<Course?, String>((ref, id) {
  return FirebaseFirestore.instance
      .collection(AppConstants.coursesCollection)
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? Course.fromFirestore(doc.id, doc.data()!) : null);
});

final userProgressProvider = StreamProvider<Map<String, dynamic>>((ref) {
  return FirebaseFirestore.instance
      .collection('user_progress')
      .doc('progress')
      .snapshots()
      .map((doc) => doc.exists ? doc.data()! : {});
});
