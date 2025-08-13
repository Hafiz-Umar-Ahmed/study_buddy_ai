part of 'topic_bloc.dart';

@immutable
sealed class TopicEvent {}

final class TopicDataRequested extends TopicEvent {
  final dynamic data;
  final Module module;
  final String? dailyHours;
  final String? studyDays;
  final String uid;

  TopicDataRequested({
    required this.uid,
    required this.data,
    required this.module,
    required this.dailyHours,
    required this.studyDays,
  });
}

final class TopicsByUidRequested extends TopicEvent {
  final String uid;

  TopicsByUidRequested({required this.uid});
}

final class TopicDeletebyCourseIDRequested extends TopicEvent {
  final String courseID;

  TopicDeletebyCourseIDRequested({required this.courseID});
}

final class TopicRequested extends TopicEvent {
  final String moduleID;

  TopicRequested({required this.moduleID});
}

final class TopicUpdateRequest extends TopicEvent {
  final Topic updatedTopic;

  TopicUpdateRequest({required this.updatedTopic});
}

final class TopicDeletebyModuleRequest extends TopicEvent {
  final String moduleID;
  //List of IDs to cancel notifications

  TopicDeletebyModuleRequest({required this.moduleID});
}
