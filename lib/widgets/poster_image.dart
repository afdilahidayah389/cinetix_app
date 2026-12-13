import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class PosterImage extends StatelessWidget {
  final String? posterPath;
  final BoxFit fit;
  final double iconSize;

  const PosterImage({
    super.key,
    required this.posterPath,
    this.fit = BoxFit.cover,
    this.iconSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    if (posterPath != null && posterPath!.isNotEmpty) {
      if (kIsWeb ||
          posterPath!.startsWith('http://') ||
          posterPath!.startsWith('https://') ||
          posterPath!.startsWith('blob:') ||
          posterPath!.startsWith('data:image')) {
        return Image.network(
          posterPath!,
          fit: fit,
          errorBuilder: (_, __, ___) => _buildFallback(),
        );
      } else if (File(posterPath!).existsSync()) {
        return Image.file(File(posterPath!), fit: fit);
      }
    }

    return _buildFallback();
  }

  Widget _buildFallback() {
    return Container(
      color: const Color(0xFF334155),
      child: Center(
        child: Icon(
          Icons.local_movies_rounded,
          color: Colors.amber,
          size: iconSize,
        ),
      ),
    );
  }
}
