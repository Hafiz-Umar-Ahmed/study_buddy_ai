import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:study_buddy_ai/models/course.dart';

class CourseMethods {
  final _courseRef = FirebaseFirestore.instance.collection('courses');

  Future<List<Course>?> getUserCourses(String uid) async {
    final snapshot = await _courseRef.where('uid', isEqualTo: uid).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id; // set doc ID explicitly
      return Course.fromMap(data);
    }).toList();
  }

  Future<Course> addUserCourse(Course course) async {
    final docRef = _courseRef.doc(); // generate new doc ID
    final newCourse = course.copyWith(id: docRef.id);
    await docRef.set(newCourse.toMap());
    return newCourse;
  }

  Future<void> deleteCourse(Course course) async {
    await _courseRef.doc(course.id).delete();
  }

  Future<void> updateCourse(Course course) async {
    final data = await _courseRef.doc(course.id).get();
    final Course existingCourse = Course.fromMap(data.data()!);
    final Course newCourse = existingCourse.copyWith(
      totalModule: course.totalModule,
    );
    await _courseRef.doc(course.id).update(newCourse.toMap());
  }
}
