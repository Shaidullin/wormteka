import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../services/prefs_service.dart';
import 'author_detail_screen.dart';
import 'genre_screen.dart';

class BookDetailScreen extends StatefulWidget {
  final String bookId;
  const BookDetailScreen({super.key, required this.bookId});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  String _currentLibraryId = '';

  @override
  void initState() {
    super.initState();
    _loadLibrary();
  }

  Future<void> _loadLibrary() async {
    final libId = await PrefsService.getLibraryId();
    if (mounted) {
      setState(() {
        _currentLibraryId = libId ?? (mockLibraries.isNotEmpty ? mockLibraries.first.id : '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = mockBooks.firstWhere((b) => b.id == widget.bookId);
    final author = getAuthor(book.authorId);

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
        backgroundColor: Color(int.tryParse(book.coverColor) ?? 0xFFCCCCCC),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 150, height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 5))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: book.coverUrl.isNotEmpty
                        ? Image.asset(
                            book.coverUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: Color(int.tryParse(book.coverColor) ?? 0xFFCCCCCC),
                              child: const Center(child: Icon(Icons.menu_book, color: Colors.white, size: 50)),
                            ),
                          )
                        : Container(
                            color: Color(int.tryParse(book.coverColor) ?? 0xFFCCCCCC),
                            child: const Center(child: Icon(Icons.menu_book, color: Colors.white, size: 50)),
                          ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AuthorDetailScreen(authorId: author.id))),
                        child: Text('Автор: ${author.name}', style: const TextStyle(fontSize: 16, color: const Color(0xFF2E7D32), fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: book.genreIds.map((gId) {
                          final genre = mockGenres.firstWhere((g) => g.id == gId, orElse: () => Genre(id: '', name: 'Неизвестно'));
                          return ActionChip(
                            label: Text(genre.name),
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GenreScreen(genreId: genre.id))),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const Divider(height: 40),

            const Text('О книге', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(book.description, style: const TextStyle(fontSize: 15, height: 1.5)),

            const SizedBox(height: 32),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      FutureBuilder<String?>(
                        future: PrefsService.getUserId(),
                        builder: (context, userSnap) {
                          if (userSnap.data == null) {
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(12)),
                              child: const Text('Войдите в профиль, чтобы бронировать книги', textAlign: TextAlign.center),
                            );
                          }

                          final isAvailable = isBookAvailableInLibrary(_currentLibraryId, book.id);

                          if (!isAvailable) {
                            return Container(
                              width: double.infinity,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: Text(
                                  'Нет в наличии в текущей библиотеке',
                                  style: TextStyle(color: Colors.black54, fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          }

                          return FutureBuilder<List<String>>(
                            future: PrefsService.getBookedBooks(),
                            builder: (context, bookSnap) {
                              final isBooked = bookSnap.data?.contains(book.id) ?? false;
                              return SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isBooked ? Colors.grey : Colors.green.shade800,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                                  ),
                                  onPressed: () async {
                                    await PrefsService.toggleBookedBook(book.id, isBooked);
                                    (context as Element).markNeedsBuild();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(isBooked ? 'Бронь отменена' : 'Книга забронирована!'))
                                    );
                                  },
                                  icon: Icon(isBooked ? Icons.check : Icons.book),
                                  label: Text(isBooked ? 'Забронировано' : 'Забронировать', style: const TextStyle(fontSize: 16)),
                                ),
                              );
                            }
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green.shade800,
                            side: BorderSide(color: Colors.green.shade800, width: 2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('У спонсоров пока нет предложений по этой книге'),
                                backgroundColor: Colors.orange,
                              )
                            );
                          },
                          icon: const Icon(Icons.shopping_cart),
                          label: const Text('Купить у партнёров', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),

                      const SizedBox(height: 24),
                      
                      const Text('Доступно у партнёров:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildPartnerLogo(Icons.movie, 'Кинопоиск', Colors.orange),
                          const SizedBox(width: 20),
                          _buildPartnerLogo(Icons.headphones, 'ЛитРес', Colors.blue),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 24),

                Expanded(
                  flex: 3,
                  child: Container(
                    height: 230,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ListView.separated(
                      itemCount: mockLibraries.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final lib = mockLibraries[index];
                        final hasBook = lib.availableBookIds.contains(book.id);
                        final isCurrent = lib.id == _currentLibraryId; 

                        return ListTile(
                          dense: true,
                          selected: isCurrent, 
                          selectedTileColor: const Color(0xFF2E7D32).withOpacity(0.1), 
                          leading: Icon(
                            hasBook ? Icons.check_circle : Icons.cancel,
                            color: hasBook ? Colors.green : Colors.red.shade400,
                          ),
                          title: Text(
                            lib.name,
                            style: TextStyle(
                              fontSize: 13, 
                              fontWeight: hasBook ? FontWeight.bold : FontWeight.normal,
                              color: isCurrent ? Colors.deepPurple : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            hasBook ? 'В наличии' : 'Нет в наличии',
                            style: TextStyle(color: hasBook ? Colors.green : Colors.grey, fontSize: 11),
                          ),
                          trailing: isCurrent 
                              ? const Icon(Icons.check, color: Colors.deepPurple, size: 20) 
                              : null,
                          onTap: () async {
                            if (isCurrent) return;
                            
                            await PrefsService.saveLibrary(lib.id, lib.name);
                            setState(() {
                              _currentLibraryId = lib.id;
                            });
                            
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Выбрана библиотека: ${lib.name}'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerLogo(IconData icon, String name, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.5), width: 2),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 4),
        Text(name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }
}