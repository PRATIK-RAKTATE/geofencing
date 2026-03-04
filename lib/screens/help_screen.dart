import 'package:flutter/material.dart';
import '../utils/constants.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help / About')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('GeoRemind', style: AppTextStyles.h2),
            SizedBox(height: AppSpacing.sm),
            Text('Version 1.0.0'),
            SizedBox(height: AppSpacing.lg),
            Text('This is a placeholder help/about page.'),
          ],
        ),
      ),
    );
  }
}


