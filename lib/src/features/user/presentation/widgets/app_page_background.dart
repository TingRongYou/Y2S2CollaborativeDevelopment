import 'package:flutter/material.dart';

/// ----------------------------------------------------------------------
/// AppPageBackground
/// ----------------------------------------------------------------------
/// A reusable layout wrapper that gives every screen:
/// - A clean white content area
/// - Optional padding
/// - Optional scrolling
/// - Auto soft keyboard handling
///
/// Use this wrapper on sign-in, sign-up, profile, settings, etc.
/// ----------------------------------------------------------------------
class AppPageBackground extends StatelessWidget {
  final String? title;
  final Widget child;
  final bool scrollable;

  const AppPageBackground({
    super.key,
    required this.child,
    this.title,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: child,
    );

    return Scaffold(
      appBar: title != null
          ? AppBar(
              title: Text(
                title!,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              centerTitle: true,
              surfaceTintColor: Colors.transparent,
            )
          : null,

      body: SafeArea(
        child: scrollable
            ? SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: content,
              )
            : content,
      ),
      backgroundColor: Colors.grey.shade100,
    );
  }
}
