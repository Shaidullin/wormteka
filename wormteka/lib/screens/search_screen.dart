import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import 'book_detail_screen.dart';
import 'author_detail_screen.dart';
import 'genre_screen.dart';
import '../widgets/library_selector_button.dart';
import'/widgets/app_logo.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
            appBar: AppBar(
        title: const AppLogo(height: 35),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        actions: const [LibrarySelectorButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Книга, автор или жанр...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_query.isEmpty) return const Center(child: Text('Начните вводить текст...', style: TextStyle(color: Colors.grey)));

    final matchedBooks = mockBooks.where((b) => b.title.toLowerCase().contains(_query)).toList();
    final matchedAuthors = mockAuthors.where((a) => a.name.toLowerCase().contains(_query)).toList();
    final matchedGenres = mockGenres.where((g) => g.name.toLowerCase().contains(_query)).toList();

    if (matchedBooks.isEmpty && matchedAuthors.isEmpty && matchedGenres.isEmpty) {
      return const Center(child: Text('Ничего не найдено'));
    }

    return ListView(
      children: [
        if (matchedBooks.isNotEmpty) _buildSectionTitle('Книги'),
        ...matchedBooks.map((book) => ListTile(
          leading: const Icon(Icons.menu_book, color: const Color(0xFF2E7D32)),
          title: Text(book.title),
          subtitle: Text(getAuthorName(book.authorId)),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: book.id))),
        )),
        
        if (matchedAuthors.isNotEmpty) _buildSectionTitle('Авторы'),
        ...matchedAuthors.map((author) => ListTile(
          leading: const Icon(Icons.person, color: Colors.blue),
          title: Text(author.name),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AuthorDetailScreen(authorId: author.id))),
        )),

        if (matchedGenres.isNotEmpty) _buildSectionTitle('Жанры'),
        ...matchedGenres.map((genre) => ListTile(
          leading: const Icon(Icons.category, color: Colors.orange),
          title: Text(genre.name),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GenreScreen(genreId: genre.id))),
        )),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 16, bottom: 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey)),
    );
  }
}