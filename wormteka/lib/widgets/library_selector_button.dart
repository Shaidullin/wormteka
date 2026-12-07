import 'package:flutter/material.dart';
import '../services/prefs_service.dart';
import '../screens/library_picker_screen.dart';
import '../screens/home_screen.dart';

class LibrarySelectorButton extends StatefulWidget {
  const LibrarySelectorButton({super.key});

  @override
  State<LibrarySelectorButton> createState() => _LibrarySelectorButtonState();
}

class _LibrarySelectorButtonState extends State<LibrarySelectorButton> {
  String? _libraryName;

  @override
  void initState() {
    super.initState();
    _loadLibrary();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadLibrary(); // Обновляем название каждый раз, когда экран просыпается
  }

  Future<void> _loadLibrary() async {
    final name = await PrefsService.getLibraryName();
    if (mounted) {
      setState(() => _libraryName = name);
    }
  }

  void _openLibraryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Позволяет шторке быть высокой
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
                    child: LibraryPickerScreen(
            isModal: true,
                        onLibrarySelected: () async {
              Navigator.pop(context); // Закрываем шторку
              
              // Перезапускаем главный экран, чтобы каталог пересчитал книги
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const HomeScreen()), // Импортируйте home_screen.dart
                (route) => false,
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_libraryName == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: _openLibraryPicker,
            child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1), // Светло-зеленый фон
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.green.shade300),
        ),
        child: Row(
          children: [
            Icon(Icons.location_on, size: 16, color: Colors.green.shade800),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                _libraryName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.green.shade800, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 16, color: Colors.green.shade800),
          ],
        ),
      ),
    );
  }
}