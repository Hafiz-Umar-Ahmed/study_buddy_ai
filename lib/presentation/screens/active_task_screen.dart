import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/auth_bloc/auth_bloc.dart';
import 'package:study_buddy_ai/bloc/topic_bloc/topic_bloc.dart';
import 'package:study_buddy_ai/models/topic.dart';
import 'package:study_buddy_ai/presentation/widgets/topic_card.dart';
import 'package:study_buddy_ai/utils/colors.dart';

// ignore: must_be_immutable
class ActiveTaskScreen extends StatefulWidget {
  ActiveTaskScreen({super.key, required this.uid});
  static final String routeName = '/ActiveTaskScreen';
  String uid;
  @override
  State<ActiveTaskScreen> createState() => _ActiveTaskScreenState();
}

class _ActiveTaskScreenState extends State<ActiveTaskScreen> {
  int completed = 0;

  @override
  Widget build(BuildContext context) {
    final userUID = context.select<AuthBloc, String?>((bloc) {
      final state = bloc.state;
      return (state is AuthSuccess) ? state.user!.uid : null;
    });
    if (userUID != null) {
      widget.uid = userUID;
      context.read<TopicBloc>().add(TopicsByUidRequested(uid: userUID));
    }

    return Scaffold(
      body: BlocBuilder<TopicBloc, TopicState>(
        builder: (context, state) {
          if (state is TopicLoading) {
            return Center(
              child: CircularProgressIndicator(backgroundColor: Colors.black),
            );
          }
          if (state is TopicInitial) {
            return Center(
              child: Text(
                'No Active Task Right Now',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
          if (state is TopicFirestoreSuccess) {
            final List<Topic> activeTopics = state.activeTopics;

            return ListView.builder(
              itemCount: activeTopics.length,
              itemBuilder: (context, index) {
                final randomColor = color[Random().nextInt(color.length)];
                Topic topic = activeTopics[index];
                return TopicCard(
                  topic: topic,
                  color: randomColor,
                  onSelectionChanged: (value) {
                    if (value) {
                      completed++;
                    } else {
                      completed--;
                    }
                    activeTopics[index].isCompleted = value;
                  },
                );
              },
            );
          }
          if (state is TopicFirestoreFailure || state is TopicServerFaliure) {
            context.read<TopicBloc>().add(
              TopicsByUidRequested(uid: widget.uid),
            );
          }
          return Center(
            child: Text(
              'There is some issue in getting data\nPlease Try Again!',
            ),
          );
        },
      ),
    );
  }
}
