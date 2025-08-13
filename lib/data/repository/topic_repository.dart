import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:study_buddy_ai/data/data_provider/topic_methods.dart';
import 'package:study_buddy_ai/models/module.dart';
import 'package:study_buddy_ai/models/result.dart';
import 'package:study_buddy_ai/models/topic.dart';
import 'package:study_buddy_ai/models/topic_data.dart';

class TopicRepository {
  final TopicMethods _topicMethods;

  TopicRepository(this._topicMethods);

  //----FireStore Requests
  //Course and UID requests
  Future<Result> getTopicByUID(String uid) async {
    try {
      final topics = await _topicMethods.getTopicsByUID(uid);
      if (topics.isNotEmpty) {
        return Result.success(topics);
      }
    } catch (e) {
      return Result.error(e.toString());
    }
    return Result.error('Some error occured in database');
  }

  Future<List<String>?> deleteTopicbyCourseID(String courseID) async {
    return await _topicMethods.deleteTopicsByCourseID(courseID);
  }

  //Modules And Topics
  Future<Result> getTopics(String moduleID) async {
    try {
      final topics = await _topicMethods.getTimelineFromModule(moduleID);
      if (topics.isNotEmpty) {
        return Result.success(topics);
      }
    } catch (e) {
      return Result.error(e.toString());
    }
    return Result.error('Some error occured in database');
  }

  Future<void> updateTopic(Topic updatedTopic) async {
    try {
      await _topicMethods.updateTimeLine(updatedTopic);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<List<String>?> deleteTopicByModule(String moduleID) async {
    try {
      return await _topicMethods.deleteTimeLinesByModuleID(moduleID);
    } catch (e) {
      debugPrint(e.toString());
    }
    return null;
  }

  Future<Result> addTopic(
    String uid,
    Module module,
    List<TopicData> topicData,
  ) async {
    try {
      final List<Topic> savedTopic = [];
      for (var t in topicData) {
        Topic tempTopic = Topic(
          uid: uid,
          courseID: module.courseID,
          moduleID: module.moduleID,
          topicData: t,
          topicID: '',
        );
        savedTopic.add(await _topicMethods.saveTimeline(tempTopic));
      }
      return Result.success(savedTopic);
    } catch (e) {
      return Result.error(e.toString());
    }
  }

  //------Server Requests

  Future<Result> generateTopics({
    final dynamic data,
    required Module module,
    required int dailyHours,
    required String studyDays,
  }) async {
    late final http.MultipartRequest request;

    if (data is File) {
      request = await _topicMethods.serverPDFRequest(
        data,
        module,
        dailyHours,
        studyDays,
      );
    } else if (data is String) {
      request = _topicMethods.serverCourseRequest(
        data,
        module,
        dailyHours,
        studyDays,
      );
    } else if (data is List<String>) {
      request = _topicMethods.serverTopicsRequest(
        data,
        module,
        dailyHours,
        studyDays,
      );
    } else {
      return Result.error('Some fields are empty');
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      //debugPrint("RAW RESPONSE: ${response.body}", wrapWidth: 1024);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final timeline = data['timeline'] as List;
        final List<TopicData> topics = [];
        for (var item in timeline) {
          List<String> checklist = List<String>.from(item['checklist'] ?? []);
          DateTime startDate = DateTime.parse(item['startDate']);
          DateTime endDate = DateTime.parse(item['endDate']);
          String topic = item['topic'] as String;
          String summary = item['summary'] as String;
          List<String> days = List<String>.from(item['days'] ?? []);
          double hours = (item['hours'] is int)
              ? (item['hours'] as int).toDouble()
              : item['hours'] as double;
          for (String f in checklist) {
            debugPrint(f);
          }
          TopicData temp = TopicData(
            startDate: startDate,
            endDate: endDate,
            topic: topic,
            summary: summary,
            checkList: checklist,
            days: days,
            hours: hours,
          );
          topics.add(temp);
        }

        return Result.success(topics);
      } else {
        return Result.error('Server error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('An error occurred: $e');
      return Result.error('An error occurred: $e');
    }
  }
}
