import 'dart:math' as math;
import 'package:flutter/material.dart';

class KyyTransitionOption {
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;

  const KyyTransitionOption({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
  });
}

const List<KyyTransitionOption> kKyyTransitions = [
  KyyTransitionOption(
    id: 'liquid_glass',
    name: 'Kaca Cair',
    subtitle: 'Skala lembut + mengambang halus',
    icon: Icons.water_drop_rounded,
  ),
  KyyTransitionOption(
    id: 'cyber_glitch',
    name: 'Cyber Glitch',
    subtitle: 'Geser cepat + getar digital',
    icon: Icons.bolt_rounded,
  ),
  KyyTransitionOption(
    id: 'anime_slash',
    name: 'Anime Slash',
    subtitle: 'Tebasan diagonal cepat',
    icon: Icons.flash_on_rounded,
  ),
  KyyTransitionOption(
    id: 'fade_smooth',
    name: 'Fade Halus',
    subtitle: 'Transisi pudar elegan',
    icon: Icons.gradient_rounded,
  ),
  KyyTransitionOption(
    id: 'zoom_pulse',
    name: 'Zoom Pulse',
    subtitle: 'Efek pop kenyal modern',
    icon: Icons.zoom_in_rounded,
  ),
  KyyTransitionOption(
    id: 'slide_right',
    name: 'Geser Samping',
    subtitle: 'Slide horizontal mulus',
    icon: Icons.swipe_rounded,
  ),
  KyyTransitionOption(
    id: 'slide_up',
    name: 'Naik Halus',
    subtitle: 'Muncul dari bawah ke atas',
    icon: Icons.arrow_upward_rounded,
  ),
  KyyTransitionOption(
    id: 'flip_3d',
    name: 'Flip 3D',
    subtitle: 'Putar perspektif kartu',
    icon: Icons.flip_camera_android_rounded,
  ),
];

KyyTransitionOption getTransitionById(String id) {
  return kKyyTransitions.firstWhere((e) => e.id == id, orElse: () => kKyyTransitions.first);
}

Widget buildKyyTransition({
  required String transitionId,
  required bool enabled,
  required Animation<double> animation,
  required Widget child,
}) {
  if (!enabled) return child;
  final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);

  switch (transitionId) {
    case 'liquid_glass':
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(curved),
            child: child,
          ),
        ),
      );
    case 'cyber_glitch':
      return AnimatedBuilder(
        animation: animation,
        builder: (_, __) {
          final v = animation.value;
          final jitter = v < 0.85 ? math.sin(v * 40) * (1 - v) * 14 : 0.0;
          return Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(jitter, 0),
              child: Transform.scale(scale: 0.96 + 0.04 * v, child: child),
            ),
          );
        },
      );
    case 'anime_slash':
      return AnimatedBuilder(
        animation: curved,
        builder: (_, __) {
          final v = curved.value;
          return Opacity(
            opacity: v,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..translate((1 - v) * 32, (1 - v) * -18)
                ..setEntry(0, 1, (1 - v) * 0.14),
              child: child,
            ),
          );
        },
      );
    case 'fade_smooth':
      return FadeTransition(opacity: curved, child: child);
    case 'zoom_pulse':
      return ScaleTransition(
        scale: Tween<double>(begin: 0.88, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        ),
        child: FadeTransition(opacity: curved, child: child),
      );
    case 'slide_right':
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.12, 0), end: Offset.zero).animate(curved),
        child: FadeTransition(opacity: curved, child: child),
      );
    case 'slide_up':
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero).animate(curved),
        child: FadeTransition(opacity: curved, child: child),
      );
    case 'flip_3d':
      return AnimatedBuilder(
        animation: curved,
        builder: (_, __) {
          final v = curved.value;
          return Opacity(
            opacity: v,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY((1 - v) * 0.45),
              child: child,
            ),
          );
        },
      );
    default:
      return FadeTransition(opacity: curved, child: child);
  }
}
