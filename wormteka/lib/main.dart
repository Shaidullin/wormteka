import 'package:flutter/material.dart';
import 'screens/library_picker_screen.dart';
import 'screens/home_screen.dart';
import 'services/prefs_service.dart';
import 'services/api_service.dart';
import 'data/mock_data.dart';

void main() {
  runApp(const WormtekaApp());
}

class WormtekaApp extends StatelessWidget {
  const WormtekaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Вормтека',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const StartScreen(), // <-- Точка входа в приложение
    );
  }
}

// ==========================================
// ЭТОТ КЛАСС МЫ ДОБАВИЛИ НА 5 ШАГЕ
// ==========================================
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  bool _isLoading = true;
  bool _hasLibrary = false;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

    Future<void> _initApp() async {
    try {
      mockBooks = await ApiService.fetchBooks();
      mockAuthors = await ApiService.fetchAuthors();
      mockGenres = await ApiService.fetchGenres();
      mockLibraries = await ApiService.fetchLibraries();
      mockDonations = await ApiService.fetchDonations();
    } catch (e) {
      debugPrint('ОШИБКА ЗАГРУЗКИ: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        Future.delayed(Duration.zero, () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Ошибка подключения'),
              content: Text('Не удалось загрузить данные.\n\nОшибка: $e'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Закрыть'))
              ],
            ),
          );
        });
      }
      return; 
    }

    final libraryId = await PrefsService.getLibraryId();
    
    if (mounted) {
      setState(() {
        _hasLibrary = libraryId != null;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Пока грузятся данные из базы, показываем спиннер
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Загрузка данных из базы...'),
            ],
          ),
        ),
      );
    }

    // Если сервер не вернул библиотеки, значит он не запущен или произошла ошибка
    if (mockLibraries.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'Не удалось загрузить данные.\nУбедитесь, что Dart-сервер (API) запущен и подключен к PostgreSQL.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      );
    }

    // Если библиотека уже выбрана ранее — сразу в каталог
    if (_hasLibrary) {
      return const HomeScreen();
    }

    // Если библиотека не выбрана — показываем карту
    return LibraryPickerScreen(
      onLibrarySelected: () {
        setState(() {
          _hasLibrary = true;
        });
      },
    );
  }
}