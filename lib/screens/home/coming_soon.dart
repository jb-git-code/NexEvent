import 'package:flutter/material.dart';

class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Creative Corner'), centerTitle: true),
      body: Center(child: Text('Coming Soon')),
    );
  }
}
