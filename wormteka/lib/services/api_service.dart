import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/mock_data.dart';

class ApiService {
  // ВАЖНО: заменить на IP или CloudPub (если нужен общий доступ а не локальный)
  static const String baseUrl = 'http://localhost:8080';

  static Future<Map<String, dynamic>?> loginApi(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(jsonDecode(response.body)['error'] ?? 'Ошибка входа');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  static Future<void> registerApi(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      if (response.statusCode != 200) {
        throw Exception(jsonDecode(response.body)['error'] ?? 'Ошибка регистрации');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  static Future<List<Book>> fetchBooks() async {
    final response = await http.get(Uri.parse('$baseUrl/books'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) {
        final rawCover = json['coverUrl']?.toString() ?? '';
        final finalCover = rawCover.isNotEmpty 
            ? (rawCover.startsWith('assets/') ? rawCover : 'assets/$rawCover') 
            : '';

        return Book(
          id: json['id'].toString(),
          title: json['title'],
          authorId: json['authorId'].toString(),
          genreIds: List<String>.from(json['genreIds']),
          description: json['description'] ?? '',
          coverColor: json['coverColor'] ?? '0xFFCCCCCC',
          coverUrl: finalCover,
        );
      }).toList();
    } else {
      throw Exception('Ошибка загрузки книг: ${response.body}');
    }
  }

  static Future<List<Author>> fetchAuthors() async {
    final response = await http.get(Uri.parse('$baseUrl/authors'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) {
        final rawPhoto = json['avatarUrl']?.toString() ?? '';
        final finalPhoto = rawPhoto.isNotEmpty 
            ? (rawPhoto.startsWith('assets/') ? rawPhoto : 'assets/$rawPhoto') 
            : '';

        return Author(
          id: json['id'].toString(),
          name: json['name'],
          bio: json['bio'] ?? '',
          avatarUrl: finalPhoto,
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
        id: json['id'].toString(),
        name: json['name'],
      )).toList();
    } else {
      throw Exception('Ошибка загрузки жанров: ${response.body}');
    }
  }

  static Future<List<Library>> fetchLibraries() async {
    final response = await http.get(Uri.parse('$baseUrl/libraries'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) {
        final rawIds = json['availableBookIds'] as List;
        final List<String> bookIds = rawIds.map((id) => id.toString()).toList();

        return Library(
          id: json['id'].toString(),
          name: json['name'],
          availableBookIds: bookIds,
          lat: (json['lat'] as num).toDouble(),
          lng: (json['lng'] as num).toDouble(),
          acceptsDonations: json['acceptsDonations'] ?? true,
        );
      }).toList();
    } else {
      throw Exception('Ошибка загрузки библиотек: ${response.body}');
    }
  }

  static Future<List<DonationRequest>> fetchDonations() async {
    final response = await http.get(Uri.parse('$baseUrl/donations'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DonationRequest(
        id: json['id'].toString(),
        libraryId: json['libraryId'].toString(),
        libraryName: json['libraryName'],
        acceptsDonations: json['acceptsDonations'] ?? true,
        bookId: json['bookId'].toString(),
        bookTitle: json['bookTitle'],
        authorName: json['authorName'] ?? 'Автор не указан',
      )).toList();
    } else {
      throw Exception('Ошибка загрузки заявок: ${response.body}');
    }
  }
}