import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Componente resiliente para capas de álbum, playlists e avatares de artistas.
/// Exibe um gradiente elegante com ícone caso a imagem esteja carregando ou indisponível.
class ArtworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final Color accentColor;
  final IconData fallbackIcon;
  final bool isCircle;

  const ArtworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.accentColor = AppColors.brandOrange,
    this.fallbackIcon = Icons.music_note_rounded,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            accentColor,
            Color.lerp(accentColor, Colors.black, 0.55) ?? AppColors.surfaceElevated,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          color: Colors.white.withAlpha(220),
          size: _resolveIconSize(),
        ),
      ),
    );

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return fallback;
    }

    final Widget image = Image.network(
      imageUrl!,
      width: width,
      height: height,
      fit: BoxFit.cover,
      loadingBuilder: (
        BuildContext context,
        Widget child,
        ImageChunkEvent? loadingProgress,
      ) {
        if (loadingProgress == null) return child;
        return fallback;
      },
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) {
        return fallback;
      },
    );

    if (isCircle) {
      return ClipOval(child: image);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: image,
    );
  }

  double _resolveIconSize() {
    final double ref = width ?? height ?? 56;
    return (ref * 0.42).clamp(18.0, 56.0);
  }
}
