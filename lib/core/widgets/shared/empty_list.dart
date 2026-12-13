import 'package:flutter/material.dart';

class EmptyList extends StatelessWidget {
  final String message;

  const EmptyList({
    super.key,
    this.message = 'Oops! Nada por aqui...',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Text(
        message,
        style: Theme.of(context).textTheme.headlineSmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}
