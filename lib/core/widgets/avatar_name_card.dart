
import 'dart:convert';

import 'package:flutter/material.dart';

class AvatarNameCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String? imageUrl;
  final Widget? trailing;

  const AvatarNameCard({
    super.key,
    required this.name,
    required this.subtitle,
    this.imageUrl,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = name.trim().isEmpty ? '?' : name.trim();
    final displaySubtitle = subtitle.trim().isEmpty ? '-' : subtitle.trim();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _buildAvatar(displayName),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displaySubtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String displayName) {
    final provider = _getImageProvider(imageUrl);

    if (provider == null) {
      return _buildInitialAvatar(displayName);
    }

    return CircleAvatar(
      radius: 28,
      backgroundColor: Colors.blue.shade50,
      child: ClipOval(
        child: Image(
          image: provider,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildInitialAvatar(displayName),
        ),
      ),
    );
  }

  Widget _buildInitialAvatar(String displayName) {
    final initial = displayName.isEmpty ? '?' : displayName[0].toUpperCase();

    return CircleAvatar(
      radius: 28,
      backgroundColor: Colors.blue.shade50,
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  ImageProvider? _getImageProvider(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;

    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return NetworkImage(raw);
    }

    try {
      if (raw.startsWith('data:image')) {
        final parts = raw.split(',');
        if (parts.length == 2 && parts[1].trim().isNotEmpty) {
          return MemoryImage(base64Decode(parts[1].trim()));
        }
        return null;
      }

      return MemoryImage(base64Decode(raw));
    } catch (_) {
      return null;
    }
  }
}
