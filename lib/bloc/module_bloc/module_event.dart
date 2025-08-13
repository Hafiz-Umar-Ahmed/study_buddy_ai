part of 'module_bloc.dart';

@immutable
sealed class ModuleEvent {}

final class ModuleUpdateRequest extends ModuleEvent {
  final Module updatedModule;

  ModuleUpdateRequest({required this.updatedModule});
}

final class ModulesRequested extends ModuleEvent {
  final String courseID;

  ModulesRequested({required this.courseID});
}

final class ModuleDeleteRequest extends ModuleEvent {
  final Module module;

  ModuleDeleteRequest({required this.module});
}

final class ModuleDeletebyCourseIDRequest extends ModuleEvent {
  final String courseID;

  ModuleDeletebyCourseIDRequest({required this.courseID});
}

final class ModuleAddRequest extends ModuleEvent {
  final String courseID;
  final String? name;
  final ModuleType? type;
  final DateTime startDate;
  final String? durationInDays;

  ModuleAddRequest({
    required this.courseID,
    required this.name,
    required this.type,
    required this.startDate,
    required this.durationInDays,
  });
}
