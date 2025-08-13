// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:flutter/foundation.dart';

class TopicData {
  final DateTime startDate;
  final DateTime endDate;
  final String topic;
  final String summary;
  final List<String> checkList;
  final List<String> days;
  final double hours;

  TopicData({
    required this.startDate,
    required this.endDate,
    required this.topic,
    required this.summary,
    required this.checkList,
    required this.days,
    required this.hours,
  });

  TopicData copyWith({
    DateTime? startDate,
    DateTime? endDate,
    String? topic,
    String? summary,
    List<String>? checkList,
    List<String>? days,
    double? hours,
  }) {
    return TopicData(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      topic: topic ?? this.topic,
      summary: summary ?? this.summary,
      checkList: checkList ?? this.checkList,
      days: days ?? this.days,
      hours: hours ?? this.hours,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'topic': topic,
      'summary': summary,
      'checkList': checkList,
      'days': days,
      'hours': hours,
    };
  }

  factory TopicData.fromMap(Map<String, dynamic> map) {
    return TopicData(
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      topic: map['topic'] as String,
      summary: map['summary'] as String,
      checkList: List<String>.from(map['checkList'] ?? []),
      days: List<String>.from(map['days'] ?? []),
      hours: (map['hours'] is int)
          ? (map['hours'] as int).toDouble()
          : map['hours'] as double,
    );
  }

  String toJson() => json.encode(toMap());

  factory TopicData.fromJson(String source) =>
      TopicData.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'TopicData(startDate: $startDate, endDate: $endDate, topic: $topic, summary: $summary, checkList: $checkList, days: $days, hours: $hours)';
  }

  @override
  bool operator ==(covariant TopicData other) {
    if (identical(this, other)) return true;

    return other.startDate == startDate &&
        other.endDate == endDate &&
        other.topic == topic &&
        other.summary == summary &&
        listEquals(other.checkList, checkList) &&
        listEquals(other.days, days) &&
        other.hours == hours;
  }

  @override
  int get hashCode {
    return startDate.hashCode ^
        endDate.hashCode ^
        topic.hashCode ^
        summary.hashCode ^
        checkList.hashCode ^
        days.hashCode ^
        hours.hashCode;
  }

  static TopicData topicDataMaker(dynamic map) {
    final item = map;
    List<String> checklist = List<String>.from(item['checklist'] ?? []);
    DateTime startDate = DateTime.parse(item['startDate']);
    DateTime endDate = DateTime.parse(item['endDate']);
    String topic = item['topic'] as String;
    String summary = item['summary'] as String;
    List<String> days = List<String>.from(item['days'] ?? []);
    double hours = (item['hours'] is int)
        ? (item['hours'] as int).toDouble()
        : item['hours'] as double;
    TopicData temp = TopicData(
      startDate: startDate,
      endDate: endDate,
      topic: topic,
      summary: summary,
      checkList: checklist,
      days: days,
      hours: hours,
    );
    return temp;
  }
}
