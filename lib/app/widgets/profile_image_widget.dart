import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/constant/api_constant.dart';

class ProfileImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final Color? backgroundColor;
  final IconData defaultIcon;
  final double iconSize;
  final Color? iconColor;

  const ProfileImageWidget({
    super.key,
    this.imageUrl,
    this.radius = 24.0,
    this.backgroundColor,
    this.defaultIcon = Icons.person,
    this.iconSize = 28.0,
    this.iconColor,
  });

  static String? normalizeUrl(String? rawUrl) {
    if (rawUrl == null) return null;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;

    final parsed = Uri.tryParse(trimmed);
    if (parsed == null) return null;

    if (parsed.hasScheme && (parsed.scheme == 'http' || parsed.scheme == 'https')) {
      return trimmed;
    }

    if (trimmed.startsWith('data:') || trimmed.startsWith('blob:')) {
      return trimmed;
    }

    // Handle relative paths
    final baseUri = Uri.parse(ApiConstant.baseUrl);
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '${baseUri.scheme}://${baseUri.host}$normalizedPath';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedUrl = normalizeUrl(imageUrl);
    final bgColor = backgroundColor ?? theme.cardColor;
    final fgColor = iconColor ?? theme.primaryColor;

    if (resolvedUrl == null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bgColor,
        child: Icon(
          defaultIcon,
          size: iconSize,
          color: fgColor,
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      child: ClipOval(
        child: Image.network(
          resolvedUrl,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: SizedBox(
                width: radius,
                height: radius,
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return CircleAvatar(
              radius: radius,
              backgroundColor: bgColor,
              child: Icon(
                defaultIcon,
                size: iconSize,
                color: fgColor,
              ),
            );
          },
        ),
      ),
    );
  }
}
