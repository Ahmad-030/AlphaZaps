import 'package:flutter/material.dart';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MatchingScreen extends StatefulWidget {
  const MatchingScreen({Key? key}) : super(key: key);

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen>
    with TickerProviderStateMixin {
  final Map<String, List<String>> letterObjects = {
    'A': ['🍎 Apple', '🐜 Ant', '✈️ Airplane', '🎨 Art'],
    'B': ['🏀 Ball', '🦇 Bat', '🐝 Bee', '🎈 Balloon'],
    'C': ['🐱 Cat', '🚗 Car', '☕ Cup', '🍪 Cookie'],
    'D': ['🐕 Dog', '🦆 Duck', '🥁 Drum', '🚪 Door'],
    'E': ['🐘 Elephant', '🥚 Egg', '✉️ Envelope', '👁️ Eye'],
    'F': ['🐸 Frog', '🌸 Flower', '🍟 Fries', '🔥 Fire'],
    'G': ['🦒 Giraffe', '🍇 Grapes', '🎸 Guitar', '🎁 Gift'],
    'H': ['🐴 Horse', '🏠 House', '🎩 Hat', '❤️ Heart'],
    'I': ['🍦 Ice Cream', '🏝️ Island', '💡 Idea', '🦎 Iguana'],
    'J': ['🕹️ Joystick', '🧃 Juice', '🤹 Juggle', '🃏 Joker'],
    'K': ['🔑 Key', '🦘 Kangaroo', '🪁 Kite', '👑 King'],
    'L': ['🦁 Lion', '🍋 Lemon', '🔒 Lock', '💡 Lamp'],
    'M': ['🐵 Monkey', '🌙 Moon', '🍄 Mushroom', '🎵 Music'],
    'N': ['🪺 Nest', '🔔 Notification', '📰 Newspaper', '🥜 Nut'],
    'O': ['🐙 Octopus', '🍊 Orange', '🦉 Owl', '🌊 Ocean'],
    'P': ['🐧 Penguin', '🍕 Pizza', '🎹 Piano', '🥞 Pancake'],
    'Q': ['👸 Queen', '❓ Question', '🔕 Quiet', '🪙 Quarter'],
    'R': ['🌈 Rainbow', '🐇 Rabbit', '🚀 Rocket', '🤖 Robot'],
    'S': ['⭐ Star', '🐍 Snake', '☀️ Sun', '🦈 Shark'],
    'T': ['🐢 Turtle', '🎺 Trumpet', '🌮 Taco', '🎾 Tennis'],
    'U': ['☂️ Umbrella', '🦄 Unicorn', '⬆️ Up', '🔓 Unlock'],
    'V': ['🌋 Volcano', '🎻 Violin', '🎮 Video', '🚐 Van'],
    'W': ['🐋 Whale', '🍉 Watermelon', '⌚ Watch', '🌊 Wave'],
    'X': ['🎸 Xylophone', '❌ X-mark', '📦 Xbox', '🩻 X-ray'],
    'Y': ['🧶 Yarn', '🍋 Yellow', '⚡ Yell', '🧘 Yoga'],
    'Z': ['🦓 Zebra', '⚡ Zap', '🤐 Zipper', '0️⃣ Zero'],
  };

  final List<Map<String, dynamic>> levelConfigs = [
    {'pairs': 3, 'letters': ['A', 'B', 'C']},
    {'pairs': 3, 'letters': ['D', 'E', 'F']},
    {'pairs': 4, 'letters': ['G', 'H', 'I', 'J']},
    {'pairs': 4, 'letters': ['K', 'L', 'M', 'N']},
    {'pairs': 4, 'letters': ['O', 'P', 'Q', 'R']},
    {'pairs': 5, 'letters': ['S', 'T', 'U', 'V', 'W']},
    {'pairs': 5, 'letters': ['A', 'E', 'I', 'O', 'U']},
    {'pairs': 5, 'letters': ['B', 'C', 'D', 'F', 'G']},
    {'pairs': 6, 'letters': ['H', 'J', 'K', 'L', 'M', 'N']},
    {'pairs': 6, 'letters': ['P', 'Q', 'R', 'S', 'T', 'U']},
    {'pairs': 6, 'letters': ['A', 'B', 'C', 'D', 'E', 'F']},
    {'pairs': 5, 'letters': ['V', 'W', 'X', 'Y', 'Z']},
    {'pairs': 6, 'letters': ['G', 'H', 'I', 'J', 'K', 'L']},
    {'pairs': 6, 'letters': ['M', 'N', 'O', 'P', 'Q', 'R']},
    {'pairs': 6, 'letters': ['S', 'T', 'U', 'V', 'W', 'X']},
    {'pairs': 5, 'letters': ['A', 'C', 'E', 'G', 'I']},
    {'pairs': 5, 'letters': ['B', 'D', 'F', 'H', 'J']},
    {'pairs': 6, 'letters': ['K', 'M', 'O', 'Q', 'S', 'U']},
    {'pairs': 6, 'letters': ['L', 'N', 'P', 'R', 'T', 'V']},
    {'pairs': 6, 'letters': ['W', 'X', 'Y', 'Z', 'A', 'B']},
  ];

  late List<String> currentLetters;
  late List<String> currentObjects;
  String? selectedLetter;
  String? selectedObject;
  Set<String> matchedPairs = {};
  int score = 0;
  int currentLevel = 1;
  late AnimationController _shakeController;
  late AnimationController _successController;
  late AnimationController _dialogController;
  bool showingFeedback = false;
  bool isMuted = false;
  bool isLoading = true;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Dark theme colors
  static const Color _bg = Color(0xFF1A1A2E);
  static const Color _card = Color(0xFF16213E);
  static const Color _accent = Color(0xFFFF6B35);
  static const Color _accent2 = Color(0xFFFFCC02);

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    _successController = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);
    _dialogController = AnimationController(
        duration: const Duration(milliseconds: 600), vsync: this);
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentLevel = prefs.getInt('az_matching_level') ?? 1;
      score = prefs.getInt('az_matching_score') ?? 0;
      isMuted = prefs.getBool('az_matching_muted') ?? false;
      isLoading = false;
    });
    _initializeGame();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('az_matching_level', currentLevel);
    await prefs.setInt('az_matching_score', score);
    await prefs.setBool('az_matching_muted', isMuted);
  }

  Future<void> _resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('az_matching_level', 1);
    await prefs.setInt('az_matching_score', 0);
    setState(() {
      currentLevel = 1;
      score = 0;
      matchedPairs.clear();
      selectedLetter = null;
      selectedObject = null;
    });
    _initializeGame();
  }

  void _initializeGame() {
    if (currentLevel > levelConfigs.length) {
      currentLevel = 1;
      _resetProgress();
    }
    final config = levelConfigs[currentLevel - 1];
    List<String> lvlLetters = List<String>.from(config['letters'])..shuffle();
    currentLetters = lvlLetters;
    currentObjects = currentLetters.map((letter) {
      final objs = letterObjects[letter] ?? ['❓ Unknown'];
      return objs[Random().nextInt(objs.length)];
    }).toList()
      ..shuffle();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _successController.dispose();
    _dialogController.dispose();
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

  void _checkMatch() {
    if (selectedLetter == null || selectedObject == null) return;
    final objectLetter = selectedObject![selectedObject!.indexOf(' ') + 1];
    setState(() => showingFeedback = true);

    if (selectedLetter == objectLetter) {
      _successController.forward(from: 0);
      _playSound(true);
      setState(() {
        matchedPairs.add(selectedLetter!);
        matchedPairs.add(selectedObject!);
        score += 10 * currentLevel;
      });
      Future.delayed(const Duration(milliseconds: 800), () {
        setState(() {
          selectedLetter = null;
          selectedObject = null;
          showingFeedback = false;
          if (matchedPairs.length == currentLetters.length * 2) {
            _showCompletionDialog();
          }
        });
      });
    } else {
      _shakeController.forward(from: 0);
      _playSound(false);
      Future.delayed(const Duration(milliseconds: 500), () {
        setState(() {
          selectedLetter = null;
          selectedObject = null;
          showingFeedback = false;
        });
      });
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: _accent.withOpacity(0.3), width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('⚙️', style: TextStyle(fontSize: 50)),
                const SizedBox(height: 12),
                const Text('Settings',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        Icon(isMuted ? Icons.volume_off : Icons.volume_up,
                            color: _accent),
                        const SizedBox(width: 10),
                        const Text('Sound',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ]),
                      Switch(
                        value: !isMuted,
                        onChanged: (v) {
                          setState(() => isMuted = !v);
                          setDialogState(() {});
                          _saveProgress();
                        },
                        activeColor: _accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _resetProgress();
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: _accent.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Start from Level 1',
                        style: TextStyle(color: _accent, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: const Text('Close',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCompletionDialog() {
    _dialogController.forward(from: 0);
    final allDone = currentLevel >= levelConfigs.length;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ScaleTransition(
        scale: CurvedAnimation(
            parent: _dialogController, curve: Curves.elasticOut),
        child: Dialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: allDone
                    ? const Color(0xFFFFCC02).withOpacity(0.5)
                    : _accent.withOpacity(0.4),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(allDone ? '🏆' : '🎉',
                    style: const TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                Text(
                  allDone ? 'All Levels Done!' : 'Level $currentLevel Done!',
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _dialogStat('Level', '$currentLevel', _accent),
                      Container(
                          width: 1, height: 40, color: Colors.white12),
                      _dialogStat('Score', '$score', _accent2),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: _accent.withOpacity(0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Home',
                            style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() {
                            if (allDone) {
                              currentLevel = 1;
                              _resetProgress();
                            } else {
                              currentLevel++;
                              _saveProgress();
                            }
                            matchedPairs.clear();
                            selectedLetter = null;
                            selectedObject = null;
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
                        child: Text(
                          allDone ? 'Restart ⚡' : 'Next ⚡',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Colors.white54,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w900, color: color)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: _bg,
        body: const Center(
            child: CircularProgressIndicator(color: _accent)),
      );
    }

    return Scaffold(
      body: Container(
        color: _bg,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildScoreBar(),
              const SizedBox(height: 20),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _buildLetterColumn()),
                    Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      color: Colors.white.withOpacity(0.1),
                    ),
                    Expanded(child: _buildObjectColumn()),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _accent.withOpacity(0.2)),
                ),
                child: const Text(
                  '⚡ Tap a letter, then tap its matching object!',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.white60,
                      fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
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
          _headerBtn(Icons.arrow_back_ios_new, () {
            _saveProgress();
            Navigator.pop(context);
          }),
          const Expanded(
            child: Text(
              '🎯 Match Game',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white),
            ),
          ),
          _headerBtn(Icons.settings, _showSettingsDialog),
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
          border: Border.all(color: _accent.withOpacity(0.2)),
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
          _scoreItem('⚡ Level', '$currentLevel'),
          Container(width: 1, height: 28, color: Colors.white12),
          _scoreItem('⭐ Score', '$score'),
          Container(width: 1, height: 28, color: Colors.white12),
          _scoreItem(
              '✅ Matched', '${matchedPairs.length ~/ 2}/${currentLetters.length}'),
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
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _accent)),
      ],
    );
  }

  Widget _buildLetterColumn() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: currentLetters.length,
      itemBuilder: (context, index) {
        final letter = currentLetters[index];
        final isMatched = matchedPairs.contains(letter);
        final isSelected = selectedLetter == letter;

        return AnimatedBuilder(
          animation: _shakeController,
          builder: (context, child) {
            double shake = 0;
            if (isSelected && showingFeedback && !isMatched) {
              shake = sin(_shakeController.value * pi * 4) * 8;
            }
            return Transform.translate(
                offset: Offset(shake, 0), child: child);
          },
          child: GestureDetector(
            onTap: isMatched
                ? null
                : () {
              setState(() {
                selectedLetter = letter;
                _checkMatch();
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isMatched
                    ? Colors.green.withOpacity(0.15)
                    : isSelected
                    ? _accent.withOpacity(0.2)
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isMatched
                      ? Colors.green.withOpacity(0.6)
                      : isSelected
                      ? _accent
                      : Colors.white.withOpacity(0.1),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: isMatched
                        ? Colors.green
                        : isSelected
                        ? _accent
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildObjectColumn() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: currentObjects.length,
      itemBuilder: (context, index) {
        final object = currentObjects[index];
        final isMatched = matchedPairs.contains(object);
        final isSelected = selectedObject == object;

        return GestureDetector(
          onTap: isMatched
              ? null
              : () {
            setState(() {
              selectedObject = object;
              _checkMatch();
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: isMatched
                  ? Colors.green.withOpacity(0.15)
                  : isSelected
                  ? const Color(0xFF00D2FF).withOpacity(0.2)
                  : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isMatched
                    ? Colors.green.withOpacity(0.6)
                    : isSelected
                    ? const Color(0xFF00D2FF)
                    : Colors.white.withOpacity(0.1),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                object,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: isMatched
                      ? Colors.green
                      : isSelected
                      ? const Color(0xFF00D2FF)
                      : Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );
  }
}