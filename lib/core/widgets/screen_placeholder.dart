import 'package:flutter/material.dart';

/// Temporary screen used until the real feature screen is built.
class ScreenPlaceholder extends StatelessWidget {
  const ScreenPlaceholder({super.key, required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: Center(
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
    );
  }
}