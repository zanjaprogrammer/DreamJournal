import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:google_fonts/google_fonts.dart';

class AudioScreen extends StatefulWidget {
  const AudioScreen({super.key});

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  final AudioPlayer _player = AudioPlayer();
  String? _currentUrl;
  bool _isPlaying = false;
  bool _isLoading = false;

  final List<Map<String, String>> _sounds = [
    {
      'title': 'Heavy Rain',
      'url': 'https://actions.google.com/sounds/v1/weather/rain_heavy_loud.ogg',
      'desc': 'Deep relaxation with nature sounds',
    },
    {
      'title': 'Space Ambience',
      'url': 'https://actions.google.com/sounds/v1/science_fiction/humming_background.ogg',
      'desc': 'Binaural-like drone for focus',
    },
    {
      'title': 'Coffee Shop',
      'url': 'https://actions.google.com/sounds/v1/ambiences/coffee_shop.ogg',
      'desc': 'White noise for background comfort',
    },
  ];

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playAudio(String url) async {
    try {
      if (_currentUrl == url && _isPlaying) {
        await _player.pause();
        setState(() => _isPlaying = false);
      } else {
        setState(() => _isLoading = true);
        if (_currentUrl != url) {
          await _player.setUrl(url);
          _currentUrl = url;
        }
        await _player.play();
        setState(() {
          _isPlaying = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error playing audio: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Sleep Aid'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E0249), Color(0xFF000000)],
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 100, 16, 20),
          itemCount: _sounds.length,
          itemBuilder: (context, index) {
            final sound = _sounds[index];
            final isSelected = _currentUrl == sound['url'];
            final isPlayingThis = isSelected && _isPlaying;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: isSelected 
                    ? const Color(0xFF9D4EDD).withOpacity(0.2) 
                    : Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected 
                      ? const Color(0xFF9D4EDD) 
                      : Colors.white.withOpacity(0.1),
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                title: Text(
                  sound['title']!,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                subtitle: Text(
                  sound['desc']!,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                trailing: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isPlayingThis ? Colors.white : const Color(0xFF9D4EDD),
                    shape: BoxShape.circle,
                  ),
                  child: _isLoading && isSelected && !_isPlaying
                      ? const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          isPlayingThis ? Icons.pause : Icons.play_arrow,
                          color: isPlayingThis ? const Color(0xFF9D4EDD) : Colors.white,
                          size: 28,
                        ),
                ),
                onTap: () => _playAudio(sound['url']!),
              ),
            );
          },
        ),
      ),
    );
  }
}
