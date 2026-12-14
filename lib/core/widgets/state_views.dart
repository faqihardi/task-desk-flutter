import 'package:flutter/material.dart';

/// Widget state seragam (loading / empty / error) untuk semua screen.
///
/// Bila [onRefresh] diisi, konten dibungkus `RefreshIndicator` + list yang
/// selalu bisa di-scroll sehingga pull-to-refresh tetap jalan di state kosong
/// maupun error.
class AppStateView extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;
  final Future<void> Function()? onRefresh;
  final bool isError;
  final bool isLoading;

  const AppStateView._({
    this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.actionIcon = Icons.refresh,
    this.onAction,
    this.onRefresh,
    this.isError = false,
    this.isLoading = false,
  });

  /// State memuat data.
  const AppStateView.loading({String message = 'Memuat data...'})
      : this._(title: message, isLoading: true);

  /// State data kosong (bukan error).
  const AppStateView.empty({
    IconData icon = Icons.inbox_outlined,
    required String title,
    String? message,
    String? actionLabel,
    IconData actionIcon = Icons.add,
    VoidCallback? onAction,
    Future<void> Function()? onRefresh,
  }) : this._(
          icon: icon,
          title: title,
          message: message,
          actionLabel: actionLabel,
          actionIcon: actionIcon,
          onAction: onAction,
          onRefresh: onRefresh,
        );

  /// State gagal memuat, dengan tombol "Coba Lagi".
  const AppStateView.error({
    IconData icon = Icons.cloud_off_outlined,
    String title = 'Terjadi kesalahan',
    required String message,
    VoidCallback? onRetry,
    Future<void> Function()? onRefresh,
  }) : this._(
          icon: icon,
          title: title,
          message: message,
          actionLabel: 'Coba Lagi',
          onAction: onRetry,
          onRefresh: onRefresh,
          isError: true,
        );

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    if (onRefresh == null) return Center(child: content);

    return RefreshIndicator(
      onRefresh: onRefresh!,
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(child: content),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (isLoading) {
      return Semantics(
        liveRegion: true,
        label: title,
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    final iconColor = isError ? colorScheme.error : colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            container: true,
            label: [title, if (message != null) message].join('. '),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isError
                            ? colorScheme.errorContainer
                            : colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 40,
                        color: isError ? colorScheme.onErrorContainer : iconColor,
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium,
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            isError
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                    onPressed: onAction,
                    icon: Icon(actionIcon),
                    label: Text(actionLabel!),
                  )
                : OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                    onPressed: onAction,
                    icon: Icon(actionIcon),
                    label: Text(actionLabel!),
                  ),
          ],
        ],
      ),
    );
  }
}
