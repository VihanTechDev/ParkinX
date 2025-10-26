import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/graph_screen.dart';

void main() {
  runApp(const ParkinXApp());
}

class ParkinXApp extends StatelessWidget {
  const ParkinXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ParkinX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      //home: const HomeScreen(),
      home: const GraphScreen(),

    );
  }
}
