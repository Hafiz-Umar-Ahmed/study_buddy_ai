import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/auth_bloc/auth_bloc.dart';
import 'package:study_buddy_ai/bloc/topic_bloc/topic_bloc.dart';
import 'package:study_buddy_ai/models/module.dart';
import 'package:study_buddy_ai/models/topic.dart';
import 'package:study_buddy_ai/models/user.dart' as model;
import 'package:study_buddy_ai/presentation/widgets/custom_textbutton.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textfield.dart';
import 'package:study_buddy_ai/presentation/widgets/multidays_selector.dart';
import 'package:study_buddy_ai/presentation/widgets/topic_card.dart';
import 'package:study_buddy_ai/presentation/widgets/topic_input_selector.dart';

class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key, required this.color, required this.module});
  final Color color;
  final Module module;

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  String _selectedDays = 'Monday';
  List<Topic> topics = [];
  int completed = 0;
  void _handleDaySelection(String selected) {
    _selectedDays = selected;
  }

  @override
  void initState() {
    super.initState();
    // Dispatch the TopicRequested event only once
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TopicBloc>().add(
        TopicRequested(moduleID: widget.module.moduleID),
      );
    });
  }

  void _prepareDataForReturn() {
    widget.module.completedTasks = completed;
  }

  void _saveUpdatedTopics(List<Topic> topics) {
    for (var t in topics) {
      context.read<TopicBloc>().add(TopicUpdateRequest(updatedTopic: t));
    }
  }

  @override
  Widget build(BuildContext context) {
    TextEditingController dailyController = TextEditingController();

    final user = context.select<AuthBloc, model.User?>((bloc) {
      final state = bloc.state;
      return (state is AuthSuccess) ? state.user : null;
    });
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _prepareDataForReturn();
          if (topics.isNotEmpty) {
            _saveUpdatedTopics(topics);
          }
          Navigator.pop(context, widget.module);
        }
      },
      child: Scaffold(
        body: BlocBuilder<TopicBloc, TopicState>(
          builder: (context, state) {
            dynamic topicInputData;
            if (state is TopicLoading) {
              return Center(child: CircularProgressIndicator());
            }
            if (state is TopicFirestoreFailure) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
              });
              return Center(
                child: CustomTextbutton(
                  onPressedFunction: () {
                    context.read<TopicBloc>().add(
                      TopicRequested(moduleID: widget.module.moduleID),
                    );
                  },
                  text: 'Try Again',
                  color: widget.color,
                  textColor: Colors.black,
                ),
              );
            }
            if (state is TopicFirestoreSuccess) {
              topics.clear();
              topics = state.topics;
              widget.module.totalTasks = topics.length;
              for (Topic t in topics) {
                if (t.isCompleted) {
                  completed++;
                }
              }
            }
            if (state is TopicInitial) {
              return SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                    left: 20,
                    right: 20,
                    top: 30,
                  ),
                  child: Wrap(
                    children: [
                      Center(
                        child: Container(
                          height: 5,
                          width: 60,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Add New Module',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 20),
                      CustomTextfield(
                        text: 'Daily hours',
                        controller: dailyController,
                        inputType: TextInputType.number,
                      ),
                      MultidaysSelector(
                        color: widget.color,
                        onSelectionChanged: _handleDaySelection,
                      ),
                      TopicInputSelector(
                        color: widget.color,
                        onInputChanged: (data) {
                          topicInputData = data;
                        },
                      ),

                      SizedBox(height: 10),
                      CustomTextbutton(
                        onPressedFunction: () {
                          if (user != null) {
                            context.read<TopicBloc>().add(
                              TopicDataRequested(
                                data: topicInputData,
                                uid: user.uid,
                                module: widget.module,
                                dailyHours: dailyController.text.trim(),
                                studyDays: _selectedDays,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error in getting user Data'),
                              ),
                            );
                          }
                        },
                        text: 'Generate',
                        color: Colors.black,
                        textColor: Colors.white,
                      ),
                    ],
                  ),
                ),
              );
            }

            return CustomScrollView(
              slivers: <Widget>[
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  backgroundColor: widget.color,
                  elevation: 4,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(24),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    centerTitle: true,
                    titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                    title: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        widget.module.title,
                        maxLines: 2,
                        overflow: TextOverflow.fade,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                          shadows: [
                            Shadow(
                              color: Colors.white.withOpacity(0.3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                widget.color,
                                widget.color.withOpacity(0.7),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 70,
                          left: MediaQuery.of(context).size.width / 2 - 70,
                          child: Text('Total Topics : ${topics.length}'),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: topics.length,
                  itemBuilder: (context, index) {
                    final topic = topics[index];
                    return TopicCard(
                      onSelectionChanged: (value) {
                        if (value) {
                          completed++;
                        } else {
                          completed--;
                        }
                        topics[index].isCompleted = value;
                      },
                      topic: topic,
                      color: widget.color,
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
