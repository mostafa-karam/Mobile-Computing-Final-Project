import 'package:flutter/material.dart';

/// Displays a circular profile photo from [photoUrl], automatically falling
/// back to user [initials] if the URL is empty or fails to load.
class CampusAvatar extends StatelessWidget {
  const CampusAvatar({
    super.key,
    required this.photoUrl,
    required this.initials,
    this.radius = 24,
  });

  final String photoUrl;
  final String initials;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final cleanUrl = photoUrl.trim();
    final theme = Theme.of(context);

    Widget buildFallback() {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.tertiary,
            ],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: TextStyle(
            color: theme.colorScheme.onPrimary,
            fontSize: radius * 0.72,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      );
    }

    if (cleanUrl.isEmpty) {
      return Semantics(
        label: 'User initials avatar $initials',
        child: buildFallback(),
      );
    }

    return Semantics(
      label: 'User profile photo',
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: Image.network(
            cleanUrl,
            width: size,
            height: size,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Stack(
                alignment: Alignment.center,
                children: [
                  buildFallback(),
                  SizedBox(
                    width: radius * 0.9,
                    height: radius * 0.9,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ],
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return buildFallback();
            },
          ),
        ),
      ),
    );
  }
}
