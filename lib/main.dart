import 'package:flutter/material.dart';
import 'package:gestion_notes_app/views/auth/login.interface.dart';

void main() {
  runApp(const MonAppli());
}

class MonAppli extends StatelessWidget {
  const MonAppli({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion des notes',
      theme: ThemeData(
        colorScheme: ColorScheme.light(primary: Colors.grey.shade100),
      ),
      home: LoginInterface(),
      debugShowCheckedModeBanner: false,
    );
  }
}