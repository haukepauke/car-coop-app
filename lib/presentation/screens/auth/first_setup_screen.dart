import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/paper_icons.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/settings_provider.dart';
import 'auth_panel.dart';

class FirstSetupScreen extends ConsumerStatefulWidget {
  const FirstSetupScreen({super.key});

  @override
  ConsumerState<FirstSetupScreen> createState() => _FirstSetupScreenState();
}

class _FirstSetupScreenState extends ConsumerState<FirstSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final currentUrl = ref.read(apiUrlProvider);
    if (currentUrl != null && currentUrl.isNotEmpty) {
      _urlController.text = currentUrl;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final url = _urlController.text.trim().replaceAll(RegExp(r'/$'), '');
    await saveApiUrl(ref, url);
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AuthPanel(
      children: [
        Text(
          l10n.setupSubtitle,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 22),
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: l10n.settingsServerUrl,
              hintText: 'http://192.168.1.10:8000',
              prefixIcon: const Icon(PaperIcons.link),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return l10n.setupUrlRequired;
              if (!v.startsWith('http')) return l10n.setupUrlInvalid;
              return null;
            },
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: Text(l10n.setupContinue)),
      ],
    );
  }
}
