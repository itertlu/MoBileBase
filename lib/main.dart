import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // TODO: Replace with actual student data if needed
  static const studentName = 'Trương Đắc Đại';
  static const studentId = '2351060422';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Note',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeEntry(),
    );
  }
}

class HomeEntry extends StatelessWidget {
  const HomeEntry({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const HomeScreen(
      studentName: MyApp.studentName,
      studentId: MyApp.studentId,
    );
  }
}
