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
  int _selectedColor = 0xFF6C63FF;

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final housemates = provider.housemates;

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
            const Text('Add housemates',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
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
                    onSubmitted: (_) => _addHousemate(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addHousemate,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            const Text('Housemates',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),

            // Housemate list
            Expanded(
              child: housemates.isEmpty
                  ? const Center(
                      child: Text('No housemates yet — add one above',
                          style: TextStyle(color: Colors.grey)),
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
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () =>
                                context.read<HouseProvider>().deleteHousemate(h.id),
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