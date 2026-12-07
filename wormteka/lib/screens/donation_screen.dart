import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../widgets/library_selector_button.dart';
import'/widgets/app_logo.dart';

class DonationScreen extends StatefulWidget {
  const DonationScreen({super.key});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  String? _selectedLibraryId;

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
          // Выбор библиотеки
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Выберите библиотеку',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.local_library, color: const Color(0xFF2E7D32)),
              ),
              value: _selectedLibraryId,
              items: mockLibraries.map((lib) {
                return DropdownMenuItem(
                  value: lib.id,
                  child: Text(lib.name, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedLibraryId = val);
              },
            ),
          ),

          // Список книг
          Expanded(
            child: _selectedLibraryId == null
                ? const Center(child: Text('Выберите библиотеку из списка', style: TextStyle(color: Colors.grey)))
                : _buildDonationList(_selectedLibraryId!),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationList(String libId) {
    final library = mockLibraries.firstWhere((l) => l.id == libId);
    
    if (!library.acceptsDonations) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block, size: 60, color: Colors.red.shade300),
            const SizedBox(height: 16),
            const Text(
              'Эта библиотека временно не принимает книги',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final requests = mockDonations.where((d) => d.libraryId == libId).toList();

    if (requests.isEmpty) {
      return const Center(child: Text('В данный момент этой библиотеке ничего не нужно', style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: requests.length,
      itemBuilder: (context, i) {
        final req = requests[i];
        
        final book = mockBooks.firstWhere(
          (b) => b.id == req.bookId, 
          orElse: () => Book(id: '', title: '', authorId: '', genreIds: [], description: '', coverColor: '0xFFCCCCCC', coverUrl: '')
        );
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: Container(
              width: 50,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.green.shade800,
                borderRadius: BorderRadius.circular(4),
              ),
              child: book.coverUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.asset(
                        book.coverUrl.startsWith('assets/') ? book.coverUrl : 'assets/${book.coverUrl}',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.menu_book, color: const Color(0xFF2E7D32)),
                      ),
                    )
                  : const Icon(Icons.menu_book, color: const Color(0xFF2E7D32)),
            ),
            title: Text(req.bookTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Text(req.authorName, style: const TextStyle(color: Colors.grey)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade800,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Спасибо! Вы записались на сдачу книги "${req.bookTitle}"')),
                );
              },
              child: const Text('Сдать'),
            ),
          ),
        );
      },
    );
  }
}