import 'package:flutter/material.dart';

import '../../../core/theme/paper_icons.dart';
import '../../../l10n/app_localizations.dart';

enum AppMessageType { info, success, warning, error }

Future<void> showAppMessageDialog(
  BuildContext context, {
  required String message,
  AppMessageType type = AppMessageType.info,
  String? title,
}) {
  final l10n = AppLocalizations.of(context)!;
  final colorScheme = Theme.of(context).colorScheme;

  final icon = switch (type) {
    AppMessageType.info => PaperArt.pigeonGlasses.image(72),
    AppMessageType.success => PaperArt.pigeonCelebrating.image(80),
    AppMessageType.warning => Icon(
      PaperIcons.triangleExclamation,
      size: 40,
      color: colorScheme.error,
    ),
    AppMessageType.error => PaperArt.pigeonWrench.image(72),
  };

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: icon,
      title: title != null ? Text(title, textAlign: TextAlign.center) : null,
      content: Text(message, textAlign: TextAlign.center),
      actions: [FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.ok))],
      actionsAlignment: MainAxisAlignment.center,
    ),
  );
}
