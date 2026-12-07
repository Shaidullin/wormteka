class Library {
  final String id;
  final String name;
  final List<String> availableBookIds;
  final double lat;
  final double lng;
  final bool acceptsDonations;

    Library({
    required this.id, 
    required this.name, 
    required this.availableBookIds,
    required this.lat,
    required this.lng,
    required this.acceptsDonations,
    });
}

List<Library> mockLibraries = [];

List<Book> getAvailableBooks(String libraryId) {
  final library = mockLibraries.firstWhere((lib) => lib.id == libraryId, orElse: () => mockLibraries.first);
  return mockBooks.where((book) => library.availableBookIds.contains(book.id)).toList();
}

bool isBookAvailableInLibrary(String libraryId, String bookId) {
  final library = mockLibraries.firstWhere((lib) => lib.id == libraryId, orElse: () => mockLibraries.first);
  return library.availableBookIds.contains(bookId);
}

class Author {
  final String id;
  final String name;
  final String bio;
  final String avatarUrl;
  
  Author({required this.id, required this.name, required this.bio, required this.avatarUrl});
}

class Genre {
  final String id;
  final String name;
  
  Genre({required this.id, required this.name});
}

class Book {
  final String id;
  final String title;
  final String authorId;
  final List<String> genreIds;
  final String description;
  final String coverColor; 
  final String coverUrl;

  Book({
    required this.id,
    required this.title,
    required this.authorId,
    required this.genreIds,
    required this.description,
    required this.coverColor,
    required this.coverUrl,
  });
}

List<Author> mockAuthors = [];

List<Genre> mockGenres = [];

List<Book> mockBooks = [];

Author getAuthor(String id) => mockAuthors.firstWhere((a) => a.id == id, orElse: () => Author(id: '', name: 'Неизвестен', bio: '', avatarUrl: ''));
String getAuthorName(String id) => getAuthor(id).name;
String getGenreName(String id) => mockGenres.firstWhere((g) => g.id == id, orElse: () => Genre(id: '', name: '')).name;

class DonationRequest {
  final String id;
  final String libraryId;
  final String libraryName;
  final bool acceptsDonations;
  final String bookId;
  final String bookTitle;
  final String authorName;

  DonationRequest({
    required this.id,
    required this.libraryId,
    required this.libraryName,
    required this.acceptsDonations,
    required this.bookId,
    required this.bookTitle,
    required this.authorName,
  });
}

List<DonationRequest> mockDonations = [];