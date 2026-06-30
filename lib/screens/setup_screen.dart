import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/house_provider.dart';
import '../models/housemate.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  int _selectedColor = 0xFF6C63FF;
  String _searchQuery = '';
  Housemate? _editingHousemate;

  final List<int> _colors = [
    0xFF6C63FF, // purple
    0xFF26A69A, // teal
    0xFFEF5350, // red
    0xFFFFA726, // orange
    0xFF42A5F5, // blue
    0xFF66BB6A, // green
    0xFFEC407A, // pink
    0xFF8D6E63, // brown
  ];

  void _addHousemate() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    context.read<HouseProvider>().addHousemate(name, _selectedColor);
    _nameController.clear();
  }

  void _editHousemate(Housemate housemate) {
    setState(() {
      _editingHousemate = housemate;
      _nameController.text = housemate.name;
      _selectedColor = housemate.colorValue;
    });
  }

  void _saveHousemate() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    if (_editingHousemate == null) {
      context.read<HouseProvider>().addHousemate(name, _selectedColor);
    } else {
      context.read<HouseProvider>().updateHousemate(
        id: _editingHousemate!.id,
        name: name,
        colorValue: _selectedColor,
      );
    }

    _editingHousemate = null;
    _nameController.clear();
  }

  void _cancelEdit() {
    setState(() {
      _editingHousemate = null;
      _nameController.clear();
      _selectedColor = 0xFF6C63FF;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final housemates = provider.housemates
        .where((h) => h.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('House Setup'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add housemates',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search housemates',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 16),

            // Color picker
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _colors.length,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => setState(() => _selectedColor = _colors[i]),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(_colors[i]),
                      shape: BoxShape.circle,
                      border: _selectedColor == _colors[i]
                          ? Border.all(color: Colors.black, width: 2.5)
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Name input + add button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'Housemate name',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _saveHousemate(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _saveHousemate,
                  child: Text(_editingHousemate == null ? 'Add' : 'Save'),
                ),
                if (_editingHousemate != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _cancelEdit,
                    child: const Text('Cancel'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),

            const Text(
              'Housemates',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            // Housemate list
            Expanded(
              child: housemates.isEmpty
                  ? const Center(
                      child: Text(
                        'No housemates yet — add one above',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: housemates.length,
                      itemBuilder: (_, i) {
                        final h = housemates[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Color(h.colorValue),
                            child: Text(
                              h.name[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(h.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () => _editHousemate(h),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () => context
                                    .read<HouseProvider>()
                                    .deleteHousemate(h.id),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
