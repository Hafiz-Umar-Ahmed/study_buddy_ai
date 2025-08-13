part of 'course_bloc.dart';

@immutable
sealed class CourseState {}

final class CourseInitial extends CourseState {
  final List<Course> courses = [];
}

final class CourseLoading extends CourseState {}

final class CourseSuccess extends CourseState {
  final List<Course> courses;

  CourseSuccess({required this.courses});
}

final class CourseFailure extends CourseState {
  final List<Course> courses;
  final String errorMessage;

  CourseFailure({required this.courses, required this.errorMessage});
}
