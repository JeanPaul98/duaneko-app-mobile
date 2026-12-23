import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import '../../models/mission.dart';
import '../../services/mission_service.dart';
import '../../services/offline_queue.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import '../queue_screen.dart';
import 'mission_screen.dart';

String missionStateLabel(BuildContext context, String state) => switch (state) {
  'assigned' => context.l10n.missionToAccept,
  'accepted' => context.l10n.missionAccepted,
  'in_progress' => context.l10n.statusInProgress,
  _ => context.l10n.statusDone,
};

/// Date et heure dans le fuseau du téléphone.
String missionDate(BuildContext context, DateTime date) => DateFormat.MMMd(
  Localizations.localeOf(context).languageCode,
).add_Hm().format(date);

class MissionsScreen extends StatelessWidget {
  const MissionsScreen({super.key});

  Future<void> _refresh() async {
    await OfflineQueue.instance.sync();
    await MissionService.instance.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final service = MissionService.instance;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListenableBuilder(
            listenable: Listenable.merge([service, OfflineQueue.instance]),
            builder: (context, _) {
              final missions = [
                for (final mission in service.missions)
                  if (MissionService.stateOf(mission) case final state
                      when state != 'declined')
                    (mission, state),
              ];
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  Text(
                    context.l10n.navMissions,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const QueueBanner(),
                  if (service.offline)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(context.l10n.missionsOffline),
                    ),
                  if (missions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xl),
                      child: Text(
                        context.l10n.missionsEmpty,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final (mission, state) in missions)
                    _MissionCard(mission: mission, state: state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission, required this.state});

  final Mission mission;
  final String state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final due = mission.dueAt;
    final late = due != null && due.isBefore(DateTime.now());
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MissionScreen(id: mission.id)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${mission.reference} · ${mission.label}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                mission.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(missionStateLabel(context, state)),
                  if (state != 'done' && mission.priority != null)
                    Text(
                      mission.priority!,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: mission.priority == 'P1' ? scheme.error : null,
                      ),
                    ),
                  if (MissionService.waiting(mission).isNotEmpty)
                    Text(
                      context.l10n.missionWaiting,
                      style: TextStyle(color: scheme.primary),
                    ),
                ],
              ),
              if (due != null && state != 'done')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    context.l10n.missionDue(missionDate(context, due)),
                    style: TextStyle(color: late ? scheme.error : null),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
