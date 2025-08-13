import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/auth_bloc/auth_bloc.dart';
import 'package:study_buddy_ai/presentation/screens/active_task_screen.dart';
import 'package:study_buddy_ai/presentation/screens/course_screen.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _page = 0;
  onPageChange(int page) {
    setState(() {
      _page = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userUID = context.select<AuthBloc, String>((bloc) {
      final state = bloc.state;
      return (state is AuthSuccess) ? state.user!.uid : '';
    });

    List<Widget> pages = [const CourseScreen(), ActiveTaskScreen(uid: userUID)];
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.black,
        backgroundColor: Colors.white,
        unselectedItemColor: Colors.grey,
        unselectedFontSize: 12,
        currentIndex: _page,
        onTap: onPageChange,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            label: 'Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pending_actions_rounded),
            label: 'Active Tasks',
          ),
        ],
      ),
      body: pages[_page],
    );
  }
}
