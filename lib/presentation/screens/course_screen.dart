import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/auth_bloc/auth_bloc.dart';
import 'package:study_buddy_ai/bloc/course_bloc/course_bloc.dart';
import 'package:study_buddy_ai/bloc/module_bloc/module_bloc.dart';
import 'package:study_buddy_ai/bloc/topic_bloc/topic_bloc.dart';
import 'package:study_buddy_ai/models/course.dart';
import 'package:study_buddy_ai/presentation/screens/auth_wrapper.dart';
import 'package:study_buddy_ai/presentation/screens/module_screen.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textbutton.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textfield.dart';
import 'package:study_buddy_ai/models/user.dart' as model;
import 'package:study_buddy_ai/utils/colors.dart';

class CourseScreen extends StatefulWidget {
  static final String routeName = '/CourseScreen';
  const CourseScreen({super.key});

  @override
  State<CourseScreen> createState() => _CourseScreen();
}

class _CourseScreen extends State<CourseScreen> {
  @override
  Widget build(BuildContext context) {
    TextEditingController nameController = TextEditingController();
    TextEditingController disController = TextEditingController();
    final user = context.select<AuthBloc, model.User?>((bloc) {
      final state = bloc.state;
      return (state is AuthSuccess) ? state.user : null;
    });
    if (user != null) {
      context.read<CourseBloc>().add(CourseStarted(user: user));
    }
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    content: Text('Do you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<AuthBloc>().add(AuthSignOutRequested());
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AuthWrapper(),
                            ),
                          );
                        },
                        child: Text('Logout'),
                      ),
                    ],
                  );
                },
              );
            },
            icon: Icon(Icons.logout),
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 0.5,
        toolbarHeight: 80,
        titleSpacing: 20,
        title: user != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Morning,',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  Text(
                    user.name,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : null,
      ),
      body: BlocBuilder<CourseBloc, CourseState>(
        builder: (context, state) {
          List<Course> courses = [];
          if (state is CourseInitial) {
            return Center(
              child: Text(
                'No course added yet!\nTap + icon to add a new course',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }
          if (state is CourseStarted) {
            courses.clear();
          }
          if (state is CourseFailure) {
            courses = state.courses;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
            });
          }
          if (state is CourseLoading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is CourseSuccess) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (state.courses.length > courses.length) {
                setState(() {
                  courses = state.courses;
                });
              }
            });
            courses = state.courses;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20.0,
                  horizontal: 20,
                ),
                child: RichText(
                  text: TextSpan(
                    text: 'My Courses ',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: '${courses.length}',
                        style: TextStyle(
                          color: Colors.black54,
                          fontFeatures: [FontFeature.superscripts()],
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final randomColor = color[Random().nextInt(color.length)];
                    final Course course = courses[index];

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: InkWell(
                        onLongPress: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              content: Text(
                                'Deleting the ${course.name} will delete all the ${course.totalModule} modules and thier Timelines',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    final Course temp = course;
                                    courses.remove(temp);
                                    context.read<CourseBloc>().add(
                                      CourseDeleteRequested(course: temp),
                                    );
                                    context.read<ModuleBloc>().add(
                                      ModuleDeletebyCourseIDRequest(
                                        courseID: temp.id,
                                      ),
                                    );
                                    context.read<TopicBloc>().add(
                                      TopicDeletebyCourseIDRequested(
                                        courseID: temp.id,
                                      ),
                                    );
                                    Navigator.pop(context);
                                  },
                                  child: Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          debugPrint('Course ID :${course.id}');

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ModuleScreen(
                                course: course,
                                color: randomColor,
                              ),
                            ),
                          ).then((_) {
                            // Trigger rebuild — use setState if StatefulWidget
                            setState(() {});
                          });
                        },

                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: randomColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      course.name,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.book_outlined,
                                          size: 18,
                                          color: Colors.black54,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Modules: ${course.totalModule}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: Colors.black54,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            isScrollControlled: true,
            builder: (context) {
              return Padding(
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
                      'Add New Course',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),
                    CustomTextfield(
                      text: 'Course Name',
                      controller: nameController,
                    ),
                    SizedBox(height: 12),
                    CustomTextfield(
                      text: 'Course Description',
                      controller: disController,
                    ),
                    SizedBox(height: 20),
                    CustomTextbutton(
                      onPressedFunction: () {
                        context.read<CourseBloc>().add(
                          CourseAddRequested(
                            uid: user!.uid,
                            name: nameController.text.trim(),
                            description: disController.text.trim(),
                          ),
                        );
                        Navigator.pop(context); // close bottom sheet
                      },
                      text: 'Add',
                      color: Colors.black,
                      textColor: Colors.white,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
