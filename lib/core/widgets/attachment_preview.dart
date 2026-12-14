import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Preview lampiran foto (cached) yang bisa diketuk untuk tampil layar penuh.
class AttachmentPreview extends StatelessWidget {
  final String url;
  final String semanticLabel;
  final double height;

  const AttachmentPreview({
    super.key,
    required this.url,
    required this.semanticLabel,
    this.height = 180,
  });

  void _openFullScreen() {
    Get.dialog(
      Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Lampiran Foto'),
            leading: IconButton(
              tooltip: 'Tutup',
              icon: const Icon(Icons.close),
              onPressed: Get.back,
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              child: Semantics(
                image: true,
                label: semanticLabel,
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  placeholder: (_, _) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (_, _, _) => const _BrokenImage(size: 48),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      button: true,
      label: semanticLabel,
      hint: 'Ketuk dua kali untuk memperbesar',
      onTap: _openFullScreen,
      excludeSemantics: true,
      child: InkWell(
        onTap: _openFullScreen,
        borderRadius: BorderRadius.circular(12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: url,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            memCacheHeight: (height * 3).round(),
            placeholder: (_, _) => Container(
              height: height,
              color: colorScheme.surfaceContainerHighest,
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (_, _, _) => Container(
              height: height,
              color: colorScheme.surfaceContainerHighest,
              child: const _BrokenImage(size: 36),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrokenImage extends StatelessWidget {
  final double size;
  const _BrokenImage({required this.size});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: size,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 4),
          Text(
            'Gambar gagal dimuat',
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
