// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_book_viewer/flutter_book_viewer.dart';

void main() => runApp(const BookExampleApp());

class BookExampleApp extends StatelessWidget {
  const BookExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: BookFlipViewer(
              twoPageSpread: true,
              pages: const [
                Center(child: Text('Cover')),
                Center(child: Text('Page 1')),
                Center(child: Text('Page 2')),
                Center(child: Text('Page 3')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
