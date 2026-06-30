import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../providers/house_provider.dart';

class StudentRegistrationScreen extends StatefulWidget {
  const StudentRegistrationScreen({super.key});

  @override
  State<StudentRegistrationScreen> createState() =>
      _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState extends State<StudentRegistrationScreen> {
  final _nameController = TextEditingController();
  final _regController = TextEditingController();
  final _courseController = TextEditingController();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Student? _editing;

  void _submit() {
    final name = _nameController.text.trim();
    final reg = _regController.text.trim();
    final course = _courseController.text.trim();
    if (name.isEmpty || reg.isEmpty || course.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );
      return;
    }

    final provider = context.read<HouseProvider>();
    if (_editing == null) {
      provider.addStudent(name: name, registrationNumber: reg, course: course);
    } else {
      provider.updateStudent(
        id: _editing!.id,
        name: name,
        registrationNumber: reg,
        course: course,
      );
      _editing = null;
    }

    _nameController.clear();
    _regController.clear();
    _courseController.clear();
  }

  void _startEdit(Student student) {
    setState(() {
      _editing = student;
      _nameController.text = student.name;
      _regController.text = student.registrationNumber;
      _courseController.text = student.course;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editing = null;
      _nameController.clear();
      _regController.clear();
      _courseController.clear();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regController.dispose();
    _courseController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final students = provider.searchStudents(_searchQuery);

    return Scaffold(
      appBar: AppBar(title: const Text('Student Registration')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search students',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Student name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _regController,
              decoration: const InputDecoration(
                labelText: 'Registration number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _courseController,
              decoration: const InputDecoration(
                labelText: 'Course',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _submit,
                    child: Text(
                      _editing == null ? 'Add student' : 'Update student',
                    ),
                  ),
                ),
                if (_editing != null) ...[
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: _cancelEdit,
                    child: const Text('Cancel'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: students.isEmpty
                  ? const Center(
                      child: Text(
                        'No students found.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.separated(
                      itemCount: students.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final s = students[index];
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            title: Text(s.name),
                            subtitle: Text(
                              '${s.registrationNumber} • ${s.course}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _startEdit(s),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => provider.deleteStudent(s.id),
                                ),
                              ],
                            ),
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
}
