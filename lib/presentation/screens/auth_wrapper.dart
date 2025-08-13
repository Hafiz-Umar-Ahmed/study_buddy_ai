import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/auth_bloc/auth_bloc.dart';
import 'package:study_buddy_ai/bloc/topic_bloc/topic_bloc.dart';
import 'package:study_buddy_ai/models/user.dart' as model;
import 'package:study_buddy_ai/presentation/screens/home.dart';
import 'package:study_buddy_ai/presentation/screens/signup.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (state is AuthSuccess) {
          final user = context.select<AuthBloc, model.User?>((bloc) {
            final state = bloc.state;
            return (state is AuthSuccess) ? state.user : null;
          });
          if (user != null) {
            context.read<TopicBloc>().add(
              TopicsByUidRequested(uid: user.uid),
            ); //it will just scheduled the notifications
          }
          return const Home();
        } else {
          return const Signup();
        }
      },
    );
  }
}
