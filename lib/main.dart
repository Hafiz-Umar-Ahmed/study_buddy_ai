import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/auth_bloc/auth_bloc.dart';
import 'package:study_buddy_ai/bloc/blocObserve.dart';
import 'package:study_buddy_ai/bloc/course_bloc/course_bloc.dart';
import 'package:study_buddy_ai/bloc/module_bloc/module_bloc.dart';
import 'package:study_buddy_ai/bloc/topic_bloc/topic_bloc.dart';
import 'package:study_buddy_ai/data/data_provider/auth_methods.dart';
import 'package:study_buddy_ai/data/data_provider/course_methods.dart';
import 'package:study_buddy_ai/data/data_provider/module_methdos.dart';
import 'package:study_buddy_ai/data/data_provider/topic_methods.dart';
import 'package:study_buddy_ai/data/repository/auth_repository.dart';
import 'package:study_buddy_ai/data/repository/course_repository.dart';
import 'package:study_buddy_ai/data/repository/module_repository.dart';
import 'package:study_buddy_ai/data/repository/topic_repository.dart';
import 'package:study_buddy_ai/presentation/screens/auth_wrapper.dart';
import 'package:study_buddy_ai/presentation/screens/course_screen.dart';
import 'package:study_buddy_ai/presentation/screens/login.dart';
import 'package:study_buddy_ai/presentation/screens/signup.dart';
import 'package:study_buddy_ai/utils/flutter_local_notification_class.dart';
import 'package:timezone/data/latest.dart' as tz;
// ignore: depend_on_referenced_packages
import 'package:firebase_core/firebase_core.dart';

class NavigationService {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  Bloc.observer = Blocobserve();
  tz.initializeTimeZones(); // Required
  FlutterLocalNotificationClass notificationClass =
      FlutterLocalNotificationClass();
  notificationClass.initNotifications();
  await FlutterLocalNotificationClass.requestPermission();
  runApp(MyApp(notificationClass: notificationClass));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.notificationClass});
  final FlutterLocalNotificationClass notificationClass;
  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => TopicRepository(TopicMethods())),
        RepositoryProvider<ModuleRepository>(
          create: (_) => ModuleRepository(ModuleMethdos()),
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepository(AuthMethods()),
        ),
        RepositoryProvider<CourseRepository>(
          create: (_) => CourseRepository(CourseMethods()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<TopicBloc>(
            create: (context) =>
                TopicBloc(notificationClass, context.read<TopicRepository>()),
          ),
          BlocProvider<ModuleBloc>(
            create: (context) => ModuleBloc(context.read<ModuleRepository>()),
          ),
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(context.read<AuthRepository>())..add(AuthStarted()),
          ),
          BlocProvider<CourseBloc>(
            create: (context) => CourseBloc(context.read<CourseRepository>()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: NavigationService.navigatorKey,
          title: 'Study Buddy',
          theme: ThemeData(
            primaryColor: Colors.black,
            fontFamily: 'Inter',
            textTheme: const TextTheme(
              bodyLarge: TextStyle(color: Colors.black),
              bodyMedium: TextStyle(color: Colors.black),
              bodySmall: TextStyle(color: Colors.black),
            ),
          ),
          home: AuthWrapper(),
          routes: {
            Signup.routeName: (_) => const Signup(),
            CourseScreen.routeName: (_) => const CourseScreen(),
            Login.routeName: (_) => const Login(),
          },
        ),
      ),
    );
  }
}
