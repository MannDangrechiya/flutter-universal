import 'package:flutter_book_viewer/flutter_book_viewer.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const BookExampleApp());

class BookExampleApp extends StatefulWidget {
  const BookExampleApp({super.key});

  @override
  State<BookExampleApp> createState() => _BookExampleAppState();
}

class _BookExampleAppState extends State<BookExampleApp> {
  final PageController _controller = PageController();
  int _activePage = 0;

  static const int _totalPages = 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _tile(Color color, String label, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      // Cover page
      Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1D2B64), Color(0xFFF8CDDA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, color: Colors.white, size: 40),
                SizedBox(height: 12),
                Text(
                  'Summer Journal',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '2026 Photo Album',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
      // Hero collage page
      CollageGrid(
        slots: CollageTemplates.hero(),
        children: [
          _tile(const Color(0xFF2B5876), 'Mountain Ridge', Icons.landscape),
          _tile(
              const Color(0xFF4E4376), 'Campfire', Icons.local_fire_department),
          _tile(const Color(0xFF11998E), 'Pine Trail', Icons.park),
        ],
      ),
      // Quad collage page
      CollageGrid(
        slots: CollageTemplates.quad(),
        children: [
          _tile(const Color(0xFFEE0979), 'Sunset', Icons.wb_sunny),
          _tile(const Color(0xFFFF6A00), 'Harbor', Icons.directions_boat),
          _tile(const Color(0xFF2193B0), 'Cove', Icons.waves),
          _tile(const Color(0xFF6DD5ED), 'Skyline', Icons.location_city),
        ],
      ),
      // Closing notes page
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3EE),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(16),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Trip Notes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '4 days, 120 km hiked, 48 photos.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFECE9E2),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: BookFlipViewer(
                    controller: _controller,
                    twoPageSpread: true,
                    config: const BookPageConfig(
                      aspectRatio: 1.5,
                      backgroundColor: Colors.white,
                      padding: EdgeInsets.all(8),
                    ),
                    onPageChanged: (firstPage) =>
                        setState(() => _activePage = firstPage),
                    pages: pages,
                  ),
                ),
                const SizedBox(height: 16),
                PageIndicator(
                  count: _totalPages ~/ 2,
                  activeIndex: _activePage ~/ 2,
                  onTap: (spreadIndex) {
                    _controller.animateToPage(
                      spreadIndex,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
