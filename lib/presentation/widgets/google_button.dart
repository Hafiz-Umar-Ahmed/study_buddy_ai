import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.onPressedFunction});
  final VoidCallback onPressedFunction;
  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onPressedFunction,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            height: 24, // 🔧 Adjust size as needed
            width: 24,
            'assets/images/googleLogo.png',
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text('Continue with Google'),
          ),
        ],
      ),
    );
  }
}
