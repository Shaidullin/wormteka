import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../services/prefs_service.dart';
import 'book_detail_screen.dart';
import 'author_detail_screen.dart';
import '../widgets/library_selector_button.dart';
import'/widgets/app_logo.dart';
import 'package:flutter/gestures.dart';

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _libraryId = 'lib1';
  List<Book> _recommendedBooks = [];

  @override
  void initState() {
    super.initState();
    _loadLibrary();
  }
  
    @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadLibrary();
  }

  Future<void> _loadLibrary() async {
    final libId = await PrefsService.getLibraryId();
    if (mounted) {
      setState(() {
        _libraryId = libId ?? 'lib1';
        _recommendedBooks = getAvailableBooks(_libraryId);
      });
    }
  }

  void refresh() => _loadLibrary();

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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Рекомендованные книги'),
            _booksList(),
            _sectionTitle('Авторы'),
            _authorsList(),
            _sectionTitle('Партнёры'),
            _partnersList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 24, bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    );
  }

    Widget _booksList() {
    if (_recommendedBooks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('В этой библиотеке пока нет рекомендованных книг'),
      );
    }

        return SizedBox(
      height: 280, 
      child: ScrollConfiguration(
        behavior: MyCustomScrollBehavior(),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), 
          itemCount: _recommendedBooks.length,
          itemBuilder: (context, i) {
            final book = _recommendedBooks[i];
            return HoverBookCard(
              book: book,
              onTap: () async {
                await Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: book.id)),
                );
                _loadLibrary();
              },
            );
          },
        ),
      ),
    );
  }

    Widget _authorsList() {
        return SizedBox(
      height: 130, 
      child: ScrollConfiguration( 
        behavior: MyCustomScrollBehavior(),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          itemCount: mockAuthors.length,
          itemBuilder: (context, i) {
            final author = mockAuthors[i];
            return HoverAuthorCard(
              author: author,
              onTap: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => AuthorDetailScreen(authorId: author.id)),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _partnersList() {
    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _partnerCard(Icons.movie, 'Кинопоиск', Colors.orange),
          _partnerCard(Icons.music_note, 'Яндекс Музыка', Colors.yellow.shade700),
          _partnerCard(Icons.headphones, 'ЛитРес', Colors.blue),
        ],
      ),
    );
  }

  Widget _partnerCard(IconData icon, String title, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class HoverBookCard extends StatefulWidget {
  final Book book;
  final VoidCallback onTap;

  const HoverBookCard({super.key, required this.book, required this.onTap});

  @override
  State<HoverBookCard> createState() => _HoverBookCardState();
}

class _HoverBookCardState extends State<HoverBookCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: Container(
            width: 130,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 130, 
                  height: 190, 
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: _isHovered ? const Color(0xFF2E7D32).withOpacity(0.4) : Colors.black26,
                          blurRadius: _isHovered ? 15 : 5,
                          offset: Offset(0, _isHovered ? 8 : 4),
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: widget.book.coverUrl.isNotEmpty
                          ? Image.asset(
                              widget.book.coverUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => _buildFallbackCover(),
                            )
                          : _buildFallbackCover(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.book.title, 
                  maxLines: 2, 
                  overflow: TextOverflow.ellipsis, 
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _isHovered ? const Color(0xFF2E7D32) : Colors.black,
                  ),
                ),
                Text(
                  getAuthorName(widget.book.authorId), 
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackCover() {
    return Container(
      color: const Color(0xFFCCCCCC), // Серый фон для заглушки
      child: const Center(
        child: Icon(Icons.menu_book, color: Colors.white, size: 40),
      ),
    );
  }
}

class HoverAuthorCard extends StatefulWidget {
  final Author author;
  final VoidCallback onTap;

  const HoverAuthorCard({super.key, required this.author, required this.onTap});

  @override
  State<HoverAuthorCard> createState() => _HoverAuthorCardState();
}

class _HoverAuthorCardState extends State<HoverAuthorCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 90,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _isHovered ? const Color(0xFF2E7D32).withOpacity(0.4) : Colors.transparent,
                      blurRadius: 15,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.green.shade100,
                  child: ClipOval(
                                        child: widget.author.avatarUrl.isNotEmpty
                        ? Image.asset(
                            widget.author.avatarUrl,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(),
                          )
                        : _buildFallbackAvatar(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.author.name, 
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10, 
                  fontWeight: _isHovered ? FontWeight.bold : FontWeight.w500,
                  color: _isHovered ? const Color(0xFF2E7D32) : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackAvatar() {
    return Center(
      child: Text(
        widget.author.name.isNotEmpty ? widget.author.name[0] : '?', 
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF2E7D32))
      ),
    );
  }
}