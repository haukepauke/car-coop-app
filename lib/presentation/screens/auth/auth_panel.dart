import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/paper_icons.dart';
import '../../../l10n/app_localizations.dart';

class AuthPanel extends StatelessWidget {
  const AuthPanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PaperArt.tuktuk.image(64),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Stack(
                              children: [
                                Positioned(
                                  bottom: 1,
                                  left: 0,
                                  right: 0,
                                  child: Transform.rotate(
                                    angle: -.035,
                                    child: Container(
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: AppTheme.yellow,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: Text(
                                    AppLocalizations.of(context)!.appTitle,
                                    style: theme.textTheme.headlineMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
