import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/prefs_service.dart';
import '../data/mock_data.dart';

class LibraryPickerScreen extends StatefulWidget {
  final VoidCallback onLibrarySelected;
  final bool isModal;

  const LibraryPickerScreen({
    super.key, 
    required this.onLibrarySelected, 
    this.isModal = false,
  });

  @override
  State<LibraryPickerScreen> createState() => _LibraryPickerScreenState();
}

class _LibraryPickerScreenState extends State<LibraryPickerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isModal ? Colors.transparent : null,
      appBar: widget.isModal 
          ? null 
          : AppBar(
              title: const Text('Выберите библиотеку'),
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
      body: Column(
        children: [
          if (widget.isModal)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: const Text(
                'Сменить библиотеку', 
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          
          // Карта
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: widget.isModal 
                  ? BorderRadius.zero 
                  : const BorderRadius.vertical(bottom: Radius.circular(16)),
              child: FlutterMap(
                options: const MapOptions(
                  initialCenter: LatLng(54.7388, 55.9721), // Центр Уфы
                  initialZoom: 12.5,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.wormteka',
                  ),
                  MarkerLayer(
                    // Теперь используем реальные координаты из базы
                    markers: mockLibraries.map((lib) {
                      return Marker(
                        point: LatLng(lib.lat, lib.lng), // <--- ИЗМЕНЕНО
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          
          // Список библиотек
          Expanded(
            flex: 1,
            child: ListView(
              children: mockLibraries.map((lib) {
                return ListTile(
                  title: Text(lib.name),
                  leading: const Icon(Icons.local_library, color: Colors.deepPurple),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () async {
                    await PrefsService.saveLibrary(lib.id, lib.name);
                    widget.onLibrarySelected();
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}