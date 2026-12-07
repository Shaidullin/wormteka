import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PrefsService {
  static const _keyLibraryId = 'selected_library_id';
  static const _keyLibraryName = 'selected_library_name';
  static const _keyUserId = 'current_user_id';
  
  // --- УПРАВЛЕНИЕ СЕССИЕЙ ---
  static Future<void> saveLibrary(String id, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLibraryId, id);
    await prefs.setString(_keyLibraryName, name);
  }

  static Future<String?> getLibraryId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLibraryId);
  }

  static Future<String?> getLibraryName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLibraryName);
  }

  static Future<void> saveUserId(String? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove(_keyUserId);
    } else {
      await prefs.setString(_keyUserId, id);
    }
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  // --- АВТОРИЗАЦИЯ И РЕГИСТРАЦИЯ ---

  // Тестовый аккаунт (по умолчанию в системе)
  static final Map<String, String> _testUser = {
    'id': 'test_user_001',
    'name': 'Рафкат',
    'email': 'Infinityu39@mail.ru',
    'password': '123321',
  };

  // Получить всех пользователей из памяти
  static Future<List<Map<String, dynamic>>> _getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList('registered_users') ?? [];
    return usersJson.map((u) => jsonDecode(u) as Map<String, dynamic>).toList();
  }

  // Вход
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    // 1. Проверяем тестовый аккаунт
    if (email == _testUser['email'] && password == _testUser['password']) {
      await saveUserId(_testUser['id']);
      return _testUser;
    }

    // 2. Ищем среди зарегистрированных
    final users = await _getAllUsers();
    try {
      final user = users.firstWhere(
        (u) => u['email'].toString().toLowerCase() == email.toLowerCase() && u['password'] == password,
      );
      await saveUserId(user['id']);
      return user;
    } catch (e) {
      return null; // Не найден или неверный пароль
    }
  }

  // Регистрация
  static Future<bool> register(String name, String email, String password) async {
    final users = await _getAllUsers();
    
    // Проверка, что такой email уже не занят (включая тестовый)
    if (email.toLowerCase() == _testUser['email']!.toLowerCase() || 
        users.any((u) => u['email'].toString().toLowerCase() == email.toLowerCase())) {
      return false; 
    }

    final newUser = {
      'id': 'user_${DateTime.now().millisecondsSinceEpoch}',
      'name': name,
      'email': email,
      'password': password,
    };

    users.add(newUser);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('registered_users', users.map((u) => jsonEncode(u)).toList());
    
    // Автоматически входим после регистрации
    await saveUserId(newUser['id']);
    return true;
  }

  // Получить данные текущего пользователя (для отображения имени)
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final id = await getUserId();
    if (id == null) return null;
    
    if (id == _testUser['id']) return _testUser;
    
    final users = await _getAllUsers();
    try {
      return users.firstWhere((u) => u['id'] == id);
    } catch (e) {
      return null;
    }
  }

  // --- РАБОТА СО СПИСКАМИ (Закладки, брони и т.д.) ---
  static Future<List<String>> _getStringList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }

  static Future<void> _addToStringList(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await _getStringList(key);
    if (!list.contains(value)) {
      list.add(value);
      await prefs.setStringList(key, list);
    }
  }

  static Future<void> _removeFromStringList(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await _getStringList(key);
    list.remove(value);
    await prefs.setStringList(key, list);
  }

  static Future<List<String>> getBookedBooks() => _getStringList('booked_books');
  static Future<void> toggleBookedBook(String bookId, bool isBooked) async {
    if (isBooked) {
      await _removeFromStringList('booked_books', bookId);
    } else {
      await _addToStringList('booked_books', bookId);
    }
  }

  static Future<List<String>> getFavoriteAuthors() => _getStringList('fav_authors');
  static Future<void> toggleFavoriteAuthor(String authorId, bool isFav) async {
    if (isFav) {
      await _removeFromStringList('fav_authors', authorId);
    } else {
      await _addToStringList('fav_authors', authorId);
    }
  }

  static Future<List<String>> getFavoriteGenres() => _getStringList('fav_genres');
  static Future<void> toggleFavoriteGenre(String genreId, bool isFav) async {
    if (isFav) {
      await _removeFromStringList('fav_genres', genreId);
    } else {
      await _addToStringList('fav_genres', genreId);
    }
  }

    static const _keyUserName = 'current_user_name';

  static Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }
}