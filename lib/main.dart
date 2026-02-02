import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'auth_screen.dart';
import 'home_screen.dart';
import 'auth_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Color _seedColor = Colors.deepPurple;
  String? _currentUser;
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    final user = await AuthService.getCurrentUser();
    setState(() {
      _currentUser = user;
      _isCheckingAuth = false;
    });
  }

  void _setThemeMode(ThemeMode mode) => setState(() => _themeMode = mode);
  void _setSeedColor(Color color) => setState(() => _seedColor = color);

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return MaterialApp(
        home: Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A1A2E), Color(0xFF0F3460)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(child: CircularProgressIndicator()),
          ),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor, brightness: Brightness.light),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor, brightness: Brightness.dark),
      ),
      themeMode: _themeMode,
      home: _currentUser != null ? const HomeScreen() : const AuthScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == '/home') {
          return MaterialPageRoute(builder: (_) => const HomeScreen());
        }
        if (settings.name == '/login') {
          return MaterialPageRoute(builder: (_) => const AuthScreen());
        }
        return null;
      },
    );
  }
}

extension on GeneratorPage {
  void _showThemeDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        ThemeMode current = themeMode;
        Color seed = seedColor;
        return StatefulBuilder(builder: (c, setState) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Тема', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                RadioListTile<ThemeMode>(
                  title: const Text('Системная'),
                  value: ThemeMode.system,
                  groupValue: current,
                  onChanged: (v) => setState(() => current = v ?? ThemeMode.system),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Светлая'),
                  value: ThemeMode.light,
                  groupValue: current,
                  onChanged: (v) => setState(() => current = v ?? ThemeMode.light),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Тёмная'),
                  value: ThemeMode.dark,
                  groupValue: current,
                  onChanged: (v) => setState(() => current = v ?? ThemeMode.dark),
                ),
                const SizedBox(height: 8),
                const Text('Цвет акцента', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in [Colors.deepPurple, Colors.teal, Colors.indigo, Colors.orange, Colors.pink])
                      ChoiceChip(
                        label: const SizedBox.shrink(),
                        selected: seed == c,
                        avatar: CircleAvatar(backgroundColor: c),
                        onSelected: (_) => setState(() => seed = c),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.pop(c), child: const Text('Отмена')),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        onThemeModeChanged(current);
                        onSeedColorChanged(seed);
                        Navigator.pop(c);
                      },
                      child: const Text('Применить'),
                    ),
                  ],
                )
              ],
            ),
          );
        });
      },
    );
  }
}

/// ---------- ЭКРАН 1 ----------
class GeneratorPage extends StatefulWidget {
  final ThemeMode themeMode;
  final Color seedColor;
  final void Function(ThemeMode) onThemeModeChanged;
  final void Function(Color) onSeedColorChanged;

  const GeneratorPage({
    super.key,
    required this.themeMode,
    required this.seedColor,
    required this.onThemeModeChanged,
    required this.onSeedColorChanged,
  });

  @override
  State<GeneratorPage> createState() => _GeneratorPageState();
}

class _GeneratorPageState extends State<GeneratorPage> {
  int length = 12;
  bool letters = true;
  bool numbers = true;
  bool symbols = false;

  String generatePassword() {
    const l = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const n = '0123456789';
    const s = '!@#\$%^&*()_+-=[]{};:,.<>?';

    String chars = '';
    if (letters) chars += l;
    if (numbers) chars += n;
    if (symbols) chars += s;

    final random = Random();
    return List.generate(
      length,
      (i) => chars[random.nextInt(chars.length)],
    ).join();
  }

  void goToResult() {
    if (!letters && !numbers && !symbols) return;

    final password = generatePassword();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(password: password),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '🔐 Генератор паролей',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Тема',
                      icon: const Icon(Icons.color_lens),
                      onPressed: () => widget._showThemeDialog(context),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Card(
                  margin: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 12,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text('Длина: $length'),
                        Slider(
                          value: length.toDouble(),
                          min: 6,
                          max: 32,
                          divisions: 26,
                          onChanged: (v) =>
                              setState(() => length = v.toInt()),
                        ),

                        SwitchListTile(
                          title: const Text('Буквы'),
                          value: letters,
                          activeThumbImage: null,
                          activeThumbColor: Colors.deepPurple,
                          onChanged: (v) => setState(() => letters = v),
                        ),
                        SwitchListTile(
                          title: const Text('Цифры'),
                          value: numbers,
                          activeThumbImage: null,
                          activeThumbColor: Colors.deepPurple,
                          onChanged: (v) => setState(() => numbers = v),
                        ),
                        SwitchListTile(
                          title: const Text('Символы'),
                          value: symbols,
                          activeThumbImage: null,
                          activeThumbColor: Colors.deepPurple,
                          onChanged: (v) => setState(() => symbols = v),
                        ),

                        const Spacer(),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: goToResult,
                            child: const Text(
                              'СГЕНЕРИРОВАТЬ',
                              style: TextStyle(
                                fontSize: 16,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ---------- ЭКРАН 2 ----------
class ResultPage extends StatelessWidget {
  final String password;
  const ResultPage({super.key, required this.password});

  void copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: password));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Скопировано 📋')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F3460),
              Color(0xFF533483),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),

              const Spacer(),

              Card(
                margin: const EdgeInsets.all(24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 16,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Твой пароль',
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        password,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => copy(context),
                        icon: const Icon(Icons.copy),
                        label: const Text('Скопировать'),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
