import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';

import '../../theme/app_theme.dart';

class MyAccountScreen extends StatelessWidget {
  const MyAccountScreen({super.key, required this.userInfo});

  final Map<String, dynamic> userInfo;

  @override
  Widget build(BuildContext context) {
    final fullName =
        '${userInfo['first_name'] ?? ''} ${userInfo['last_name'] ?? ''}'.trim();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myAccount)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.sm,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.person_outline_rounded,
                  label: context.l10n.fullName,
                  value: fullName.isEmpty ? '—' : fullName,
                ),
                const Divider(indent: 68),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: context.l10n.phone,
                  value: '${userInfo['phone_number'] ?? '—'}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: scheme.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
