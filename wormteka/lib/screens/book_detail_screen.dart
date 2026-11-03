import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../services/prefs_service.dart';
import 'author_detail_screen.dart';
import 'genre_screen.dart';

class BookDetailScreen extends StatelessWidget {
  final String bookId;
  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final book = mockBooks.firstWhere((b) => b.id == bookId);
    final author = getAuthor(book.authorId);

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
        backgroundColor: Color(int.parse(book.coverColor)),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
  child: Center(
  child: Container(
    width: 160, height: 240,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 5))],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset( // <--- ИЗМЕНИЛИ ЗДЕСЬ
        book.coverUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Color(int.parse(book.coverColor)),
            child: Center(child: Text(book.title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          );
        },
      ),
    ),
  ),
),
),
            const SizedBox(height: 24),
            Text(book.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AuthorDetailScreen(authorId: author.id))),
              child: Text('Автор: ${author.name}', style: const TextStyle(fontSize: 16, color: Colors.deepPurple, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: book.genreIds.map((gId) {
                final genre = mockGenres.firstWhere((g) => g.id == gId);
                return ActionChip(
                  label: Text(genre.name),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GenreScreen(genreId: genre.id))),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('О книге', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(book.description, style: const TextStyle(fontSize: 15, height: 1.5)),
            const SizedBox(height: 32),
                        // ... (выше идет описание книги и теги)
            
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

                return FutureBuilder<String?>(
                  future: PrefsService.getLibraryId(),
                  builder: (context, libSnap) {
                    final libId = libSnap.data ?? 'lib1';
                    final isAvailable = isBookAvailableInLibrary(libId, book.id);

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
                            'Нет в наличии в этой библиотеке',
                            style: TextStyle(color: Colors.black54, fontSize: 16, fontWeight: FontWeight.bold),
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
                              backgroundColor: isBooked ? Colors.grey : Colors.deepPurple,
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
                            label: Text(isBooked ? 'Забронировано' : 'Забронировать в библиотеке', style: const TextStyle(fontSize: 16)),
                          ),
                        );
                      }
                    );
                  }
                );
              },
            ),

            // =========================================================
            // НОВЫЙ БЛОК С КНОПКОЙ ПОКУПКИ У ПАРТНЕРОВ
            // =========================================================
            const SizedBox(height: 12), // Отступ от верхней кнопки
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.deepPurple,
                  side: const BorderSide(color: Colors.deepPurple, width: 2),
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

            // =========================================================
            // БЛОК С ЛОГОТИПАМИ ПАРТНЕРОВ
            // =========================================================
                        // =========================================================
            // БЛОК С ЛОГОТИПАМИ ПАРТНЕРОВ
            // =========================================================
            const SizedBox(height: 16), // Уменьшили отступ сверху
            const Text('Доступно у партнёров:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8), // Уменьшили отступ снизу
            
            // Убрали Яндекс Музыку, оставили только двоих
            Row(
              mainAxisAlignment: MainAxisAlignment.center, // Выровняли по центру
              children: [
                _buildPartnerLogo(Icons.movie, 'Кинопоиск', Colors.orange),
                const SizedBox(width: 40), // Добавили отступ между логотипами
                _buildPartnerLogo(Icons.headphones, 'ЛитРес', Colors.blue),
              ],
            ),
            const SizedBox(height: 16), // Уменьшили отступ в самом низу
          ],
        ),
      ),
    );
  }

  // Вспомогательный виджет для логотипов партнеров (оставили без изменений)
  Widget _buildPartnerLogo(IconData icon, String name, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.5), width: 2),
          ),
          child: Icon(icon, color: color, size: 30),
        ),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}