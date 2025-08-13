// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:study_buddy_ai/models/topic_data.dart';

class Topic {
  final String uid;
  final String courseID;
  final String moduleID;
  final String topicID;
  bool isCompleted;
  bool isActive;
  final TopicData topicData;

  Topic({
    required this.courseID,
    required this.uid,
    required this.moduleID,
    required this.topicID,
    this.isCompleted = false,
    this.isActive = true,
    required this.topicData,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'courseID': courseID,
      'moduleID': moduleID,
      'topicID': topicID,
      'isCompleted': isCompleted,
      'isActive': isActive,
      'topicData': topicData.toMap(),
    };
  }

  factory Topic.fromMap(Map<String, dynamic> map) {
    return Topic(
      courseID: map['courseID'] as String,
      uid: map['uid'] as String,
      moduleID: map['moduleID'] as String,
      topicID: map['topicID'] as String,
      isCompleted: map['isCompleted'] as bool,
      isActive: map['isActive'] as bool,
      topicData: TopicData.fromMap(map['topicData'] as Map<String, dynamic>),
    );
  }

  String toJson() => json.encode(toMap());

  factory Topic.fromJson(String source) =>
      Topic.fromMap(json.decode(source) as Map<String, dynamic>);

  Topic copyWith({
    String? uid,
    String? moduleID,
    String? topicID,
    String? courseID,
    bool? isCompleted,
    bool? isActive,
    TopicData? topicData,
  }) {
    return Topic(
      uid: uid ?? this.uid,
      courseID: courseID ?? this.courseID,
      moduleID: moduleID ?? this.moduleID,
      topicID: topicID ?? this.topicID,
      isCompleted: isCompleted ?? this.isCompleted,
      isActive: isActive ?? this.isActive,
      topicData: topicData ?? this.topicData,
    );
  }

  @override
  String toString() {
    return 'Topic(uid: $uid, moduleID: $moduleID, topicID: $topicID, isCompleted: $isCompleted, isActive: $isActive, topicData: $topicData, courseID: $courseID)';
  }

  @override
  bool operator ==(covariant Topic other) {
    if (identical(this, other)) return true;

    return other.uid == uid &&
        other.moduleID == moduleID &&
        other.topicID == topicID &&
        other.isCompleted == isCompleted &&
        other.isActive == isActive &&
        other.topicData == topicData &&
        other.courseID == courseID;
  }

  @override
  int get hashCode {
    return uid.hashCode ^
        moduleID.hashCode ^
        topicID.hashCode ^
        isCompleted.hashCode ^
        isActive.hashCode ^
        topicData.hashCode ^
        courseID.hashCode;
  }
}
