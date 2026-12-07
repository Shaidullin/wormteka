import 'package:flutter/material.dart';
import '../services/prefs_service.dart';
import '../widgets/library_selector_button.dart';
import 'lists_screen.dart';
import 'auth_screen.dart';
import'/widgets/app_logo.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _userId;
  String? _userName;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

      Future<void> _loadUser() async {
    final id = await PrefsService.getUserId();
    final name = await PrefsService.getUserName();
    if (mounted) {
      setState(() {
        _userId = id;
        _userName = name;
        _isLoading = false;
      });
    }
  }

    Future<void> _login() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
    
    if (result == true) {
      _loadUser();
    }
  }

  Future<void> _logout() async {
    await PrefsService.saveUserId(null);
    if (mounted) setState(() => _userId = null);
  }

    @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const AppLogo(height: 35),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          actions: const [LibrarySelectorButton()],
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const AppLogo(height: 35),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          actions: const [LibrarySelectorButton()],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Вы не авторизованы', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade800,
                  foregroundColor: Colors.white,
                ),
                onPressed: _login,
                child: const Text('Войти или зарегистрироваться'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const AppLogo(height: 35),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
        actions: [
          const LibrarySelectorButton(),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти',
          ),
        ],
      ),
        body: ListView(
        children: [
                    Container(
            padding: const EdgeInsets.all(20),
            color: Colors.green.shade50,
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30, 
                  backgroundColor: const Color(0xFF2E7D32),
                  child: Icon(Icons.person, color: Colors.white, size: 35),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _userName ?? 'Пользователь', 
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF2E7D32)),
                    ),
                    const Text('Читатель Вормтеки', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.book, color: const Color(0xFF2E7D32)),
            title: const Text('Забронированные книги'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ListsScreen(title: 'Мои брони', type: 'booked'),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bookmark, color: Colors.blue),
            title: const Text('Закладки'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Закладки (в разработке)')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person, color: Colors.green),
            title: const Text('Любимые авторы'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ListsScreen(title: 'Любимые авторы', type: 'authors'),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category, color: Colors.orange),
            title: const Text('Любимые жанры'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ListsScreen(title: 'Любимые жанры', type: 'genres'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}