import 'package:duaneko_2/l10n/l10n.dart';
import 'package:duaneko_2/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpBadge(WidgetTester tester, String status) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: StatusBadge(status)),
        ),
      );

  testWidgets('le badge traduit chaque statut renvoyé par l\'API', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fr'));

    for (final (status, label) in [
      ('pending', l10n.statusPending),
      ('in_progress', l10n.statusInProgress),
      ('done', l10n.statusDone),
      ('received', l10n.statusReceived),
      ('to_qualify', l10n.statusToQualify),
      ('assigned', l10n.statusAssigned),
      ('resolved', l10n.statusDone),
      ('closed', l10n.statusClosed),
      ('rejected', l10n.statusRejected),
    ]) {
      await pumpBadge(tester, status);
      await tester.pump();
      expect(find.text(label), findsOneWidget, reason: status);
    }
  });
}
