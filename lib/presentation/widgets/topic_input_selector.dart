import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:study_buddy_ai/utils/colors.dart';

class TopicInputSelector extends StatefulWidget {
  final Function(dynamic data) onInputChanged;
  static final String multipleTopics = 'multiple_topics';
  static final String uploadPDF = 'upload_pdf';
  static final String singleTopic = 'single_topic';
  final Color color;
  const TopicInputSelector({
    super.key,
    required this.onInputChanged,
    required this.color,
  });

  @override
  State<TopicInputSelector> createState() => _TopicInputSelectorState();
}

class _TopicInputSelectorState extends State<TopicInputSelector> {
  String _mode =
      'upload_pdf'; // 'upload_pdf' | 'single_topic' | 'multiple_topics'
  final TextEditingController _singleTopicController = TextEditingController();
  final List<TextEditingController> _topicControllers = [];
  File? selectedFile;

  @override
  void initState() {
    super.initState();
    _topicControllers.add(TextEditingController());
  }

  void _update() {
    if (_mode == 'upload_pdf') {
      widget.onInputChanged(selectedFile);
    } else if (_mode == 'single_topic') {
      widget.onInputChanged(_singleTopicController.text.trim());
    } else if (_mode == 'multiple_topics') {
      final topics = _topicControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      widget.onInputChanged(topics);
    }
  }

  @override
  Widget build(BuildContext context) {
    Future<void> pickFile() async {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          selectedFile = File(result.files.single.path!);
        });
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Choose Input Type:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          DropdownButton<String>(
            value: _mode,
            items: const [
              DropdownMenuItem(
                value: 'upload_pdf',
                child: Text(
                  "Upload PDF",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              DropdownMenuItem(
                value: 'single_topic',
                child: Text(
                  "Enter Single Topic Name",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              DropdownMenuItem(
                value: 'multiple_topics',
                child: Text(
                  "Enter Full Topic List",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _mode = value!;
              });
              _update();
            },
            dropdownColor: Colors.white,
            icon: const Icon(Icons.arrow_drop_down_rounded),
            iconSize: 28,
            elevation: 4,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            underline: Container(height: 2, color: Colors.deepPurple),
            borderRadius: BorderRadius.circular(12),
          ),

          const SizedBox(height: 10),
          if (_mode == 'single_topic')
            TextField(
              controller: _singleTopicController,
              decoration: InputDecoration(
                labelText: 'Topic TopicName',
                labelStyle: const TextStyle(color: Colors.black87),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 16,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.black26,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryColor, width: 2),
                ),
              ),
              onChanged: (_) => _update(),
            ),
          if (_mode == 'upload_pdf')
            MaterialButton(
              onPressed: () {
                pickFile();
              },
              color: Colors.white,
              child: Text('Upload Course Outline'),
            ),
          if (_mode == 'multiple_topics')
            Column(
              children: [
                for (int i = 0; i < _topicControllers.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _topicControllers[i],
                            decoration: InputDecoration(
                              labelText: 'Topic ${i + 1}',
                              labelStyle: const TextStyle(
                                color: Colors.black87,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 16,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Colors.black26,
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                            onChanged: (_) => _update(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            setState(() {
                              _topicControllers.removeAt(i);
                            });
                            _update();
                          },
                        ),
                      ],
                    ),
                  ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _topicControllers.add(TextEditingController());
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: const Text("Add Topic"),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16),
//       child: TextField(
//         controller: controller,
//         keyboardType: inputType,
//         style: const TextStyle(color: Colors.black, fontSize: 16),
//         decoration: InputDecoration(
//           labelText: text,
//           labelStyle: const TextStyle(color: Colors.black87),
//           filled: true,
//           fillColor: Colors.white,
//           prefixIcon: iconData != null
//               ? Icon(iconData, color: primaryColor)
//               : null,
//           contentPadding: const EdgeInsets.symmetric(
//             vertical: 16,
//             horizontal: 16,
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: Colors.black26, width: 1.5),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: primaryColor, width: 2),
//           ),
//         ),
//       ),
//     );
