import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rhyme Finder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark, // מעבר למצב כהה ומודרני כברירת מחדל
        colorSchemeSeed: Colors.indigoAccent,
      ),
      home: const RhymePage(),
    );
  }
}

class RhymePage extends StatefulWidget {
  const RhymePage({super.key});

  @override
  State<RhymePage> createState() => _RhymePageState();
}

class _RhymePageState extends State<RhymePage> {
  final TextEditingController _controller = TextEditingController();
  List<String> _rhymes = [];
  bool _isLoading = false;
  String _error = '';

  Future<void> fetchRhymes(String word) async {
    if (word.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = '';
      _rhymes = [];
    });

    try {
      final url =
          Uri.parse('https://api.datamuse.com/words?rel_rhy=${word.trim()}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          _rhymes = data.map((item) => item['word'] as String).toList();
          if (_rhymes.isEmpty) _error = 'No rhymes found for "$word"';
        });
      } else {
        setState(() => _error = 'Error code: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _error = 'Connection lost. Please try again.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // רקע גרדיאנט דינמי ועשיר
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F2027),
                  Color(0xFF203A43),
                  Color(0xFF2C5364),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // כותרת האפליקציה המעוצבת
                  const SizedBox(height: 20),
                  const Row(
                    children: [
                      Icon(Icons.music_note_rounded,
                          color: Colors.cyanAccent, size: 36),
                      SizedBox(width: 10),
                      Text(
                        'Rhyme Finder',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'Discover the perfect rhythm for your words',
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                  const SizedBox(height: 32),

                  // תיבת החיפוש בעיצוב זכוכית (Glassmorphism)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(24),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.15)),
                        ),
                        child: TextField(
                          controller: _controller,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                          decoration: InputDecoration(
                            hintText: 'Enter a word (e.g., night, light)...',
                            hintStyle: const TextStyle(color: Colors.white38),
                            border: InputBorder.none,
                            prefixIcon: const Icon(Icons.search_rounded,
                                color: Colors.cyanAccent),
                            suffixIcon: _controller.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear,
                                        color: Colors.white54),
                                    onPressed: () =>
                                        setState(() => _controller.clear()),
                                  )
                                : null,
                          ),
                          onSubmitted: fetchRhymes,
                          onChanged: (text) =>
                              setState(() {}), // מעדכן את כפתור ה-X בזמן הקלדה
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // כפתור החיפוש המרכזי
                  ElevatedButton(
                    onPressed: () => fetchRhymes(_controller.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyanAccent.shade700,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 56),
                      elevation: 8,
                      shadowColor: Colors.cyanAccent.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Find Rhymes',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // אזור התוצאות הדינמי
                  Expanded(
                    child: Center(
                      child: _buildResultsArea(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // פונקציית עזר לניהול מצבי התצוגה של התוצאות
  Widget _buildResultsArea() {
    if (_isLoading) {
      return const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.cyanAccent));
    }

    if (_error.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent),
            const SizedBox(width: 12),
            Flexible(
                child: Text(_error,
                    style: const TextStyle(
                        color: Colors.redAccent, fontWeight: FontWeight.w500))),
          ],
        ),
      );
    }

    if (_rhymes.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🌟 ${_rhymes.length} rhymes found:',
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Wrap(
                spacing: 10,
                runSpacing: 12,
                children: _rhymes.map((word) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.08),
                          Colors.white.withOpacity(0.03)
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Text(
                      word,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      );
    }

    // מצב התחלתי (מסך ריק לפני חיפוש)
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.library_music_outlined,
            size: 64, color: Colors.white.withOpacity(0.2)),
        const SizedBox(height: 16),
        Text(
          'Search for a word to see rhymes',
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 16),
        ),
      ],
    );
  }
}
