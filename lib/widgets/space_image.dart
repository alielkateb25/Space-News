import 'package:flutter/material.dart';

import '../theme/space_theme.dart';

/// A network image with loading and error states, styled for the space theme.
class SpaceImage extends StatelessWidget {
  final String? url;
  final double height;
  final double width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const SpaceImage({
    super.key,
    this.url,
    this.height = 200,
    this.width = double.infinity,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(16);

    if (url == null || url!.isEmpty) {
      return _buildPlaceholder(radius);
    }

    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        url!,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildLoading(radius, loadingProgress);
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder(radius);
        },
      ),
    );
  }

  Widget _buildLoading(BorderRadius radius, ImageChunkEvent progress) {
    final total = progress.expectedTotalBytes ?? 1;
    final progressVal =
        (progress.cumulativeBytesLoaded / total).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        color: SpaceTheme.spaceElevated,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: SpaceTheme.neonBlue,
              strokeWidth: 2,
            ),
            const SizedBox(height: 12),
            Text(
              '${(progressVal * 100).toInt()}%',
              style: const TextStyle(
                color: SpaceTheme.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BorderRadius radius) {
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        color: SpaceTheme.spaceElevated,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported,
              color: SpaceTheme.textMuted,
              size: 48,
            ),
            SizedBox(height: 8),
            Text(
              'Image unavailable',
              style: TextStyle(
                color: SpaceTheme.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
