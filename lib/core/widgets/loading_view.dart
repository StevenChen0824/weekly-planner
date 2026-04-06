import 'package:flutter/material.dart';

/// Full-screen loading indicator. Used by Auth Gate and async page guards.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
