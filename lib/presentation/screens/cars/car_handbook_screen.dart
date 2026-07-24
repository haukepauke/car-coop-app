import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/extensions/exception_extensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/car_handbook_provider.dart';
import '../../../providers/car_provider.dart';

class CarHandbookScreen extends ConsumerWidget {
  const CarHandbookScreen({super.key});

  void _leaveHandbook(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/quick-actions');
  }

  Future<void> _openLink(String? href) async {
    if (href == null) return;
    final uri = Uri.tryParse(href);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final materialL10n = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final carId = ref.watch(selectedCarIdProvider);

    if (carId == null) {
      return Scaffold(body: Center(child: Text(l10n.noCarSelected)));
    }

    final handbookAsync = ref.watch(carHandbookProvider(carId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: materialL10n.backButtonTooltip,
          onPressed: () => _leaveHandbook(context),
        ),
        title: Text(l10n.handbookTitle),
      ),
      body: handbookAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error.toLocalizedMessage(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(carHandbookProvider(carId)),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
        data: (handbook) {
          if (handbook == null) {
            return Center(child: Text(l10n.handbookNotAvailable));
          }

          final locale = Localizations.localeOf(context).toString();
          final dateFormat = DateFormat.yMMMd(locale).add_Hm();
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(carHandbookProvider(carId)),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  l10n.handbookLastUpdated(
                    dateFormat.format(handbook.updatedAt),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                MarkdownBody(
                  data: handbook.content,
                  selectable: true,
                  onTapLink: (_, href, __) => _openLink(href),
                  styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                    p: theme.textTheme.bodyLarge,
                    h1: theme.textTheme.headlineSmall,
                    h2: theme.textTheme.titleLarge,
                    h3: theme.textTheme.titleMedium,
                    a: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                    blockquoteDecoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 4,
                        ),
                      ),
                    ),
                    codeblockDecoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    code: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                if (handbook.attachmentUrls.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    l10n.handbookAttachments,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  _AttachmentGrid(
                    urls: handbook.attachmentUrls,
                  ),
                ],
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => _leaveHandbook(context),
                  icon: const Icon(Icons.close),
                  label: Text(materialL10n.closeButtonLabel),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AttachmentGrid extends ConsumerWidget {
  const _AttachmentGrid({
    required this.urls,
  });

  final List<String> urls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: urls.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final url = urls[index];
        final attachmentAsync = ref.watch(carHandbookAttachmentProvider(url));
        final heroTag = 'handbook-attachment-$index';
        return GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _AttachmentViewer(
                url: url,
                heroTag: heroTag,
              ),
            ),
          ),
          child: Hero(
            tag: heroTag,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: attachmentAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (_, __) => const ColoredBox(
                  color: Colors.black12,
                  child: Icon(Icons.broken_image_outlined),
                ),
                data: (bytes) => Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AttachmentViewer extends ConsumerWidget {
  const _AttachmentViewer({
    required this.url,
    required this.heroTag,
  });

  final String url;
  final String heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attachmentAsync = ref.watch(carHandbookAttachmentProvider(url));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Hero(
          tag: heroTag,
          child: InteractiveViewer(
            minScale: 0.8,
            maxScale: 4,
            child: attachmentAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (_, __) => const Icon(
                Icons.broken_image_outlined,
                color: Colors.white,
                size: 48,
              ),
              data: (bytes) => Image.memory(
                bytes,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
