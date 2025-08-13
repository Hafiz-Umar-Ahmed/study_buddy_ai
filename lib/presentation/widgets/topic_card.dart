import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study_buddy_ai/models/topic.dart';
import 'package:study_buddy_ai/models/topic_data.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textbutton.dart';
// Adjust the path based on your file structure

class TopicCard extends StatefulWidget {
  final Topic topic;
  final Color color;
  final String? moduleName;
  final Function(bool) onSelectionChanged;

  const TopicCard({
    super.key,
    required this.topic,
    required this.color,
    required this.onSelectionChanged,
    this.moduleName,
  });

  @override
  State<TopicCard> createState() => _TopicCardState();
}

class _TopicCardState extends State<TopicCard> {
  String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  void onCompleted(bool value) {
    widget.onSelectionChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    ExpansibleController controller = ExpansibleController();

    final TopicData topicData = widget.topic.topicData;
    return Card(
      color: widget.topic.isActive
          ? widget.color
          : widget.color.withValues(alpha: 0.7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: widget.topic.isActive ? 4 : 2,
      child: ExpansionTile(
        initiallyExpanded: widget.topic.isActive,
        controller: controller,
        //backgroundColor: color,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: widget.topic.isActive
            ? Row(
                children: [
                  const Text('['),
                  const Icon(Icons.circle, color: Colors.red, size: 14),
                  const Text(' Active] '),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      topicData.topic,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        decoration: widget.topic.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              )
            : Text(
                topicData.topic,
                style: TextStyle(
                  decoration: widget.topic.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
        subtitle: Text(
          '${topicData.hours} hrs | ${formatDate(topicData.startDate)} - ${formatDate(topicData.endDate)}',
        ),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),

        children: [
          widget.moduleName != null
              ? RichText(
                  text: TextSpan(
                    text: 'Module Name:',
                    children: <InlineSpan>[
                      TextSpan(
                        text: widget.moduleName,
                        style: TextStyle(
                          decoration: widget.topic.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          fontSize: 14,
                          color: Colors.black87,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                    style: TextStyle(
                      decoration: widget.topic.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      fontSize: 15,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : SizedBox(width: 0.01, height: 0.01),
          RichText(
            text: TextSpan(
              text: 'Topic Name: ',
              children: <InlineSpan>[
                TextSpan(
                  text: topicData.topic,
                  style: TextStyle(
                    decoration: widget.topic.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
              style: TextStyle(
                decoration: widget.topic.isCompleted
                    ? TextDecoration.lineThrough
                    : null,
                fontSize: 15,
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          RichText(
            text: TextSpan(
              text: '\nSummary: ',
              children: <InlineSpan>[
                TextSpan(
                  text: topicData.summary,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.normal,
                    decoration: widget.topic.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ],
              style: TextStyle(
                decoration: widget.topic.isCompleted
                    ? TextDecoration.lineThrough
                    : null,
                fontSize: 15,
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              text: 'Study Days: ',
              children: <InlineSpan>[
                TextSpan(
                  text: topicData.days.join(', '),
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Divider(),
          const Text(
            "Checklist:",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          ...topicData.checkList.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.checklist_rtl_sharp, size: 20),
              title: Text(
                item,
                style: TextStyle(
                  decoration: widget.topic.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
          ),
          CustomTextbutton(
            onPressedFunction: () {
              setState(() {
                widget.topic.isCompleted = !(widget.topic.isCompleted);
                if (widget.topic.isCompleted) {
                  if (!controller.isExpanded) {
                    debugPrint('${controller.isExpanded}');
                    controller.expand();
                  }
                  controller.collapse();
                }
              });
              onCompleted(widget.topic.isCompleted);
            },
            text: 'completed',
            color: Colors.black,
            textColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
