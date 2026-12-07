import 'package:flutter/material.dart';
import 'catalog_screen.dart';
import 'search_screen.dart';
import 'donation_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const CatalogScreen(),
    const SearchScreen(),
    const DonationScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green.shade800,
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book), 
            label: 'Каталог',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search), 
            label: 'Поиск',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.volunteer_activism), 
            label: 'Сдать',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person), 
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}