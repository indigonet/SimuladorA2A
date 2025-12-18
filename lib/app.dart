import 'package:flutter/material.dart';
import 'package:simulador_app2app/features/simulator/menu/main_menu_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Getnet Simulator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MainMenuPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}