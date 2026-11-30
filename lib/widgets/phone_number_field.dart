import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/l10n.dart';

import '../theme/app_theme.dart';
import 'app_widgets.dart';
import '../models/country.dart';
import '../services/country_service.dart';

/// Contrôleur du champ téléphone : expose le numéro complet au format
/// international (indicatif + numéro local), ex. +22890000000.
class PhoneNumberController {
  final TextEditingController localNumber = TextEditingController();
  Country country = CountryService.defaultCountry;

  /// Le 0 initial des numéros nationaux est retiré (0 90 00 00 00 -> 90000000).
  String get fullNumber =>
      country.phoneCode + localNumber.text.replaceFirst(RegExp(r'^0+'), '');

  void dispose() => localNumber.dispose();
}

class PhoneNumberField extends StatefulWidget {
  final PhoneNumberController controller;
  final String? label;

  const PhoneNumberField({super.key, required this.controller, this.label});

  @override
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  List<Country> suggested = const [];

  @override
  void initState() {
    super.initState();
    CountryService.fetchSuggested().then((list) {
      if (!mounted || list.isEmpty) return;
      setState(() => suggested = list);
    });
  }

  Future<void> _pickCountry() async {
    final picked = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      builder: (context) => CountryPickerSheet(
        suggested: suggested,
        selected: widget.controller.country,
      ),
    );
    if (picked != null) {
      setState(() => widget.controller.country = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final country = widget.controller.country;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(widget.label ?? context.l10n.phone),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 112,
              child: InkWell(
                onTap: _pickCountry,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(country.flag, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          country.phoneCode,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.expand_more_rounded,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: widget.controller.localNumber,
                keyboardType: TextInputType.phone,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(hintText: '90 00 00 00'),
                validator: (value) {
                  final digits = (value ?? '').replaceFirst(RegExp(r'^0+'), '');
                  if (digits.isEmpty) {
                    return context.l10n.requiredField;
                  }
                  if (digits.length < 6 || digits.length > 12) {
                    return context.l10n.invalidPhone;
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Liste des pays avec recherche (par nom ou indicatif). Les pays configurés
/// côté back-office apparaissent en tête, sous « Suggestions ».
class CountryPickerSheet extends StatefulWidget {
  final List<Country> suggested;
  final Country selected;

  const CountryPickerSheet({
    super.key,
    required this.suggested,
    required this.selected,
  });

  @override
  State<CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<CountryPickerSheet> {
  String query = '';

  bool _matches(Country c) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return c.name.toLowerCase().contains(q) ||
        c.phoneCode.contains(q.replaceAll(' ', ''));
  }

  Widget _tile(Country c) => ListTile(
    leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
    title: Text(c.name),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(c.phoneCode, style: const TextStyle(color: Color(0xFF6B7280))),
        if (c == widget.selected) ...[
          const SizedBox(width: 8),
          Icon(
            Icons.check_circle_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ],
    ),
    onTap: () => Navigator.pop(context, c),
  );

  Widget _header(String label) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Color(0xFF6B7280),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final suggested = widget.suggested.where(_matches).toList();
    final others = CountryService.allCountries
        .where((c) => !widget.suggested.contains(c) && _matches(c))
        .toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              MediaQuery.of(context).viewInsets.bottom > 0 ? 8 : 0,
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: context.l10n.searchCountry,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              children: [
                if (suggested.isNotEmpty) ...[
                  _header(context.l10n.suggestions),
                  ...suggested.map(_tile),
                  _header(context.l10n.allCountries),
                ],
                ...others.map(_tile),
                if (suggested.isEmpty && others.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(child: Text(context.l10n.noCountryFound)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
