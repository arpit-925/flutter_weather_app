import 'package:flutter/material.dart';
import 'package:weather_app/ui/homePage.dart';
// 👆 adjust path if your HomePage is in a different folder

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),

      /// 🚀 HOME SCREEN
      home: const HomePage(),
    );
  }
}
