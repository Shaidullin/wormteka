import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/mock_data.dart'; // Наши модели (Book, Author, Library, Genre)

class ApiService {
  // Если запускаете на телефоне, замените localhost на IP вашего ПК (например, 192.168.1.5)
  static const String baseUrl = 'http://10.65.128.149:8080';

  static Future<List<Book>> fetchBooks() async {
    final response = await http.get(Uri.parse('$baseUrl/books'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Book(
        id: json['id'],
        title: json['title'],
        authorId: json['authorId'],
        genreIds: List<String>.from(json['genreIds']),
        description: json['description'] ?? '',
        coverColor: json['coverColor'] ?? '0xFFCCCCCC',
        coverUrl: json['coverUrl'] ?? '',
      )).toList();
    } else {
      throw Exception('Ошибка загрузки книг');
    }
  }

    static Future<List<Author>> fetchAuthors() async {
    final response = await http.get(Uri.parse('$baseUrl/authors'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) {
        // Проверяем, что photo_url не null и не пустой
        final rawPhoto = json['avatarUrl']?.toString() ?? '';
        
        return Author(
          id: json['id'].toString(),
          name: json['name'],
          bio: json['bio'] ?? '',
          // Если путь есть, добавляем 'assets/'
          avatarUrl: rawPhoto.isNotEmpty 
    ? (rawPhoto.startsWith('assets/') ? rawPhoto : 'assets/$rawPhoto') 
    : '',
        );
      }).toList();
    } else {
      throw Exception('Ошибка загрузки авторов: ${response.body}');
    }
  }

  static Future<List<Genre>> fetchGenres() async {
    final response = await http.get(Uri.parse('$baseUrl/genres'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Genre(
        id: json['id'],
        name: json['name'],
      )).toList();
    } else {
      throw Exception('Ошибка загрузки жанров');
    }
  }

    static Future<List<Library>> fetchLibraries() async {
    final response = await http.get(Uri.parse('$baseUrl/libraries'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) {
        // Безопасно преобразуем список чисел из базы в список строк для Flutter
        final rawIds = json['availableBookIds'] as List;
        final List<String> bookIds = rawIds.map((id) => id.toString()).toList();

        return Library(
          id: json['id'].toString(), 
          name: json['name'],
          availableBookIds: bookIds, // Передаем исправленный список
          lat: (json['lat'] as num).toDouble(), 
          lng: (json['lng'] as num).toDouble(),
        );
      }).toList();
    } else {
      throw Exception('Ошибка загрузки библиотек: ${response.body}');
    }
  }
}