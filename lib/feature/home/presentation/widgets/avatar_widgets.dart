import 'package:flutter/material.dart';

class AvatarWidget extends StatelessWidget {
  final String username;
  final String? imageUrl;
  final double size;

  const AvatarWidget({
    super.key,
    required this.username,
    this.imageUrl,
    this.size = 46,
  });

  // Generate consistent color from username
  Color _colorFromUsername() {
    const colors = [
      Color(0xFF7B7FF6),  // purple
      Color(0xFF1D9E75),  // teal
      Color(0xFFE1306C),  // pink
      Color(0xFFBA7517),  // amber
      Color(0xFF185FA5),  // blue
      Color(0xFF993C1D),  // coral
    ];
    final index = username.codeUnits.fold(0, (a, b) => a + b) % colors.length;
    return colors[index];
  }

  String _initials() {
    if (username.isEmpty) return '?';
    final parts = username.replaceAll('_', ' ').split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return username.substring(0, username.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _colorFromUsername(),
      ),
      child: ClipOval(
        child: hasImage
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _Initials(
                  text: _initials(),
                  size: size,
                ),
              )
            : _Initials(text: _initials(), size: size),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  final String text;
  final double size;

  const _Initials({required this.text, required this.size});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.35,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}