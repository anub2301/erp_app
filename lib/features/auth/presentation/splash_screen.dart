import "package:flutter/material.dart";

/// Placeholder screen — Phase 5 skeleton.
/// Replace with real UI in this modules dedicated build phase.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Splash")),
      body: const Center(child: Text("Splash — coming soon")),
    );
  }
}
