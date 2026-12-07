import 'package:flutter/material.dart';

/// Food → Shopping (03 A, US-41). Route /food/shopping.
class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Shopping')));
}
