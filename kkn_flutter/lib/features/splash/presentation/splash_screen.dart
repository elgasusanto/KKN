import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';

/// Splash screen: logo Itenas Resik tampil sebentar, lalu masuk ke aplikasi.
/// Ketuk layar untuk melewati.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _logoAsset = 'assets/images/logo_main.png';
  static const _displayDuration = Duration(milliseconds: 2500);

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    final curved = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _fade = curved;
    _scale = Tween<double>(begin: 0.92, end: 1.0).animate(curved);
    _timer = Timer(_displayDuration, _goNext);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage(_logoAsset), context);
  }

  void _goNext() {
    if (!mounted) return;
    context.go(R.organik);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goNext,
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Semantics(
                label: 'Logo Itenas Resik',
                child: Image.asset(
                  _logoAsset,
                  width: 260,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.eco, size: 96),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
