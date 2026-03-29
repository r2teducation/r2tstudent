import 'package:flutter/material.dart';

class DevInProgressWidget extends StatelessWidget {
  const DevInProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        '🚧 Development In Progress',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Colors.black54,
        ),
      ),
    );
  }
}