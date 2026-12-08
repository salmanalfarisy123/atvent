import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/event_data.dart';

class EventPosterImage extends StatelessWidget {
  final EventData event;
  final BoxFit fit;

  const EventPosterImage({
    super.key,
    required this.event,
    this.fit = BoxFit.cover,
  });

  Widget _fallbackGradient() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: event.colors,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: -18,
            child: Icon(
              event.icon,
              size: 120,
              color: goldColor.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (event.posterBytes != null && event.posterBytes!.isNotEmpty) {
      return Image.memory(
        event.posterBytes!,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallbackGradient(),
      );
    }

    final src = event.imageUrl.trim();
    if (src.isEmpty) {
      return _fallbackGradient();
    }

    if (src.startsWith('http://') || src.startsWith('https://')) {
      return Image.network(
        src,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallbackGradient(),
      );
    }

    return Image.asset(
      src,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallbackGradient(),
    );
  }
}
