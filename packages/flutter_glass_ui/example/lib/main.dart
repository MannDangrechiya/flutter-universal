// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_glass_ui/flutter_glass_ui.dart';

void main() => runApp(const GlassExampleApp());

class GlassExampleApp extends StatelessWidget {
  const GlassExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StatusBadge(label: 'Active', color: Colors.green),
                const SizedBox(height: 16),
                PressableScale(
                  child: GlassButton(
                    label: 'Continue',
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
