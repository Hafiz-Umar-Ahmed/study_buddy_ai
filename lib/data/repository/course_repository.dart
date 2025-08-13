import 'package:flutter/foundation.dart';
import 'package:study_buddy_ai/data/data_provider/course_methods.dart';
import 'package:study_buddy_ai/models/course.dart';
import 'package:study_buddy_ai/models/result.dart';

class CourseRepository {
  final CourseMethods _courseMethods;

  CourseRepository(this._courseMethods);
  Future<Result> getAllCourses(String uid) async {
    try {
      final courses = await _courseMethods.getUserCourses(uid);
      if (courses!.isNotEmpty) {
        return Result.success(courses);
      } else {
        return Result.success([]);
      }
    } catch (e) {
      Result.error('This is from course repo ${e.toString()}');
    }
    return Result.error('Error occured in getting the courses');
  }

  Future<Result> addCourse(String uid, String name, String description) async {
    try {
      final course = Course(
        id: '',
        uid: uid,
        name: name,
        totalModule: 0,
        description: description,
      );
      final Course savedCourse = await _courseMethods.addUserCourse(course);
      return Result.success(savedCourse);
    } catch (e) {
      return Result.error(e.toString());
    }
  }

  Future<void> updateCourse(Course course) async {
    try {
      await _courseMethods.updateCourse(course);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<Result> deleteCourse(Course course) async {
    //returning a complete list of course after deleting the seleted course
    try {
      await _courseMethods.deleteCourse(course);
      return Result.success(await _courseMethods.getUserCourses(course.uid));
    } catch (e) {
      return Result.error(e.toString());
    }
  }
}
