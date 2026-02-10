import 'package:flutter/material.dart';
import 'second_screen.dart';
import 'auth_service.dart';
import 'notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _username;

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final user = await AuthService.getCurrentUser();
    setState(() => _username = user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Главный экран'),
        actions: [
          if (_username != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: Text('👤 $_username')),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Выход',
              onPressed: () async {
                final nav = Navigator.of(context);
                await AuthService.logout();
                if (!mounted) return;
                nav.pushReplacementNamed('/login');
              },
            ),
          ]
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _username != null
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SecondScreen(username: _username!)),
                      )
                  : null,
              child: const Text('Перейти в генератор паролей'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                NotificationService().showNotification(
                  id: 1,
                  title: 'Привет!',
                  body: 'Это тестовое уведомление от приложения',
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Уведомление отправлено!')),
                );
              },
              child: const Text('Отправить уведомление'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final scheduledTime = DateTime.now().add(const Duration(seconds: 5));
                NotificationService().scheduleNotification(
                  id: 2,
                  title: 'Отложенное уведомление',
                  body: 'Это уведомление будет показано через 5 секунд',
                  scheduledDateTime: scheduledTime,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Уведомление запланировано на 5 сек!')),
                );
              },
              child: const Text('Отправить отложенное уведомление'),
            ),
            if (_username == null) ...[
              const SizedBox(height: 16),
              const Text('Пожалуйста, войдите в аккаунт'),
            ]
          ],
        ),
      ),
    );
  }
}
