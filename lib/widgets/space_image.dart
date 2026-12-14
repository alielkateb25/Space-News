import 'package:flutter/material.dart';

import '../theme/space_theme.dart';

/// A network image with loading and error states, styled for the space theme.
class SpaceImage extends StatefulWidget {
  final String? url;
  final double height;
  final double width;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final bool showPlaceholder;

  const SpaceImage({
    super.key,
    this.url,
    this.height = 200,
    this.width = double.infinity,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.showPlaceholder = true,
  });

  @override
  State<SpaceImage> createState() => _SpaceImageState();
}

class _SpaceImageState extends State<SpaceImage> {
  bool _hasError = false;
  bool _isLoading = true;

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(16);

    if (_hasError || (widget.url == null || widget.url!.isEmpty)) {
      return _buildPlaceholder(radius);
    }

    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        children: [
          Image.network(
            widget.url!,
            height: widget.height,
            width: widget.width,
            fit: widget.fit,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) {
                setState(() => _isLoading = false);
                return child;
              }
              return _buildLoading(radius, loadingProgress);
            },
            errorBuilder: (context, error, stackTrace) {
              setState(() {
                _hasError = true;
                _isLoading = false;
              });
              return _buildPlaceholder(radius);
            },
          ),
          if (_isLoading && widget.showPlaceholder)
            Container(
              color: SpaceTheme.spaceElevated,
              child: const Center(
                child: CircularProgressIndicator(
                  color: SpaceTheme.neonBlue,
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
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
