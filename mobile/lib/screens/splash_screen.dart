import 'package:flutter/material.dart';

import '../core/brand.dart';
import '../core/theme.dart';

/// The first frame of the app while the saved session is restored.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.message = 'Preparing your workspace…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.pink100,
              AppColors.background,
              AppColors.pink100,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Asquare CampusMark(size: 120),
              const SizedBox(height: 32),
              SizedBox(
                width: 150,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: const LinearProgressIndicator(minHeight: 4),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: AppTextStyles.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
