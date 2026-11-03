import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../services/prefs_service.dart';
import 'book_detail_screen.dart';
import 'genre_screen.dart';
import 'author_detail_screen.dart';

class ListsScreen extends StatelessWidget {
  final String title;
  final String type;

  const ListsScreen({super.key, required this.title, required this.type});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: _getData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
            return Center(
              child: Text(
                'Список пуст',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 18),
              ),
            );
          }

          final items = snapshot.data as List;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];

              if (type == 'booked') {
                final book = item as Book;
                return Card(
                  child: ListTile(
                    leading: ClipRRect(
  borderRadius: BorderRadius.circular(4),
  child: Image.asset( // <--- ИЗМЕНИЛИ ЗДЕСЬ
    book.coverUrl, 
    width: 40, 
    height: 60, 
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => Container(width: 40, height: 60, color: Color(int.parse(book.coverColor))),
  ),
),
                    title: Text(book.title),
                    subtitle: Text(getAuthorName(book.authorId)),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetailScreen(bookId: book.id),
                      ),
                    ),
                  ),
                );
              } else if (type == 'authors') {
                final author = item as Author;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
  backgroundColor: Colors.deepPurple.shade100,
  child: ClipOval(
    child: Image.asset(
      author.avatarUrl,
      width: 40,
      height: 40,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Center(child: Text(author.name[0], style: const TextStyle(color: Colors.deepPurple))),
    ),
  ),
),
title: Text(author.name), // <--- ВОТ ЭТА СТРОКА ДОЛЖНА БЫТЬ ЗДЕСЬ!
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AuthorDetailScreen(authorId: author.id),
                      ),
                    ),
                  ),
                );
              } else {
                final genre = item as Genre;
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.category, color: Colors.orange),
                    title: Text(genre.name),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GenreScreen(genreId: genre.id),
                      ),
                    ),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }

  Future<List> _getData() async {
    if (type == 'booked') {
      final ids = await PrefsService.getBookedBooks();
      return mockBooks.where((b) => ids.contains(b.id)).toList();
    } else if (type == 'authors') {
      final ids = await PrefsService.getFavoriteAuthors();
      return mockAuthors.where((a) => ids.contains(a.id)).toList();
    } else {
      final ids = await PrefsService.getFavoriteGenres();
      return mockGenres.where((g) => ids.contains(g.id)).toList();
    }
  }
}