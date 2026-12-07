import 'package:flutter/material.dart';

/// Sunday batch-cook plan (02 D, US-39). Route /food/batch.
class BatchCookScreen extends StatelessWidget {
  const BatchCookScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Batch cook')));
}
