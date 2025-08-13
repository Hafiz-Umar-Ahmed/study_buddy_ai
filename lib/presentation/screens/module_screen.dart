import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/course_bloc/course_bloc.dart';
import 'package:study_buddy_ai/bloc/module_bloc/module_bloc.dart';
import 'package:study_buddy_ai/bloc/topic_bloc/topic_bloc.dart';
import 'package:study_buddy_ai/models/course.dart';
import 'package:study_buddy_ai/models/module.dart';
import 'package:study_buddy_ai/presentation/screens/home.dart';
import 'package:study_buddy_ai/presentation/screens/topic_screen.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textbutton.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textfield.dart';
import 'package:study_buddy_ai/presentation/widgets/module_card.dart';
import 'package:study_buddy_ai/presentation/widgets/moduletype.dart';
import 'package:study_buddy_ai/utils/colors.dart';

class ModuleScreen extends StatefulWidget {
  const ModuleScreen({super.key, required this.course, required this.color});
  final Course course;
  final Color color;
  static final String routeName = '/moduleScreen';

  @override
  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ModuleBloc>().add(
      ModulesRequested(courseID: widget.course.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Module> modules = [];
    bool isbuilt = true;
    TextEditingController nameController = TextEditingController();
    TextEditingController durationController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    DateTime currentDate = DateTime.now();
    ModuleType selectedModuleType = ModuleType.assignments;

    selectDate() async {
      DateTime? pickedDate = await showDatePicker(
        context: context,
        firstDate: DateTime.now(),
        lastDate: DateTime(2027),
      );
      if (pickedDate != null) {
        currentDate = pickedDate;
        setState(() {
          dateController.text = currentDate.toString().split(' ')[0];
        });
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => Home()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        body: BlocBuilder<ModuleBloc, ModuleState>(
          builder: (context, state) {
            if (state is ModuleInitial) {
              return Center(
                child: Text(
                  'No Module added yet!\nTap + icon to add new module',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              );
            }
            if (state is ModuleFailure) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
              });
            }
            if (state is ModuleSuccess) {
              if (modules.length != state.modules.length && !(isbuilt)) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Module Added Successfully')),
                  );
                });
              }
              modules = state.modules;
              isbuilt = true;
              if (modules.length != widget.course.totalModule) {
                debugPrint('course id from update request ${widget.course.id}');
                widget.course.totalModule = modules.length;

                context.read<CourseBloc>().add(
                  CourseUpdate(updatedCourse: widget.course),
                );
              }
            }
            if (state is ModuleLoading) {
              return Center(child: CircularProgressIndicator());
            }

            return CustomScrollView(
              slivers: [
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
                    centerTitle: true,
                    titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                    title: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        widget.course.name,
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
                          child: Text('Total Modules: ${modules.length}'),
                        ),
                        Positioned(
                          top: 63,
                          right: 20,
                          child: Icon(
                            Icons.bookmark_border,
                            color: Colors.black.withOpacity(0.8),
                            size: 36,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final module = modules[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 10,
                      ),
                      child: GestureDetector(
                        onLongPress: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              content: Text(
                                ((module.totalTasks) == (module.completedTasks))
                                    ? 'Deleting the Module will delete all the completed tasks'
                                    : 'There is still ${(module.totalTasks) - (module.completedTasks)} Tasks remaining, do you want to delete it?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    final Module temp = module;
                                    modules.remove(temp);

                                    context.read<ModuleBloc>().add(
                                      ModuleDeleteRequest(module: temp),
                                    );
                                    context.read<TopicBloc>().add(
                                      TopicDeletebyModuleRequest(
                                        moduleID: temp.moduleID,
                                      ),
                                    );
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
                        onTap: () async {
                          final Module returnedModule = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TopicScreen(
                                color: widget.color,
                                module: module,
                              ),
                            ),
                          );
                          context.read<ModuleBloc>().add(
                            ModuleUpdateRequest(updatedModule: returnedModule),
                          );
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (modules.isNotEmpty) {
                              setState(() {
                                modules[index] = returnedModule;
                              });
                            }
                          });
                        },
                        child: moduleCard(module),
                      ),
                    );
                  }, childCount: modules.length),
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
              backgroundColor: widget.color,
              isScrollControlled: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              context: context,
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
                        'Add New Module',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 20),
                      CustomTextfield(
                        text: 'Module Name',
                        controller: nameController,
                      ),
                      CustomTextfield(
                        text: 'Total Days for this module',
                        inputType: TextInputType.numberWithOptions(),
                        controller: durationController,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10.0,
                          horizontal: 16,
                        ),
                        child: TextField(
                          onTap: selectDate,
                          style: const TextStyle(color: Colors.black),
                          controller: dateController,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: 'Start Date',
                            labelStyle: TextStyle(color: Colors.black87),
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
                            suffixIcon: Icon(
                              Icons.calendar_today_outlined,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),
                      ModuleTypeDropdown(
                        initialValue: ModuleType.assignments,
                        onChanged: (value) {
                          selectedModuleType = value;
                        },
                      ),
                      SizedBox(height: 10),
                      CustomTextbutton(
                        onPressedFunction: () {
                          Navigator.of(context).pop();
                          context.read<ModuleBloc>().add(
                            ModuleAddRequest(
                              courseID: widget.course.id,
                              name: nameController.text.trim(),
                              durationInDays: durationController.text.trim(),
                              type: selectedModuleType,
                              startDate: currentDate,
                            ),
                          );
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
      ),
    );
  }
}
