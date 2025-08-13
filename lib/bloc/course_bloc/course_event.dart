part of 'course_bloc.dart';

@immutable
sealed class CourseEvent {}

final class CourseStarted extends CourseEvent {
  final model.User user;
  CourseStarted({required this.user});
}

final class CourseUpdate extends CourseEvent {
  final Course updatedCourse;

  CourseUpdate({required this.updatedCourse});
}

final class CourseRequested extends CourseEvent {
  final String uid;

  CourseRequested({required this.uid});
}

final class CourseDeleteRequested extends CourseEvent {
  final Course course;

  CourseDeleteRequested({required this.course});
}

final class CourseAddRequested extends CourseEvent {
  final String uid;
  final String name;
  final String description;

  CourseAddRequested({
    required this.uid,
    required this.name,
    required this.description,
  });
}
