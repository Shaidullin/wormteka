import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../services/prefs_service.dart';
import 'book_detail_screen.dart';

class AuthorDetailScreen extends StatefulWidget {
  final String authorId;
  const AuthorDetailScreen({super.key, required this.authorId});

  @override
  State<AuthorDetailScreen> createState() => _AuthorDetailScreenState();
}

class _AuthorDetailScreenState extends State<AuthorDetailScreen> {
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _checkFav();
  }

  Future<void> _checkFav() async {
    final favs = await PrefsService.getFavoriteAuthors();
    if (mounted) {
      setState(() => _isFav = favs.contains(widget.authorId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final author = getAuthor(widget.authorId);
    final authorBooks = mockBooks.where((b) => b.authorId == widget.authorId).toList();

    return Scaffold(
      appBar: AppBar(title: Text(author.name), backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
  child: CircleAvatar(
    radius: 50,
    backgroundColor: Colors.deepPurple.shade100,
    child: ClipOval(
      child: Image.asset(
        author.avatarUrl,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Text(author.name[0], style: const TextStyle(fontSize: 40, color: Colors.deepPurple)),
          );
        },
      ),
    ),
  ),
),
            const SizedBox(height: 16),
            Center(child: Text(author.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            Center(child: Text(author.bio, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey))),
            const SizedBox(height: 24),
            FutureBuilder<String?>(
              future: PrefsService.getUserId(),
              builder: (context, snapshot) {
                if (snapshot.data == null) return const SizedBox.shrink();
                return SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await PrefsService.toggleFavoriteAuthor(author.id, _isFav);
                      setState(() => _isFav = !_isFav);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(_isFav ? '${author.name} добавлен в любимые!' : 'Автор удален из любимых')),
                        );
                      }
                    },
                    icon: Icon(_isFav ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                    label: Text(_isFav ? 'В любимых авторах' : 'В любимые авторы'),
                  ),
                );
              },
            ),
            const Divider(height: 40),
            const Text('Книги автора', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...authorBooks.map((book) => Card(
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
                subtitle: Text(book.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: book.id))),
              ),
            )),
          ],
        ),
      ),
    );
  }
}