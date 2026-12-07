import 'package:flutter/material.dart';

/// Full-screen 4-minute craving timer (07 Smoking, US-46). Route: /more/smoking/craving.
class CravingScreen extends StatelessWidget {
  const CravingScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Craving')));
}
