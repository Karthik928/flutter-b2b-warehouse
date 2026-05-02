import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFE9F43).withValues(alpha: 0.1),
              const Color(0xFFFE9F43).withValues(alpha: 0.05),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        // ✅ Use Stack here
        child: Stack(
          children: [
            // MAIN CONTENT (centered)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/b2b.png',
                    width: 180,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                  const SizedBox(height: 40),
                  // const CircularProgressIndicator(
                  //   color: Color(0xFFFE9F43),
                  //   strokeWidth: 3,
                  // ),
                ],
              ),
            ),

            // ✅ YOUR IMAGE (bottom-right)
            Positioned(
              bottom: 25,
              right: 25,
              child: Image.asset(
                'assets/richmindx.png',
                width: 100,
                height: 100,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
