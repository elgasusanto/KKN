import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../core/router/routes.dart';

/// Intro: motion logo Itenas Resik (tanpa suara), lalu masuk ke aplikasi.
/// Ada tombol "Lewati". Kalau video gagal dimuat, tampil logo statis.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _videoAsset = 'assets/video/intro_logo.mp4';
  static const _logoAsset = 'assets/images/logo_main.png';
  static const _fallbackDuration = Duration(milliseconds: 2500);
  // Pengaman: apa pun yang terjadi, jangan tertahan di intro.
  static const _maxDuration = Duration(seconds: 12);

  VideoPlayerController? _video;
  late final AnimationController _fadeController;
  late final Animation<double> _fade;
  Timer? _fallbackTimer;
  Timer? _safetyTimer;
  bool _videoReady = false;
  bool _useFallback = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _safetyTimer = Timer(_maxDuration, _goNext);
    _initVideo();
  }

  Future<void> _initVideo() async {
    final controller = VideoPlayerController.asset(_videoAsset);
    _video = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      await controller.setVolume(0);
      controller.addListener(_onVideoTick);
      await controller.play();
      if (!mounted) return;
      setState(() => _videoReady = true);
    } catch (_) {
      _showFallback();
    }
  }

  void _onVideoTick() {
    final value = _video?.value;
    if (value == null) return;
    if (value.hasError) {
      _showFallback();
    } else if (value.isCompleted) {
      _goNext();
    }
  }

  void _showFallback() {
    if (!mounted || _useFallback || _navigated) return;
    setState(() => _useFallback = true);
    _fadeController.forward();
    _fallbackTimer = Timer(_fallbackDuration, _goNext);
  }

  void _goNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    context.go(R.organik);
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _safetyTimer?.cancel();
    _video?.removeListener(_onVideoTick);
    _video?.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Widget _buildContent(BuildContext context) {
    if (_useFallback) {
      return FadeTransition(
        opacity: _fade,
        child: Semantics(
          label: 'Logo Itenas Resik',
          child: Image.asset(
            _logoAsset,
            width: 260,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.eco, size: 96),
          ),
        ),
      );
    }
    final video = _video;
    if (_videoReady && video != null) {
      // Video landscape (16:9) di layar portrait: dibesarkan sedikit agar
      // logo tidak terlalu kecil. Latar video putih, sama dengan layar ini.
      final isPortrait =
          MediaQuery.orientationOf(context) == Orientation.portrait;
      return Transform.scale(
        scale: isPortrait ? 1.4 : 1.0,
        child: AspectRatio(
          aspectRatio: video.value.aspectRatio,
          child: VideoPlayer(video),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Center(child: _buildContent(context)),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: TextButton(
                  onPressed: _goNext,
                  child: const Text('Lewati'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
