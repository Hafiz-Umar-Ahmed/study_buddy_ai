import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_buddy_ai/bloc/auth_bloc/auth_bloc.dart';
import 'package:study_buddy_ai/presentation/screens/home.dart';
import 'package:study_buddy_ai/presentation/screens/signup.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textbutton.dart';
import 'package:study_buddy_ai/presentation/widgets/custom_textfield.dart';
import 'package:study_buddy_ai/presentation/widgets/google_button.dart';

class Login extends StatelessWidget {
  const Login({super.key});
  static final routeName = '/login';

  @override
  Widget build(BuildContext context) {
    TextEditingController emailController = TextEditingController();
    TextEditingController passwordController = TextEditingController();
    bool isShown = true;
    return Scaffold(
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthSuccess) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (BuildContext context) => Home()),
                (Route<dynamic> route) => false,
              );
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
            crossAxisAlignment: CrossAxisAlignment.center,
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
                text: 'Email',
                controller: emailController,
                iconData: Icons.email,
                inputType: TextInputType.emailAddress,
              ),
              CustomTextfield(
                text: 'Password',
                controller: passwordController,
                iconData: Icons.password,
              ),
              CustomTextbutton(
                onPressedFunction: () {
                  isShown = false;
                  context.read<AuthBloc>().add(
                    AuthSignInRequested(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim(),
                    ),
                  );
                },
                text: 'Confirm',
                textColor: Colors.white,
                color: Colors.black,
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
                  Navigator.pushNamed(context, Signup.routeName);
                },
                child: RichText(
                  text: TextSpan(
                    text: "Doesn't have account? ",
                    style: TextStyle(color: Colors.black),
                    children: <TextSpan>[
                      TextSpan(
                        text: 'Sign-Up',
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
