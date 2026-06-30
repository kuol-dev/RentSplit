import 'package:flutter/material.dart';
import '../models/api_record.dart';
import '../services/api_service.dart';

class ApiRecordsScreen extends StatefulWidget {
  const ApiRecordsScreen({super.key});

  @override
  State<ApiRecordsScreen> createState() => _ApiRecordsScreenState();
}

class _ApiRecordsScreenState extends State<ApiRecordsScreen> {
  final _service = ApiService();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  late Future<List<ApiRecord>> _recordsFuture;
  List<ApiRecord> _originalRecords = [];
  List<ApiRecord> _displayRecords = [];
  bool _translateToEnglish = false;
  bool _isTranslating = false;

  @override
  void initState() {
    super.initState();
    _recordsFuture = _fetchRecords();
  }

  Future<List<ApiRecord>> _fetchRecords() async {
    final records = await _service.fetchRecords();
    _originalRecords = records;
    _displayRecords = records;
    return records;
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim();
    });
  }

  List<ApiRecord> _filteredRecords() {
    if (_searchQuery.isEmpty) return _displayRecords;
    final query = _searchQuery.toLowerCase();
    return _displayRecords.where((record) {
      return record.title.toLowerCase().contains(query) ||
          record.body.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Records'),
        backgroundColor: theme.colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: Icon(
              Icons.translate,
              color: _translateToEnglish ? Colors.yellowAccent : null,
            ),
            tooltip: 'Toggle English translation',
            onPressed: _isTranslating
                ? null
                : () async {
                    if (!_translateToEnglish) {
                      setState(() => _isTranslating = true);
                      try {
                        final translated = await _service
                            .translateRecordsToEnglish(_originalRecords);
                        setState(() {
                          _displayRecords = translated;
                          _translateToEnglish = true;
                        });
                      } catch (_) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Translation failed. Showing original records.',
                              ),
                            ),
                          );
                        }
                      } finally {
                        setState(() => _isTranslating = false);
                      }
                    } else {
                      setState(() {
                        _displayRecords = _originalRecords;
                        _translateToEnglish = false;
                      });
                    }
                  },
          ),
        ],
      ),
      body: FutureBuilder<List<ApiRecord>>(
        future: _recordsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        setState(() => _recordsFuture = _fetchRecords());
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final records = _filteredRecords();

          return RefreshIndicator(
            onRefresh: () async {
              final refreshed = await _fetchRecords();
              setState(() {
                _recordsFuture = Future.value(refreshed);
              });
            },
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search records',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            ),
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: records.isEmpty
                      ? const Center(
                          child: Text(
                            'No records match your search.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: records.length,
                          itemBuilder: (context, index) {
                            final item = records[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  title: Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      item.body,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  trailing: CircleAvatar(
                                    backgroundColor: theme.colorScheme.primary,
                                    child: Text(
                                      item.userId.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
