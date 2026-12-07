import 'dart:convert';
import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:postgres/postgres.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

const _jwtSecret = 'wormteka_super_secret_key';

void main() async {
  print('--- СЕРВЕР ЗАПУСКАЕТСЯ ---');
  
  try {
    final conn = await Connection.open(
      Endpoint(
        host: 'localhost',
      database: 'wormteka',
      username: 'postgres',
      password: '2476',
      ),
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );
    print('--- БАЗА ДАННЫХ ПОДКЛЮЧЕНА ---');

    final router = Router();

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
            'coverColor': '0xFFCCCCCC',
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

    router.get('/authors', (Request request) async {
      try {
        final result = await conn.execute('SELECT * FROM authors');
        final authors = result.map((row) {
          final map = row.toColumnMap();
          return {
            'id': map['author_id'].toString(),
            'name': map['name'],
            'bio': map['bio_short'] ?? '',
            'avatarUrl': map['photo_url'] ?? '',
          };
        }).toList();
        return Response.ok(jsonEncode(authors), headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(body: 'Error: $e');
      }
    });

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
        return Response.internalServerError(body: 'Error: $e');
      }
    });

    router.get('/libraries', (Request request) async {
      try {
        final result = await conn.execute('''
          SELECT l.library_id, l.name, l.lat, l.lng, l.accepts_donations,
                 COALESCE(json_agg(li.book_id) FILTER (WHERE li.book_id IS NOT NULL), '[]') as available_books
          FROM libraries l
          LEFT JOIN library_inventory li ON l.library_id = li.library_id
          GROUP BY l.library_id, l.name, l.lat, l.lng, l.accepts_donations
        ''');
        
        final libs = result.map((row) {
          final map = row.toColumnMap();
          return {
            'id': map['library_id'].toString(), 
            'name': map['name'],
            'lat': double.parse(map['lat'].toString()), 
            'lng': double.parse(map['lng'].toString()),
            'acceptsDonations': map['accepts_donations'] ?? true,
            'availableBookIds': (map['available_books'] as List).map((e) => e.toString()).toList(),
          };
        }).toList();
        
        return Response.ok(jsonEncode(libs), headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(body: 'Error: $e');
      }
    });

    router.get('/donations', (Request request) async {
      try {
        final result = await conn.execute('''
          SELECT d.id, d.library_id, b.book_id, b.title as book_title, 
                 a.name as author_name, l.name as library_name, l.accepts_donations
          FROM donation_requests d
          JOIN books b ON d.book_id = b.book_id
          LEFT JOIN authors a ON b.author_id = a.author_id
          JOIN libraries l ON d.library_id = l.library_id
        ''');
        
        final requests = result.map((row) {
          final map = row.toColumnMap();
          return {
            'id': map['id'].toString(),
            'libraryId': map['library_id'].toString(),
            'libraryName': map['library_name'],
            'acceptsDonations': map['accepts_donations'] ?? true,
            'bookId': map['book_id'].toString(),
            'bookTitle': map['book_title'],
            'authorName': map['author_name'] ?? 'Автор не указан',
          };
        }).toList();
        
        return Response.ok(jsonEncode(requests), headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(body: 'Error: $e');
      }
    });

    router.post('/login', (Request request) async {
      try {
        final body = jsonDecode(await request.readAsString());
        final email = body['email'];
        final password = body['password'];

        if (email == null || password == null) {
          return Response(400, body: jsonEncode({'error': 'Введите email и пароль'}), headers: {'Content-Type': 'application/json'});
        }

        final result = await conn.execute(
          Sql.named('SELECT user_id, name, email FROM users WHERE email = @email AND password = @password'),
          parameters: {'email': email, 'password': password},
        );

        if (result.isEmpty) {
          return Response(401, body: jsonEncode({'error': 'Неверный email или пароль'}), headers: {'Content-Type': 'application/json'});
        }

        final user = result.first.toColumnMap();
        
        final jwt = JWT({'userId': user['user_id'], 'email': user['email']}, issuer: 'wormteka_api');
        final token = jwt.sign(SecretKey(_jwtSecret), expiresIn: Duration(hours: 24));

        return Response.ok(jsonEncode({
          'token': token, 
          'userId': user['user_id'].toString(),
          'name': user['name'],
          'message': 'Успешный вход'
        }), headers: {'Content-Type': 'application/json'});
        
      } catch (e) {
        print('ОШИБКА /login: $e');
        return Response.internalServerError(body: jsonEncode({'error': 'Ошибка сервера'}), headers: {'Content-Type': 'application/json'});
      }
    });

    router.post('/register', (Request request) async {
      try {
        final body = jsonDecode(await request.readAsString());
        final name = body['name'];
        final email = body['email'];
        final password = body['password'];

        if (name == null || email == null || password == null) {
          return Response(400, body: jsonEncode({'error': 'Все поля обязательны'}), headers: {'Content-Type': 'application/json'});
        }

        final existing = await conn.execute(
          Sql.named('SELECT user_id FROM users WHERE email = @email'),
          parameters: {'email': email},
        );
        if (existing.isNotEmpty) {
          return Response(400, body: jsonEncode({'error': 'Этот email уже занят'}), headers: {'Content-Type': 'application/json'});
        }

        final result = await conn.execute(
          Sql.named('INSERT INTO users (name, email, password) VALUES (@name, @email, @password) RETURNING user_id'),
          parameters: {'name': name, 'email': email, 'password': password},
        );

        final newUserId = result.first[0].toString();

        return Response.ok(jsonEncode({
          'userId': newUserId,
          'message': 'Регистрация успешна'
        }), headers: {'Content-Type': 'application/json'});
      } catch (e) {
        print('ОШИБКА /register: $e');
        return Response.internalServerError(body: jsonEncode({'error': 'Ошибка сервера: $e'}), headers: {'Content-Type': 'application/json'});
      }
    });

    router.get('/libraries/<id>/count', (Request request, String id) async {
      try {
        final result = await conn.execute(
          Sql.named('SELECT get_library_books_count(@lib_id) as count'),
          parameters: {'lib_id': int.parse(id)},
        );
        final count = result.first[0];
        return Response.ok(jsonEncode({'libraryId': id, 'bookCount': count}), headers: {'Content-Type': 'application/json'});
      } catch (e) {
        print('ОШИБКА ФУНКЦИИ: $e');
        return Response.internalServerError(body: jsonEncode({'error': 'Ошибка сервера'}), headers: {'Content-Type': 'application/json'});
      }
    });

    router.post('/donate', (Request request) async {
      try {
        final body = jsonDecode(await request.readAsString());
        final libId = body['libraryId'];
        final bookId = body['bookId'];

        if (libId == null || bookId == null) {
          return Response(400, body: jsonEncode({'error': 'Не переданы libraryId или bookId'}), headers: {'Content-Type': 'application/json'});
        }

        await conn.execute(
          Sql.named('CALL process_donation(@lib_id, @book_id)'),
          parameters: {'lib_id': libId, 'book_id': bookId},
        );

        return Response.ok(jsonEncode({'message': 'Книга успешно сдана!'}), headers: {'Content-Type': 'application/json'});
      } catch (e) {
        print('ОШИБКА ПРОЦЕДУРЫ: $e');
        return Response.internalServerError(body: jsonEncode({'error': 'Ошибка сервера'}), headers: {'Content-Type': 'application/json'});
      }
    });

    router.post('/test-booking', (Request request) async {
      try {
        final body = jsonDecode(await request.readAsString());
        final userId = body['userId'];
        final bookId = body['bookId'];
        final libId = body['libraryId'];

        await conn.execute(
          Sql.named('INSERT INTO bookings (user_id, book_id, library_id) VALUES (@u, @b, @l)'),
          parameters: {'u': userId, 'b': bookId, 'l': libId},
        );
        return Response.ok(jsonEncode({'message': 'Бронь успешна'}), headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}), headers: {'Content-Type': 'application/json'});
      }
    });

    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(corsMiddleware())
        .addHandler(router.call);

    final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, 8080);
    print('Сервер запущен на порту ${server.port}');
    
  } catch (e) {
    print('КРИТИЧЕСКАЯ ОШИБКА: $e');
  }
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