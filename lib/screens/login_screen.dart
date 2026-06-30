import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/house_provider.dart';
import 'dashboard_screen.dart';
import 'interaction_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  int _selectedColor = 0xFF6C63FF;
  bool _isLoginMode = true;
  bool _loading = false;

  final List<int> _colors = [
    0xFF6C63FF,
    0xFF26A69A,
    0xFFEF5350,
    0xFFFFA726,
    0xFF42A5F5,
    0xFF66BB6A,
    0xFFEC407A,
    0xFF8D6E63,
    0xFFAB47BC,
    0xFF29B6F6,
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<HouseProvider>();
    _isLoginMode = provider.hasCredentials;
  }

  Future<void> _submit() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showError('Username and password are required.');
      return;
    }

    if (_isLoginMode) {
      final provider = context.read<HouseProvider>();
      if (!provider.authenticate(username, password)) {
        _showError('Invalid login credentials.');
        return;
      }
      _navigateHome();
      return;
    }

    if (name.isEmpty) {
      _showError('Your display name is required.');
      return;
    }

    setState(() => _loading = true);
    await context.read<HouseProvider>().saveCredentials(username, password);
    await context.read<HouseProvider>().saveProfile(name, _selectedColor);
    if (!mounted) return;
    _navigateHome();
  }

  void _navigateHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final title = _isLoginMode ? 'Login' : 'Register';
    final actionText = _isLoginMode ? 'Sign in' : 'Create account';

    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(
                'Welcome back',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                _isLoginMode
                    ? 'Enter your credentials to continue.'
                    : 'Register a new account to start using RentSplit.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              if (!_isLoginMode) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Display name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pick a color',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _colors.map((color) {
                    final selected = _selectedColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: selected ? 48 : 40,
                        height: selected ? 48 : 40,
                        decoration: BoxDecoration(
                          color: Color(color),
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 3,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _loading ? null : _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(actionText, style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  if (!provider.hasCredentials) return;
                  setState(() {
                    _isLoginMode = !_isLoginMode;
                  });
                },
                child: Text(
                  provider.hasCredentials
                      ? (_isLoginMode
                            ? 'Create a new account'
                            : 'Already have an account? Log in')
                      : 'Register a new account',
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const InteractionScreen(),
                    ),
                  );
                },
                child: const Text('Interaction Demo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
