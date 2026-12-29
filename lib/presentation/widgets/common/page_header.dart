import 'package:flutter/material.dart';

import '../../../core/theme/paper_icons.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.icon, required this.title});

  final PaperArt icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
      child: Card(
        color: theme.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              icon.image(44),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: theme.textTheme.headlineMedium)),
            ],
          ),
        ),
      ),
    );
  }
}
