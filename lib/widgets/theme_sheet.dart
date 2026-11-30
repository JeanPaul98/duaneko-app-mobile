import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/theme_service.dart';
import '../theme/app_theme.dart';
import 'language_sheet.dart';

/// Feuille de choix du thème : automatique, clair ou sombre.
Future<void> showThemeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      final color = Theme.of(sheetContext).colorScheme.primary;
      final l10n = sheetContext.l10n;
      final options = <(ThemeMode, String)>[
        (ThemeMode.system, l10n.themeSystem),
        (ThemeMode.light, l10n.themeLight),
        (ThemeMode.dark, l10n.themeDark),
      ];

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.chooseTheme,
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final (mode, label) in options)
                OptionTile(
                  name: label,
                  selected: ThemeService.current == mode,
                  color: color,
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await ThemeService.change(mode);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
