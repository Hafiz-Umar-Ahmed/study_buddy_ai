import 'package:study_buddy_ai/models/topic.dart';

bool isActiveFunction(Topic topic) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final startDate = DateTime(
    topic.topicData.startDate.year,
    topic.topicData.startDate.month,
    topic.topicData.startDate.day,
  );
  final endDate = DateTime(
    topic.topicData.endDate.year,
    topic.topicData.endDate.month,
    topic.topicData.endDate.day,
  );

  return today.isAtSameMomentAs(startDate) ||
      today.isAtSameMomentAs(endDate) ||
      (today.isAfter(startDate) && today.isBefore(endDate));
}
