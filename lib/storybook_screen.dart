import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorybookScreen extends StatefulWidget {
  const StorybookScreen({Key? key}) : super(key: key);

  @override
  State<StorybookScreen> createState() => _StorybookScreenState();
}

class _StorybookScreenState extends State<StorybookScreen>
    with TickerProviderStateMixin {
  int currentPage = 0;
  late AnimationController _pageController;
  late AnimationController _glowController;
  late Animation<double> _pageAnimation;
  late AudioPlayer _audioPlayer;
  bool isMuted = false;
  bool isLoading = true;

  static const Color _bg = Color(0xFF1A1A2E);
  static const Color _card = Color(0xFF16213E);
  static const Color _accent = Color(0xFFDA22FF);
  static const Color _accent2 = Color(0xFF9733EE);

  final List<Map<String, String>> pages = [
    {'letter': 'A', 'emoji': '🍎', 'name': 'Apple', 'desc': 'A is for Apple!\nCrunchy and sweet!'},
    {'letter': 'B', 'emoji': '🦇', 'name': 'Bat', 'desc': 'B is for Bat!\nFlying in the night!'},
    {'letter': 'C', 'emoji': '🐱', 'name': 'Cat', 'desc': 'C is for Cat!\nSoft and cuddly!'},
    {'letter': 'D', 'emoji': '🐕', 'name': 'Dog', 'desc': 'D is for Dog!\nFriendly and playful!'},
    {'letter': 'E', 'emoji': '🐘', 'name': 'Elephant', 'desc': 'E is for Elephant!\nBig and strong!'},
    {'letter': 'F', 'emoji': '🐸', 'name': 'Frog', 'desc': 'F is for Frog!\nJumping and hopping!'},
    {'letter': 'G', 'emoji': '🦒', 'name': 'Giraffe', 'desc': 'G is for Giraffe!\nTall and graceful!'},
    {'letter': 'H', 'emoji': '🐴', 'name': 'Horse', 'desc': 'H is for Horse!\nFast and beautiful!'},
    {'letter': 'I', 'emoji': '🍦', 'name': 'Ice Cream', 'desc': 'I is for Ice Cream!\nCold and yummy!'},
    {'letter': 'J', 'emoji': '🕹️', 'name': 'Joystick', 'desc': 'J is for Joystick!\nFun to play with!'},
    {'letter': 'K', 'emoji': '🔑', 'name': 'Key', 'desc': 'K is for Key!\nUnlocks doors!'},
    {'letter': 'L', 'emoji': '🦁', 'name': 'Lion', 'desc': 'L is for Lion!\nKing of the jungle!'},
    {'letter': 'M', 'emoji': '🌙', 'name': 'Moon', 'desc': 'M is for Moon!\nShines at night!'},
    {'letter': 'N', 'emoji': '🪺', 'name': 'Nest', 'desc': 'N is for Nest!\nBird\'s cozy home!'},
    {'letter': 'O', 'emoji': '🐙', 'name': 'Octopus', 'desc': 'O is for Octopus!\nEight long arms!'},
    {'letter': 'P', 'emoji': '🐧', 'name': 'Penguin', 'desc': 'P is for Penguin!\nLoves to swim!'},
    {'letter': 'Q', 'emoji': '👑', 'name': 'Queen', 'desc': 'Q is for Queen!\nWears a crown!'},
    {'letter': 'R', 'emoji': '🌈', 'name': 'Rainbow', 'desc': 'R is for Rainbow!\nColorful and bright!'},
    {'letter': 'S', 'emoji': '⭐', 'name': 'Star', 'desc': 'S is for Star!\nTwinkles above!'},
    {'letter': 'T', 'emoji': '🐢', 'name': 'Turtle', 'desc': 'T is for Turtle!\nSlow and steady!'},
    {'letter': 'U', 'emoji': '☂️', 'name': 'Umbrella', 'desc': 'U is for Umbrella!\nKeeps you dry!'},
    {'letter': 'V', 'emoji': '🌋', 'name': 'Volcano', 'desc': 'V is for Volcano!\nHot and fiery!'},
    {'letter': 'W', 'emoji': '🐋', 'name': 'Whale', 'desc': 'W is for Whale!\nLives in the ocean!'},
    {'letter': 'X', 'emoji': '🎸', 'name': 'Xylophone', 'desc': 'X is for Xylophone!\nMakes music!'},
    {'letter': 'Y', 'emoji': '🧶', 'name': 'Yarn', 'desc': 'Y is for Yarn!\nSoft and fuzzy!'},
    {'letter': 'Z', 'emoji': '🦓', 'name': 'Zebra', 'desc': 'Z is for Zebra!\nBlack and white stripes!'},
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _pageController =
        AnimationController(duration: const Duration(milliseconds: 500), vsync: this);
    _glowController =
    AnimationController(duration: const Duration(milliseconds: 1500), vsync: this)
      ..repeat();
    _pageAnimation =
        CurvedAnimation(parent: _pageController, curve: Curves.easeInOut);
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentPage = prefs.getInt('az_storybook_page') ?? 0;
      isMuted = prefs.getBool('az_storybook_muted') ?? false;
      isLoading = false;
    });
    _pageController.forward();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('az_storybook_page', currentPage);
    await prefs.setBool('az_storybook_muted', isMuted);
  }

  Future<void> _resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('az_storybook_page', 0);
    setState(() {
      currentPage = 0;
      _pageController.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _saveProgress();
    _pageController.dispose();
    _glowController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playSwipe() async {
    if (isMuted) return;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/swipe.mp3'));
    } catch (_) {}
  }

  void _playSuccess() async {
    if (isMuted) return;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/success.mp3'));
    } catch (_) {}
  }

  void _nextPage() {
    if (currentPage < pages.length - 1) {
      _playSwipe();
      setState(() {
        currentPage++;
        _pageController.forward(from: 0);
      });
      _saveProgress();
    }
  }

  void _prevPage() {
    if (currentPage > 0) {
      _playSwipe();
      setState(() {
        currentPage--;
        _pageController.forward(from: 0);
      });
      _saveProgress();
    }
  }

  void _showCompletionDialog() {
    _playSuccess();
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
            border: Border.all(color: _accent.withOpacity(0.4), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 70)),
              const SizedBox(height: 16),
              const Text('Congratulations!',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _accent.withOpacity(0.3)),
                ),
                child: const Text(
                  'You completed the\nAlphazaps Storybook! ⚡',
                  style: TextStyle(
                      fontSize: 16, color: Colors.white70, height: 1.5),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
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
                      child: const Text('Restart',
                          style: TextStyle(
                              color: _accent, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Home',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w700)),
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

  void _showSettings() {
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
                    child: const Text('Start from Page 1',
                        style: TextStyle(
                            color: _accent, fontWeight: FontWeight.w700)),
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: _bg,
        body: Center(child: CircularProgressIndicator(color: _accent)),
      );
    }

    return Scaffold(
      body: Container(
        color: _bg,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 10),
              _buildPageIndicator(),
              const SizedBox(height: 16),
              Expanded(child: _buildPage()),
              const SizedBox(height: 20),
              _buildNavButtons(),
              const SizedBox(height: 20),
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
          _headerBtn(Icons.arrow_back, () => Navigator.pop(context)),
          const Expanded(
            child: Text('📖 Storybook',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
          _headerBtn(Icons.settings, _showSettings),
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

  Widget _buildPageIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withOpacity(0.3)),
      ),
      child: Text(
        'Page ${currentPage + 1} of ${pages.length}',
        style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white70),
      ),
    );
  }

  Widget _buildPage() {
    final page = pages[currentPage];
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        if (d.primaryVelocity! < 0) _nextPage();
        if (d.primaryVelocity! > 0) _prevPage();
      },
      child: AnimatedBuilder(
        animation: _pageAnimation,
        builder: (context, child) => Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(_pageAnimation.value * math.pi / 12),
          alignment: Alignment.center,
          child: Opacity(opacity: _pageAnimation.value, child: child),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: _accent.withOpacity(0.3), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.15),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) => Transform.scale(
                    scale: 1.0 +
                        math.sin(_glowController.value * 2 * math.pi) * 0.06,
                    child: child,
                  ),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          _accent.withOpacity(0.3),
                          _accent2.withOpacity(0.3),
                        ],
                      ),
                      border:
                      Border.all(color: _accent.withOpacity(0.5), width: 2),
                    ),
                    child: Center(
                      child: Text(page['letter']!,
                          style: const TextStyle(
                              fontSize: 72,
                              fontWeight: FontWeight.w900,
                              color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(page['emoji']!, style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 14),
                Text(page['name']!,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _accent.withOpacity(0.2)),
                  ),
                  child: Text(
                    page['desc']!,
                    style: const TextStyle(
                        fontSize: 17,
                        color: Colors.white70,
                        height: 1.6),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 14),
                Text('← Swipe to turn pages →',
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.3),
                        fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavButtons() {
    final isLast = currentPage == pages.length - 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: currentPage > 0 ? _prevPage : null,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Previous',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: currentPage > 0
                    ? const Color(0xFF00D2FF)
                    : Colors.white12,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isLast ? _showCompletionDialog : _nextPage,
              icon: Icon(isLast ? Icons.check_circle : Icons.arrow_forward,
                  size: 18),
              label: Text(isLast ? 'Finish' : 'Next',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: isLast ? _accent : const Color(0xFF11998E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}