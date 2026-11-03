import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../services/prefs_service.dart';
import 'book_detail_screen.dart';

class GenreScreen extends StatefulWidget {
  final String genreId;
  const GenreScreen({super.key, required this.genreId});

  @override
  State<GenreScreen> createState() => _GenreScreenState();
}

class _GenreScreenState extends State<GenreScreen> {
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _checkFav();
  }

  Future<void> _checkFav() async {
    final favs = await PrefsService.getFavoriteGenres();
    if (mounted) {
      setState(() => _isFav = favs.contains(widget.genreId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final genre = mockGenres.firstWhere((g) => g.id == widget.genreId);
    final genreBooks = mockBooks.where((b) => b.genreIds.contains(widget.genreId)).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Жанр: ${genre.name}'), backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(genre.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            FutureBuilder<String?>(
              future: PrefsService.getUserId(),
              builder: (context, snapshot) {
                if (snapshot.data == null) return const SizedBox.shrink();
                return SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await PrefsService.toggleFavoriteGenre(genre.id, _isFav);
                      setState(() => _isFav = !_isFav);
                      if (mounted) {
                        // ВОТ ЗДЕСЬ ПОЯВИТСЯ УВЕДОМЛЕНИЕ
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(_isFav ? 'Жанр ${genre.name} добавлен в любимые!' : 'Жанр удален из любимых')),
                        );
                      }
                    },
                    icon: Icon(_isFav ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                    label: Text(_isFav ? 'В любимых жанрах' : 'В любимые жанры'),
                  ),
                );
              },
            ),
            const Divider(height: 40),
            Text('Книги (${genreBooks.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: genreBooks.length,
                itemBuilder: (context, i) {
                  final book = genreBooks[i];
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
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: book.id))),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}