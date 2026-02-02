import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'auth_service.dart';

class SecondScreen extends StatefulWidget {
  final String username;
  const SecondScreen({super.key, required this.username});

  @override
  State<SecondScreen> createState() => _SecondScreenState();
}

class _SecondScreenState extends State<SecondScreen> {
  int _length = 16;
  bool _lower = true;
  bool _upper = true;
  bool _numbers = true;
  bool _symbols = false;

  String _password = '';
  List<String> _savedPasswords = [];

  final _symbolsStr = "!@#\$%^&*()-_=+[]{}|;:'\",.<>?/`~";

  @override
  void initState() {
    super.initState();
    _generatePassword();
    _loadSavedPasswords();
  }

  Future<void> _loadSavedPasswords() async {
    final passwords = await AuthService.getSavedPasswords(widget.username);
    setState(() => _savedPasswords = passwords);
  }

  Future<void> _addToSaved() async {
    if (_password.isEmpty) return;
    await AuthService.savePassword(widget.username, _password);
    await _loadSavedPasswords();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Добавлено в сохранённые')));
  }

  Future<void> _removeSaved(String value) async {
    await AuthService.deletePassword(widget.username, value);
    await _loadSavedPasswords();
  }

  void _showFavorites() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: const Text('Сохранённые пароли'), trailing: Text('${_savedPasswords.length}')),
            const Divider(),
            if (_savedPasswords.isEmpty)
              const Padding(padding: EdgeInsets.all(16), child: Text('Нет сохранённых паролей'))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _savedPasswords.length,
                  itemBuilder: (ctx, i) {
                    final f = _savedPasswords[i];
                    return ListTile(
                      title: SelectableText(f),
                      leading: const Icon(Icons.lock),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            await Clipboard.setData(ClipboardData(text: f));
                            if (!mounted) return;
                            messenger.showSnackBar(const SnackBar(content: Text('Скопировано в буфер')));
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () async {
                            final nav = Navigator.of(context);
                            await _removeSaved(f);
                            if (!mounted) return;
                            nav.pop();
                            _showFavorites();
                          },
                        ),
                      ]),
                    );
                  },
                ),
              )
          ],
        ),
      ),
    );
  }

  void _generatePassword() {
    final charset = _buildCharset();
    if (charset.isEmpty) {
      setState(() => _password = 'Выберите хотя бы один набор символов');
      return;
    }

    final rng = Random.secure();
    final chars = List.generate(_length, (_) => charset[rng.nextInt(charset.length)]);
    setState(() => _password = chars.join());
  }

  List<String> _buildCharset() {
    final List<String> cs = [];
    if (_lower) cs.addAll(List.generate(26, (i) => String.fromCharCode(97 + i)));
    if (_upper) cs.addAll(List.generate(26, (i) => String.fromCharCode(65 + i)));
    if (_numbers) cs.addAll(List.generate(10, (i) => String.fromCharCode(48 + i)));
    if (_symbols) cs.addAll(_symbolsStr.split(''));
    return cs;
  }

  double _entropyBits() {
    final charsetSize = _buildCharset().length;
    if (charsetSize == 0) return 0.0;
    return _length * (log(charsetSize) / log(2));
  }

  String _strengthLabel() {
    final e = _entropyBits();
    if (e < 28) return 'Очень слабый';
    if (e < 36) return 'Слабый';
    if (e < 60) return 'Средний';
    if (e < 128) return 'Сильный';
    return 'Очень сильный';
  }

  Color _strengthColor() {
    final e = _entropyBits();
    if (e < 28) return Colors.red;
    if (e < 36) return Colors.orange;
    if (e < 60) return Colors.yellow.shade700;
    if (e < 128) return Colors.green;
    return Colors.green.shade900;
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _password));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Скопировано в буфер обмена')));
  }

  @override
  Widget build(BuildContext context) {
    final entropy = _entropyBits();

    return Scaffold(
      appBar: AppBar(title: const Text('Генератор паролей')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SelectableText(_password, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Сгенерировать'),
                    onPressed: _generatePassword,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Копировать'),
                  onPressed: _password.isEmpty ? null : _copyToClipboard,
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Добавить в сохранённые',
                  onPressed: _addToSaved,
                  icon: const Icon(Icons.favorite_border),
                ),
                IconButton(
                  tooltip: 'Просмотр сохранённых',
                  onPressed: _showFavorites,
                  icon: const Icon(Icons.list),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Длина: $_length', style: const TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              value: _length.toDouble(),
              min: 4,
              max: 64,
              divisions: 60,
              label: _length.toString(),
              onChanged: (v) => setState(() => _length = v.round()),
              onChangeEnd: (_) => _generatePassword(),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilterChip(
                  label: const Text('a-z'),
                  selected: _lower,
                  onSelected: (v) => setState(() { _lower = v; _generatePassword(); }),
                ),
                FilterChip(
                  label: const Text('A-Z'),
                  selected: _upper,
                  onSelected: (v) => setState(() { _upper = v; _generatePassword(); }),
                ),
                FilterChip(
                  label: const Text('0-9'),
                  selected: _numbers,
                  onSelected: (v) => setState(() { _numbers = v; _generatePassword(); }),
                ),
                FilterChip(
                  label: const Text('Символы'),
                  selected: _symbols,
                  onSelected: (v) => setState(() { _symbols = v; _generatePassword(); }),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Энтропия: ${entropy.toStringAsFixed(1)} бит'),
                Text(_strengthLabel(), style: TextStyle(color: _strengthColor(), fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: (entropy / 128).clamp(0, 1), color: _strengthColor(), backgroundColor: Colors.grey.shade300, minHeight: 8),
            const Spacer(),
            // Кнопка удалена - навигация через BottomNavigationBar в MainMenu
          ],
        ),
      ),
    );
  }
}
