import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double height;
  const AppLogo({super.key, this.height = 30});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/vormteka_horizontal.png',
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Text(
          'Вормтека',
          style: TextStyle(
            fontSize: height * 0.7,
            fontWeight: FontWeight.bold,
            color: Colors.green.shade800,
          ),
        );
      },
    );
  }
}