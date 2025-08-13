import 'dart:convert';

enum ModuleType {
  finalsPrep,
  quizPrep,
  exploration,
  deepDive,
  revision,
  assignments,
  crashCourse,
  practiceOnly,
  backlog,
  projectPrep,
  presentationPrep,
  groupStudy,
  conceptBrushUp,
  readingMaterial,
}

String moduleTypeToReadable(ModuleType type) {
  return type
      .toString()
      .split('.')
      .last
      .replaceAllMapped(RegExp(r'[A-Z]'), (match) => ' ${match.group(0)}')
      .replaceFirstMapped(
        RegExp(r'^[a-z]'),
        (match) => match.group(0)!.toUpperCase(),
      );
}

// Convert back if needed
ModuleType moduleTypeFromReadable(String value) {
  return ModuleType.values.firstWhere(
    (e) => moduleTypeToReadable(e) == value,
    orElse: () => ModuleType.exploration,
  );
}

ModuleType moduleTypeFromString(String value) {
  return ModuleType.values.firstWhere(
    (e) => e.toString().split('.').last == value,
    orElse: () => ModuleType.exploration, // fallback
  );
}

String moduleTypeToString(ModuleType type) {
  return type.toString().split('.').last;
}

class Module {
  final String courseID;
  final String moduleID;
  final String title;
  final ModuleType type;
  final DateTime startDate;
  final int durationInDays;
  int totalTasks;
  int completedTasks;
  Module({
    required this.totalTasks,
    required this.completedTasks,
    required this.courseID,
    required this.moduleID,
    required this.type,
    required this.title,
    required this.durationInDays,
    required this.startDate,
  });
  Module copyWith({
    String? courseID,
    String? moduleID,
    String? title,
    ModuleType? type,
    DateTime? startDate,
    int? durationInDays,
    int? totalTasks,
    int? completedTasks,
  }) {
    return Module(
      totalTasks: totalTasks ?? this.totalTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      courseID: courseID ?? this.courseID,
      moduleID: moduleID ?? this.moduleID,
      type: type ?? this.type,
      title: title ?? this.title,
      durationInDays: durationInDays ?? this.durationInDays,
      startDate: startDate ?? this.startDate,
    );
  }

  Module compare(Module newModule) {
    return copyWith(
      courseID: newModule.courseID != courseID ? newModule.courseID : null,
      moduleID: newModule.moduleID != moduleID ? newModule.moduleID : null,
      title: newModule.title != title ? newModule.title : null,
      type: newModule.type != type ? newModule.type : null,
      durationInDays: newModule.durationInDays != durationInDays
          ? newModule.durationInDays
          : null,
      startDate: newModule.startDate != startDate ? newModule.startDate : null,
      completedTasks: newModule.completedTasks != completedTasks
          ? newModule.completedTasks
          : null,
      totalTasks: newModule.totalTasks != totalTasks
          ? newModule.totalTasks
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'moduleID': moduleID,
      'courseID': courseID,
      'type': moduleTypeToString(type),
      'title': title,
      'durationInDays': durationInDays,
      'startDate': startDate.millisecondsSinceEpoch,
      'totalTasks': totalTasks,
      'completedTasks': completedTasks,
    };
  }

  factory Module.fromMap(Map<String, dynamic> map) {
    return Module(
      moduleID: map['moduleID'],
      type: moduleTypeFromString(map['type']),
      title: map['title'],
      durationInDays: map['durationInDays'],
      startDate: DateTime.fromMillisecondsSinceEpoch(map['startDate']),
      courseID: map['courseID'],
      completedTasks: map['completedTasks'],
      totalTasks: map['totalTasks'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Module.fromJson(String source) => Module.fromMap(json.decode(source));
}
