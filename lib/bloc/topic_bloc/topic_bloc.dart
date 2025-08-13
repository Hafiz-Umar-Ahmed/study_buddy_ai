import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/data/repository/topic_repository.dart';
import 'package:study_buddy_ai/models/module.dart';
import 'package:study_buddy_ai/models/result.dart';
import 'package:study_buddy_ai/models/topic.dart';
import 'package:study_buddy_ai/utils/function.dart';
import 'package:study_buddy_ai/utils/flutter_local_notification_class.dart';

part 'topic_event.dart';
part 'topic_state.dart';

class TopicBloc extends Bloc<TopicEvent, TopicState> {
  final TopicRepository _topicRepo;
  final FlutterLocalNotificationClass _notificationClass;
  List<Topic> activeTopics = [];
  TopicBloc(this._notificationClass, this._topicRepo) : super(TopicInitial()) {
    on<TopicDataRequested>(_onTopicDataRequested);
    on<TopicRequested>(_onTopicRequested);
    on<TopicUpdateRequest>(_onTopicUpdateRequest);
    on<TopicDeletebyModuleRequest>(_onTopicDeletebyModuleRequest);
    on<TopicDeletebyCourseIDRequested>(_onTopicDeletebyCourseIDRequested);
    on<TopicsByUidRequested>(_onTopicsByUidRequested);
  }
  //FirestoreRequests
  _onTopicsByUidRequested(
    TopicsByUidRequested event,
    Emitter<TopicState> emit,
  ) async {
    emit(TopicLoading());
    try {
      final Result result = await _topicRepo.getTopicByUID(event.uid);
      if (result.isSuccess) {
        final List<Topic> topics = result.data;
        _notificationClass.scheduleTopicsNotifications(topics);
        activeTopics.clear();
        for (Topic t in topics) {
          if (isActiveFunction(t)) {
            activeTopics.add(t);
          }
        }
        if (activeTopics.isNotEmpty) {
          return emit(
            TopicFirestoreSuccess(
              activeTopics: activeTopics,
              topics: <Topic>[],
            ),
          );
        }
      }
    } catch (e) {
      return emit(TopicInitial());
    }
    return emit(TopicInitial());
  }

  _onTopicDeletebyCourseIDRequested(
    TopicDeletebyCourseIDRequested event,
    Emitter<TopicState> emit,
  ) async {
    try {
      final ids = await _topicRepo.deleteTopicbyCourseID(event.courseID);
      if (ids != null) {
        _notificationClass.cancelScheduledNotification(topics: ids);
      }
    } catch (e) {
      return debugPrint(e.toString());
    }
  }

  _onTopicDeletebyModuleRequest(
    TopicDeletebyModuleRequest event,
    Emitter<TopicState> emit,
  ) async {
    try {
      final topicIDs = await _topicRepo.deleteTopicByModule(event.moduleID);
      if (topicIDs != null) {
        return await _notificationClass.cancelScheduledNotification(
          topics: topicIDs,
        );
      }
    } catch (e) {
      return debugPrint(e.toString());
    }
  }

  _onTopicUpdateRequest(
    TopicUpdateRequest event,
    Emitter<TopicState> emit,
  ) async {
    try {
      _topicRepo.updateTopic(event.updatedTopic);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  _onTopicRequested(TopicRequested event, Emitter<TopicState> emit) async {
    emit(TopicLoading());
    try {
      debugPrint('moduleID:${event.moduleID}');
      final Result result = await _topicRepo.getTopics(event.moduleID);
      //debugPrint('we here ${result.isSuccess}');
      if (result.isSuccess) {
        List<Topic> topics = result.data;

        for (int i = 0; i < topics.length; i++) {
          topics[i].isActive = isActiveFunction(topics[i]);
        }

        return emit(
          TopicFirestoreSuccess(topics: topics, activeTopics: activeTopics),
        );
      }
      return emit(TopicInitial());
    } catch (e) {
      return emit(TopicFirestoreFailure(errorMessage: e.toString()));
    }
  }

  //server Requests
  _onTopicDataRequested(
    TopicDataRequested event,
    Emitter<TopicState> emit,
  ) async {
    emit(TopicLoading());
    final dynamic data = event.data;
    final Module module = event.module;
    final String? dailyHours = event.dailyHours;
    final String? studyDays = event.studyDays;

    if (data == null) {
      emit(TopicServerFaliure(errorMessage: 'Please input topics correctly'));
      emit(TopicInitial());
    }
    if (dailyHours == null) {
      emit(
        TopicServerFaliure(
          errorMessage: 'Please input Daily Learning Hours correctly',
        ),
      );
      return emit(TopicInitial());
    }
    if (studyDays == null) {
      emit(
        TopicServerFaliure(
          errorMessage: 'Please input Learning Days correctly',
        ),
      );
      return emit(TopicInitial());
    }
    try {
      final Result topicDataResult = await _topicRepo.generateTopics(
        data: data,
        module: module,
        dailyHours: int.parse(dailyHours),
        studyDays: studyDays,
      );
      if (topicDataResult.isSuccess) {
        final Result topicResult = await _topicRepo.addTopic(
          event.uid,
          event.module,
          topicDataResult.data,
        );
        if (topicResult.isSuccess) {
          List<Topic> topics = topicResult.data;
          for (int i = 0; i < topics.length; i++) {
            topics[i].isActive = isActiveFunction(topics[i]);
          }
          _notificationClass.scheduleTopicsNotifications(topics);
          return emit(
            TopicFirestoreSuccess(topics: topics, activeTopics: activeTopics),
          );
        }
        return emit(
          TopicFirestoreFailure(
            errorMessage:
                topicResult.errorMessage ?? 'Some Error in firestore functions',
          ),
        );
      }
      return emit(
        TopicServerFaliure(
          errorMessage:
              topicDataResult.errorMessage ?? 'Some Internal Server Error',
        ),
      );
    } catch (e) {
      return (TopicServerFaliure(
        errorMessage: 'An error occurred: ${e.toString()}',
      ));
    }
  }
}
