import 'package:flutter/material.dart';

import 'home_page.dart';

void main() {
  runApp(const LuminousHomepage());
}

class LuminousHomepage extends StatelessWidget {
  const LuminousHomepage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luminous Homepage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF02539A),
          brightness: Brightness.light,
        ),
        fontFamily: 'MiSansVF',
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
