import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/data/repository/course_repository.dart';
import 'package:study_buddy_ai/models/course.dart';
import 'package:study_buddy_ai/models/result.dart';
import 'package:study_buddy_ai/models/user.dart' as model;

part 'course_event.dart';
part 'course_state.dart';

class CourseBloc extends Bloc<CourseEvent, CourseState> {
  final CourseRepository _courseRepo;
  get course => _courses;
  final List<Course> _courses = [];
  CourseBloc(this._courseRepo) : super(CourseInitial()) {
    on<CourseStarted>(_onCourseStarted);
    on<CourseRequested>(_onCourseRequested);
    on<CourseAddRequested>(_onCourseAddRequested);
    on<CourseUpdate>(_onCourseUpdate);
    on<CourseDeleteRequested>(_onCourseDeleteRequested);
  }
  void _onCourseUpdate(CourseUpdate event, Emitter<CourseState> emit) async {
    try {
      await _courseRepo.updateCourse(event.updatedCourse);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _onCourseStarted(CourseStarted event, Emitter<CourseState> emit) async {
    emit(CourseLoading());
    try {
      final Result result = await _courseRepo.getAllCourses(event.user.uid);
      if (result.isSuccess) {
        _courses.clear();
        _courses.addAll(result.data);
        return emit(CourseSuccess(courses: _courses));
      }
    } catch (e) {
      emit(CourseFailure(courses: [], errorMessage: e.toString()));
    }
    emit(CourseInitial());
  }

  void _onCourseDeleteRequested(
    CourseDeleteRequested event,
    Emitter<CourseState> emit,
  ) async {
    emit(CourseLoading());
    try {
      final Result result = await _courseRepo.deleteCourse(event.course);
      if (result.isSuccess) {
        _courses.clear();
        _courses.addAll(result.data);
        return emit(CourseSuccess(courses: _courses));
      }
    } catch (e) {
      return emit(CourseFailure(courses: _courses, errorMessage: e.toString()));
    }
  }

  void _onCourseAddRequested(
    CourseAddRequested event,
    Emitter<CourseState> emit,
  ) async {
    emit(CourseLoading());
    try {
      final Result result = await _courseRepo.addCourse(
        event.uid,
        event.name,
        event.description,
      );
      if (result.isSuccess) {
        _courses.add(result.data);
        return emit(CourseSuccess(courses: _courses));
      } else {
        return emit(
          CourseFailure(
            courses: _courses,
            errorMessage: 'There is some error in adding Course',
          ),
        );
      }
    } catch (e) {
      emit(CourseFailure(courses: _courses, errorMessage: e.toString()));
    }
  }

  void _onCourseRequested(
    CourseRequested event,
    Emitter<CourseState> emit,
  ) async {
    emit(CourseLoading());
    try {
      final Result result = await _courseRepo.getAllCourses(event.uid);
      if (result.isSuccess) {
        _courses.addAll(result.data);
        return emit(CourseSuccess(courses: result.data));
      } else {
        return emit(
          CourseFailure(
            courses: _courses,
            errorMessage: 'There is some error retrieving the Courses',
          ),
        );
      }
    } catch (e) {
      return emit(CourseFailure(courses: _courses, errorMessage: e.toString()));
    }
  }
}
