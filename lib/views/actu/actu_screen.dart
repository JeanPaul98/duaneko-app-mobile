import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../constants/endpoints.dart';
import '../../services/api_client.dart';
import 'detail_actu_screen.dart';

class ActuScreen extends StatefulWidget {
  const ActuScreen({super.key});

  @override
  State<ActuScreen> createState() => _ActuScreenState();
}

class _ActuScreenState extends State<ActuScreen> {
  static const int _perPage = 15;

  final List reports = [];
  final ScrollController _scrollController = ScrollController();

  int _currentPage = 0;
  int _lastPage = 1;
  bool _isLoading = false;
  bool _hasError = false;

  bool get _hasMore => _currentPage < _lastPage;

  // GET /auth/reports/all est paginé :
  // { reports: { data: [...], current_page, last_page, per_page, total } }
  Future<void> loadNextPage() async {
    if (_isLoading || !_hasMore) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final res = await ApiClient.dio.get('/auth/reports/all',
          queryParameters: {'page': _currentPage + 1, 'per_page': _perPage});
      final pagination = res.data['reports'] as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        reports.addAll(pagination['data'] as List);
        _currentPage = pagination['current_page'] as int;
        _lastPage = pagination['last_page'] as int;
      });
    } on DioException catch (e) {
      debugPrint('Erreur chargement signalements: ${e.message}');
      if (mounted) setState(() => _hasError = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> refresh() async {
    setState(() {
      reports.clear();
      _currentPage = 0;
      _lastPage = 1;
    });
    await loadNextPage();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 300) {
      loadNextPage();
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    loadNextPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: Container(),
          title: const Text('Actualite'),
        ),
        body: reports.isEmpty && _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: refresh,
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: reports.length + 1,
                  itemBuilder: (context, index) {
                    if (index == reports.length) {
                      return _buildFooter();
                    }
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 40,
                          child: CachedNetworkImage(
                            imageUrl:
                                "${Endpoints.baseUrl}/image/${reports[index]['image']}",
                          ),
                        ),
                        title: Text(reports[index]['type'] ?? ''),
                        subtitle: Text(reports[index]['status'] ?? ''),
                        trailing: const Icon(Icons.navigate_next),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    DetailActuScreen(report: reports[index])),
                          );
                        },
                      ),
                    );
                  },
                ),
              ));
  }

  Widget _buildFooter() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_hasError) {
      return Center(
        child: TextButton(
          onPressed: loadNextPage,
          child: const Text('Erreur de chargement. Réessayer'),
        ),
      );
    }
    if (reports.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('Aucun signalement pour le moment.')),
      );
    }
    return const SizedBox(height: 16);
  }
}
