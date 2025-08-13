import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/auth_bloc/auth_bloc.dart';
import 'package:study_buddy_ai/presentation/screens/course_screen.dart';
import 'package:study_buddy_ai/presentation/screens/login.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textbutton.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textfield.dart';
import 'package:study_buddy_ai/presentation/widgets/google_button.dart';

class Signup extends StatefulWidget {
  static final String routeName = '/Signup';
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  TextEditingController emailController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isShown = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthSuccess) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushNamed(context, CourseScreen.routeName);
            });
            return const SizedBox.shrink(); // Important!
          }
          if (state is AuthFailure) {
            if (!isShown) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
              });
              isShown = true;
            }
          }
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  'Study Buddy AI',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 35,
                    color: Colors.black,
                  ),
                ),
              ),
              CustomTextfield(
                controller: emailController,
                text: 'Email',
                inputType: TextInputType.emailAddress,
                iconData: Icons.email,
              ),
              CustomTextfield(
                text: 'Name',
                iconData: Icons.person,
                controller: nameController,
              ),
              CustomTextfield(
                controller: passwordController,
                text: 'Password',
                iconData: Icons.password,
                inputType: TextInputType.visiblePassword,
              ),
              Padding(
                padding: EdgeInsetsGeometry.all(8),
                child: CustomTextbutton(
                  onPressedFunction: () {
                    isShown = false;
                    context.read<AuthBloc>().add(
                      AuthEmailSignUpRequested(
                        name: nameController.text.trim(),
                        email: emailController.text.trim(),
                        password: passwordController.text.trim(),
                      ),
                    );
                  },
                  text: 'Confirm',
                  textColor: Colors.white,
                  color: Colors.black,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 16,
                ),
                child: Text('-----or-----'),
              ),
              GoogleButton(
                onPressedFunction: () {
                  isShown = false;
                  context.read<AuthBloc>().add(AuthGoogleSignUpRequested());
                },
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, Login.routeName);
                },
                child: RichText(
                  text: TextSpan(
                    text: "Already have a account? ",
                    style: TextStyle(color: Colors.black),
                    children: <TextSpan>[
                      TextSpan(
                        text: 'Login',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
