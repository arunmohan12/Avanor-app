import 'package:flutter/material.dart';

void main() {
  runApp(const AvanorApp());
}

class AvanorApp extends StatelessWidget {
  const AvanorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Avanor',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Avanor'),
        ),
        body: const Center(
          child: Text(
            'Welcome to Avanor',
          ),
        ),
      ),
    );
  }
}