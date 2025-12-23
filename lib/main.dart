import 'package:flutter/material.dart';
import 'screens/shopping_list_screen.dart';

void main() {
  runApp(const ShoppingApp());
}

class ShoppingApp extends StatelessWidget {
  const ShoppingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping List App',
      home: ShoppingListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
