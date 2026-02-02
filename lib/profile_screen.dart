import 'package:flutter/material.dart';
import 'auth_service.dart';

class ProfileScreen extends StatefulWidget {
  final String username;
  const ProfileScreen({super.key, required this.username});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late List<String> _savedPasswords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedPasswords();
  }

  Future<void> _loadSavedPasswords() async {
    final passwords = await AuthService.getSavedPasswords(widget.username);
    setState(() {
      _savedPasswords = passwords;
      _isLoading = false;
    });
  }

  Future<void> _deletePassword(String password) async {
    await AuthService.deletePassword(widget.username, password);
    await _loadSavedPasswords();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            margin: const EdgeInsets.only(bottom: 24),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.account_circle, size: 64, color: Colors.deepPurple),
                  const SizedBox(height: 16),
                  Text(
                    'Профиль пользователя',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.username,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.deepPurple),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(
            'Сохранённые пароли (${_savedPasswords.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_savedPasswords.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Icon(Icons.lock_open, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    'Нет сохранённых паролей',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _savedPasswords.length,
              itemBuilder: (ctx, idx) {
                final pwd = _savedPasswords[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.vpn_key, color: Colors.deepPurple),
                    title: SelectableText(
                      pwd,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy, size: 20),
                          onPressed: () async {
                            // Copy to clipboard
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: const Text('Удалить пароль?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(c),
                                    child: const Text('Отмена'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      _deletePassword(pwd);
                                      Navigator.pop(c);
                                    },
                                    child: const Text('Удалить', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: 24),
          Card(
            margin: EdgeInsets.zero,
            color: Colors.black,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'О приложении',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.deepPurple),
                  ),
                  const SizedBox(height: 8),
                  const Text('Генератор паролей v1.0', style: TextStyle(color: Colors.deepPurple)),
                  const SizedBox(height: 4),
                  const Text('Надёжное и безопасное создание паролей', style: TextStyle(color: Colors.deepPurple)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
