import 'package:flutter/material.dart';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';

class SortingScreen extends StatefulWidget {
  const SortingScreen({Key? key}) : super(key: key);

  @override
  State<SortingScreen> createState() => _SortingScreenState();
}

class _SortingScreenState extends State<SortingScreen>
    with TickerProviderStateMixin {
  List<String> letters = [];
  List<String> userArrangement = [];
  late AnimationController _bounceController;
  int level = 1;
  int score = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isMuted = false;

  static const Color _bg = Color(0xFF1A1A2E);
  static const Color _card = Color(0xFF16213E);
  static const Color _accent = Color(0xFF11998E);
  static const Color _accentLight = Color(0xFF38EF7D);

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
        duration: const Duration(milliseconds: 300), vsync: this);
    _initializeGame();
  }

  void _initializeGame() {
    int count = min(5 + (level - 1), 10);
    letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('').take(count).toList()
      ..shuffle();
    userArrangement = [];
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playSound(bool success) async {
    if (isMuted) return;
    try {
      await _audioPlayer.play(
          AssetSource(success ? 'audio/success.mp3' : 'audio/error.mp3'));
    } catch (_) {}
  }

  void _checkOrder() {
    if (userArrangement.length != letters.length) {
      _showSnack('Place all letters first! ⚡');
      return;
    }
    final correct = List.from(letters)..sort();
    if (userArrangement.join() == correct.join()) {
      setState(() => score += 50 * level);
      _playSound(true);
      _showSuccessDialog();
    } else {
      _bounceController.forward(from: 0).then((_) => _bounceController.reverse());
      _playSound(false);
      _showSnack('Not quite right! Try again 🤔');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: const TextStyle(fontWeight: FontWeight.w700),
          textAlign: TextAlign.center),
      backgroundColor: _accent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(seconds: 2),
    ));
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _accentLight.withOpacity(0.4), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎊', style: TextStyle(fontSize: 60)),
              const SizedBox(height: 14),
              const Text('Perfect Sort!',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('⭐⭐⭐', style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 12),
                    Text('Level $level Complete!',
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _accentLight)),
                    const SizedBox(height: 6),
                    Text('Score: $score',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: _accentLight.withOpacity(0.4)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Home',
                          style: TextStyle(
                              color: Colors.white70, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          level++;
                          _initializeGame();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Next ⚡',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: _bg,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildScoreBar(),
              const SizedBox(height: 16),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _accentLight.withOpacity(0.2)),
                ),
                child: const Text(
                  'Drag letters to sort A → Z',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Column(
                  children: [
                    _buildAvailableLetters(),
                    const SizedBox(height: 16),
                    Expanded(child: _buildSortingArea()),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: _buildCheckButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _headerBtn(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
          const Expanded(
            child: Text('🔤 Sort Letters',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
          _headerBtn(
            isMuted ? Icons.volume_off : Icons.volume_up,
                () => setState(() => isMuted = !isMuted),
          ),
        ],
      ),
    );
  }

  Widget _headerBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border:
          Border.all(color: const Color(0xFFFF6B35).withOpacity(0.2)),
        ),
        child: Icon(icon, color: Colors.white70, size: 20),
      ),
    );
  }

  Widget _buildScoreBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accent.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _scoreItem('⚡ Level', '$level'),
          Container(width: 1, height: 28, color: Colors.white12),
          _scoreItem('⭐ Score', '$score'),
          Container(width: 1, height: 28, color: Colors.white12),
          _scoreItem('📝 Letters', '${letters.length}'),
        ],
      ),
    );
  }

  Widget _scoreItem(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: Colors.white54, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w900, color: _accentLight)),
      ],
    );
  }

  Widget _buildAvailableLetters() {
    final available =
    letters.where((l) => !userArrangement.contains(l)).toList();
    if (available.isEmpty) {
      return Container(
        height: 90,
        alignment: Alignment.center,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: _accentLight.withOpacity(0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _accentLight.withOpacity(0.3)),
        ),
        child: const Text('✅ All letters placed!',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _accentLight)),
      );
    }
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: available.length,
        itemBuilder: (context, i) => Draggable<String>(
          data: available[i],
          feedback: Material(
              color: Colors.transparent,
              child: _letterTile(available[i], dragging: true)),
          childWhenDragging: Opacity(
              opacity: 0.2,
              child: _letterTile(available[i])),
          child: _letterTile(available[i]),
        ),
      ),
    );
  }

  Widget _letterTile(String letter, {bool dragging = false}) {
    return Container(
      width: 68,
      height: 68,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B35).withOpacity(dragging ? 0.6 : 0.3),
            blurRadius: dragging ? 20 : 8,
            spreadRadius: dragging ? 4 : 1,
          ),
        ],
      ),
      child: Center(
        child: Text(letter,
            style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
      ),
    );
  }

  Widget _buildSortingArea() {
    return DragTarget<String>(
      onAccept: (letter) => setState(() => userArrangement.add(letter)),
      builder: (context, candidate, rejected) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: candidate.isNotEmpty
                  ? _accentLight
                  : _accent.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Your Arrangement:',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _accentLight)),
                  if (userArrangement.isNotEmpty)
                    TextButton(
                      onPressed: () =>
                          setState(() => userArrangement.clear()),
                      child: const Text('Clear',
                          style: TextStyle(
                              color: Color(0xFFFF6B35),
                              fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
              const Divider(color: Colors.white12),
              const SizedBox(height: 8),
              Expanded(
                child: userArrangement.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.touch_app,
                          size: 50,
                          color: Colors.white.withOpacity(0.15)),
                      const SizedBox(height: 12),
                      Text('Drag letters here!',
                          style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.3),
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                )
                    : AnimatedBuilder(
                  animation: _bounceController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
                          sin(_bounceController.value * pi * 2) * 8, 0),
                      child: child,
                    );
                  },
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: userArrangement
                        .asMap()
                        .entries
                        .map((e) => GestureDetector(
                      onTap: () => setState(
                              () => userArrangement.removeAt(e.key)),
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_accent, _accentLight],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(e.value,
                              style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white)),
                        ),
                      ),
                    ))
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCheckButton() {
    final enabled = userArrangement.length == letters.length;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: enabled ? _checkOrder : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? _accent : Colors.white12,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 0,
        ),
        child: Text(
          enabled ? 'Check Order ⚡' : 'Place all letters first',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: enabled ? Colors.white : Colors.white38,
          ),
        ),
      ),
    );
  }
}