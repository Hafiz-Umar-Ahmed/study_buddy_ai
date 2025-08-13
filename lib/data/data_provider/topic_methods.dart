import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/rendering.dart';
import 'package:http/http.dart' as http;
import 'package:study_buddy_ai/models/module.dart';
import 'package:study_buddy_ai/models/topic.dart';

class TopicMethods {
  String url = 'http://10.0.2.2:8000/timeline/';
  final _topicRef = FirebaseFirestore.instance.collection('topics');

  //firestore Methods
  //Course Requests and UID requests

  //getAllCoursesBy UId so it can be scheduled in the starting of the app
  Future<List<Topic>> getTopicsByUID(String uid) async {
    final snapshot = await _topicRef.where('uid', isEqualTo: uid).get();
    final topics = snapshot.docs.map((doc) {
      dynamic data = doc.data();
      return Topic.fromMap(data);
    }).toList();
    return topics;
  }

  //delete all topics by course id so deleting the course will delete all the related data
  Future<List<String>?> deleteTopicsByCourseID(String courseID) async {
    final querySnapshot = await _topicRef
        .where('courseID', isEqualTo: courseID)
        .get();
    List<String> topicIDs = []; //will help in deactiviating the notifications

    if (querySnapshot.docs.isNotEmpty) {
      for (var doc in querySnapshot.docs) {
        topicIDs.add(doc.id);
        await _topicRef.doc(doc.id).delete();
      }
      return topicIDs;
    } else {
      return null;
    }
  }

  // Module and Topic Requestes
  Future<Topic> saveTimeline(Topic topic) async {
    final docRef = _topicRef.doc();
    final updatedTopic = topic.copyWith(topicID: docRef.id);
    await docRef.set(updatedTopic.toMap());
    return updatedTopic;
  }

  Future<List<Topic>> getTimelineFromModule(String moduleID) async {
    final snapshot = await _topicRef
        .where('moduleID', isEqualTo: moduleID)
        .get();

    final topics = snapshot.docs.map((doc) {
      dynamic data = doc.data();
      return Topic.fromMap(data);
    }).toList();

    if (topics.isNotEmpty) {
      debugPrint('First topic moduleID: ${topics[0].moduleID}');
    } else {
      debugPrint('No topics found for moduleID: $moduleID');
    }

    return topics;
  }

  Future<void> updateTimeLine(Topic updatedTopic) async {
    await _topicRef.doc(updatedTopic.topicID).update(updatedTopic.toMap());
  }

  Future<List<String>?> deleteTimeLinesByModuleID(String moduleID) async {
    final querySnapshot = await _topicRef
        .where('moduleID', isEqualTo: moduleID)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      List<String> ids = [];
      for (var doc in querySnapshot.docs) {
        ids.add(doc.id);
        await _topicRef.doc(doc.id).delete();
      }
      return ids;
    }
    return null;
  }

  // backend Methods
  serverPDFRequest(
    File file,
    Module module,
    int dailyHours,
    String studyDays,
  ) async {
    final uri = Uri.parse('${url}from-pdf');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          filename: file.path.split('/').last,
        ),
      )
      ..fields['module_type'] = module.type.toString()
      ..fields['duration_days'] = '${module.durationInDays}'
      ..fields['study_days'] = studyDays
      ..fields['daily_hours'] = '$dailyHours'
      ..fields['start_date'] = module.startDate.toString().split(' ')[0];
    return request;
  }

  serverTopicsRequest(
    List<String> topics,
    Module module,
    int dailyHours,
    String studyDays,
  ) {
    final uri = Uri.parse('${url}from-topics');
    final request = http.MultipartRequest('POST', uri)
      ..fields['topics'] = topics
          .join(',') // or any delimiter you’ll parse later
      ..fields['module_type'] = module.type.toString()
      ..fields['duration_days'] = '${module.durationInDays}'
      ..fields['study_days'] = studyDays
      ..fields['daily_hours'] = '$dailyHours'
      ..fields['start_date'] = module.startDate.toString().split(' ')[0];

    return request;
  }

  serverCourseRequest(
    String courseName,
    Module module,
    int dailyHours,
    String studyDays,
  ) {
    final uri = Uri.parse('${url}from-course');
    final request = http.MultipartRequest('POST', uri)
      ..fields['course_name'] = courseName
      ..fields['module_type'] = module.type.toString()
      ..fields['duration_days'] = '${module.durationInDays}'
      ..fields['study_days'] = studyDays
      ..fields['daily_hours'] = '$dailyHours'
      ..fields['start_date'] = module.startDate.toString().split(' ')[0];
    debugPrint(request.toString());
    return request;
  }
}
