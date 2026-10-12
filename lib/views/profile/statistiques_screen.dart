import 'package:dio/dio.dart';
import 'package:duaneko_2/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_client.dart';

class StatistiquesScreen extends StatefulWidget {
  const StatistiquesScreen({super.key});

  @override
  State<StatistiquesScreen> createState() => _StatistiquesScreenState();
}

class _StatistiquesScreenState extends State<StatistiquesScreen> {
  int totalCount = 0;
  int doneCount = 0;
  int mineCount = 0;
  int mineDoneCount = 0;
  bool loading = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    getStats();
  }

  // GET /auth/reports/stats : compteurs calculés côté serveur sur l'ensemble
  // des signalements (et non plus sur une page de 50 côté client).
  Future<void> getStats() async {
    try {
      final res = await ApiClient.dio.get('/auth/reports/stats');
      final stats = res.data['stats'] as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        totalCount = stats['total'] as int;
        doneCount = stats['done'] as int;
        mineCount = stats['mine'] as int;
        mineDoneCount = stats['mine_done'] as int;
        failed = false;
        loading = false;
      });
    } on DioException catch (e) {
      debugPrint('Erreur statistiques: ${e.response?.statusCode}');
      if (!mounted) return;
      setState(() {
        failed = true;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
      ),
      body: RefreshIndicator(
        onRefresh: getStats,
        // ListView (défilable) : plus de dépassement sur petits écrans.
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (failed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Impossible de charger les statistiques. Tirez pour réessayer.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            _StatCard(
                icon: Icons.report,
                label: 'Mes signalements',
                value: mineCount,
                loading: loading),
            _StatCard(
                icon: Icons.check_circle,
                label: 'Mes signalements ramassés',
                value: mineDoneCount,
                loading: loading),
            _StatCard(
                icon: Icons.report,
                label: 'Signalements (tous)',
                value: totalCount,
                loading: loading),
            _StatCard(
                icon: Icons.check_circle,
                label: 'Ramassés (tous)',
                value: doneCount,
                loading: loading),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.loading,
  });

  final IconData icon;
  final String label;
  final int value;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: kPrimaryColor, size: 30),
            const SizedBox(width: 16),
            // Expanded + retour à la ligne : le libellé ne déborde plus.
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.roboto(
                    fontSize: 17, fontWeight: FontWeight.w400),
              ),
            ),
            const SizedBox(width: 12),
            loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(
                    '$value',
                    style: GoogleFonts.roboto(
                        fontSize: 27, fontWeight: FontWeight.w600),
                  ),
          ],
        ),
      ),
    );
  }
}
