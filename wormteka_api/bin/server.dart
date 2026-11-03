import 'dart:convert';
import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:postgres/postgres.dart';

void main() async {
  final conn = await Connection.open(
    Endpoint(
      host: 'localhost',
      database: 'wormteka', // ВАШЕ НАЗВАНИЕ БАЗЫ
      username: 'postgres',
      password: '2476', // ВАШ ПАРОЛЬ
    ),
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );

  final router = Router();

  // 1. ПОЛУЧИТЬ ВСЕ КНИГИ
  router.get('/books', (Request request) async {
    try {
      final result = await conn.execute('''
        SELECT b.book_id, b.title, b.info_short, b.cover_url, b.author_id,
               a.name as author_name,
               COALESCE(json_agg(g.genre_id) FILTER (WHERE g.genre_id IS NOT NULL), '[]') as genre_ids
        FROM books b
        LEFT JOIN authors a ON b.author_id = a.author_id
        LEFT JOIN book_genres bg ON b.book_id = bg.book_id
        LEFT JOIN genres g ON bg.genre_id = g.genre_id
        GROUP BY b.book_id, a.name
      ''');
      
      final books = result.map((row) {
        final map = row.toColumnMap();
        return {
          'id': map['book_id'].toString(),
          'title': map['title'],
          'authorId': map['author_id'].toString(),
          'authorName': map['author_name'],
          'description': map['info_short'] ?? '',
          'coverColor': '0xFFCCCCCC', // В базе нет цвета, ставим серый по умолчанию
          'coverUrl': map['cover_url'] ?? '',
          'genreIds': (map['genre_ids'] as List).map((e) => e.toString()).toList(),
        };
      }).toList();
      
      return Response.ok(jsonEncode(books), headers: {'Content-Type': 'application/json'});
    } catch (e) {
      print('ОШИБКА /books: $e');
      return Response.internalServerError(body: 'Error: $e');
    }
  });

  // 2. ПОЛУЧИТЬ ВСЕХ АВТОРОВ
    router.get('/authors', (Request request) async {
    try {
      final result = await conn.execute('SELECT * FROM authors');
      final authors = result.map((row) {
        final map = row.toColumnMap();
        // Превращаем null в пустую строку для безопасности
        String photoUrl = map['photo_url'] != null ? map['photo_url'].toString().trim() : '';
        
        return {
          'id': map['author_id'].toString(),
          'name': map['name'],
          'bio': map['bio_short'] ?? '',
          'avatarUrl': photoUrl, // Отдаем чистую строку или пустоту
        };
      }).toList();
      return Response.ok(jsonEncode(authors), headers: {'Content-Type': 'application/json'});
    } catch (e) {
      print('ОШИБКА /authors: $e');
      return Response.internalServerError(body: 'Error: $e');
    }
  });

  // 3. ПОЛУЧИТЬ ВСЕ ЖАНРЫ
  router.get('/genres', (Request request) async {
    try {
      final result = await conn.execute('SELECT * FROM genres');
      final genres = result.map((row) {
        final map = row.toColumnMap();
        return {
          'id': map['genre_id'].toString(),
          'name': map['name'],
        };
      }).toList();
      return Response.ok(jsonEncode(genres), headers: {'Content-Type': 'application/json'});
    } catch (e) {
      print('ОШИБКА /genres: $e');
      return Response.internalServerError(body: 'Error: $e');
    }
  });

  // 4. ПОЛУЧИТЬ БИБЛИОТЕКИ
  router.get('/libraries', (Request request) async {
    try {
      final result = await conn.execute('''
        SELECT l.library_id, l.name, l.lat, l.lng,
               COALESCE(json_agg(li.book_id) FILTER (WHERE li.book_id IS NOT NULL), '[]') as available_books
        FROM libraries l
        LEFT JOIN library_inventory li ON l.library_id = li.library_id
        GROUP BY l.library_id, l.name, l.lat, l.lng
      ''');
      
      final libs = result.map((row) {
        final map = row.toColumnMap();
        return {
          'id': map['library_id'].toString(), 
          'name': map['name'],
          'lat': double.parse(map['lat'].toString()), 
          'lng': double.parse(map['lng'].toString()),
          'availableBookIds': (map['available_books'] as List).map((e) => e.toString()).toList(),
        };
      }).toList();
      
      return Response.ok(jsonEncode(libs), headers: {'Content-Type': 'application/json'});
    } catch (e) {
      print('ОШИБКА /libraries: $e');
      return Response.internalServerError(body: 'Error: $e');
    }
  });

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsMiddleware())
      .addHandler(router.call);

  final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, 8080);
  print('Сервер запущен на порту ${server.port}');
}

Middleware corsMiddleware() {
  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') return Response.ok('', headers: _corsHeaders);
      final response = await innerHandler(request);
      return response.change(headers: _corsHeaders);
    };
  };
}

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
};