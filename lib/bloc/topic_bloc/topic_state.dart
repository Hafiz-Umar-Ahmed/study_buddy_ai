part of 'topic_bloc.dart';

@immutable
sealed class TopicState {}

final class TopicInitial extends TopicState {}

final class TopicLoading extends TopicState {}

final class TopicServerFaliure extends TopicState {
  final String errorMessage;

  TopicServerFaliure({required this.errorMessage});
}

final class TopicFirestoreSuccess extends TopicState {
  final List<Topic> topics;
  final List<Topic> activeTopics;

  TopicFirestoreSuccess({required this.activeTopics, required this.topics});
}

final class TopicFirestoreFailure extends TopicState {
  final String errorMessage;

  TopicFirestoreFailure({required this.errorMessage});
}
