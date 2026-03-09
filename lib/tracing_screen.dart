import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TracingScreen extends StatefulWidget {
  const TracingScreen({Key? key}) : super(key: key);

  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen>
    with TickerProviderStateMixin {
  final GlobalKey _traceKey = GlobalKey();
  int currentLetterIndex = 0;
  final List<String> letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');

  Path letterPath = Path();
  List<PathSegment> pathSegments = [];
  Map<int, Set<int>> segmentCoverage = {};

  double traceProgress = 0.0;
  bool isTraced = false;

  late AnimationController _celebrationController;
  List<Offset> stars = [];
  late AudioPlayer _audioPlayer;
  bool isMuted = false;

  static const Color _bg = Color(0xFF1A1A2E);
  static const Color _card = Color(0xFF16213E);
  static const Color _accent = Color(0xFFFF6B35);

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _celebrationController = AnimationController(
        duration: const Duration(milliseconds: 1500), vsync: this);
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        currentLetterIndex = prefs.getInt('az_tracing_index') ?? 0;
        _initializePath();
      });
    } catch (_) {
      _initializePath();
    }
  }

  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('az_tracing_index', currentLetterIndex);
    } catch (_) {}
  }

  Future<void> _clearProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('az_tracing_index');
    } catch (_) {}
  }

  void _initializePath() {
    const size = Size(320, 380);
    letterPath = _getLetterPath(letters[currentLetterIndex], size);
    pathSegments = _extractSegments(letterPath);
    segmentCoverage.clear();
    for (int i = 0; i < pathSegments.length; i++) {
      segmentCoverage[i] = {};
    }
    traceProgress = 0.0;
    isTraced = false;
  }

  List<PathSegment> _extractSegments(Path path) {
    List<PathSegment> segs = [];
    for (final metric in path.computeMetrics()) {
      List<Offset> pts = [];
      for (double i = 0; i < metric.length; i += 8) {
        final t = metric.getTangentForOffset(i);
        if (t != null) pts.add(t.position);
      }
      if (pts.isNotEmpty) segs.add(PathSegment(points: pts));
    }
    return segs;
  }

  Path _getLetterPath(String letter, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    switch (letter) {
      case 'A':
        path.moveTo(w * 0.5, h * 0.15);
        path.lineTo(w * 0.2, h * 0.85);
        path.moveTo(w * 0.5, h * 0.15);
        path.lineTo(w * 0.8, h * 0.85);
        path.moveTo(w * 0.32, h * 0.55);
        path.lineTo(w * 0.68, h * 0.55);
        break;
      case 'B':
        path.moveTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.25, h * 0.85);
        path.moveTo(w * 0.25, h * 0.15);
        path.quadraticBezierTo(w * 0.65, h * 0.15, w * 0.65, h * 0.35);
        path.quadraticBezierTo(w * 0.65, h * 0.5, w * 0.25, h * 0.5);
        path.moveTo(w * 0.25, h * 0.5);
        path.quadraticBezierTo(w * 0.7, h * 0.5, w * 0.7, h * 0.7);
        path.quadraticBezierTo(w * 0.7, h * 0.85, w * 0.25, h * 0.85);
        break;
      case 'C':
        path.addArc(Rect.fromLTWH(w * 0.2, h * 0.15, w * 0.6, h * 0.7),
            math.pi * 0.3, math.pi * 1.4);
        break;
      case 'D':
        path.moveTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.25, h * 0.85);
        path.moveTo(w * 0.25, h * 0.15);
        path.quadraticBezierTo(w * 0.75, h * 0.15, w * 0.75, h * 0.5);
        path.quadraticBezierTo(w * 0.75, h * 0.85, w * 0.25, h * 0.85);
        break;
      case 'E':
        path.moveTo(w * 0.7, h * 0.15);
        path.lineTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.25, h * 0.85);
        path.lineTo(w * 0.7, h * 0.85);
        path.moveTo(w * 0.25, h * 0.5);
        path.lineTo(w * 0.65, h * 0.5);
        break;
      case 'F':
        path.moveTo(w * 0.25, h * 0.85);
        path.lineTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.7, h * 0.15);
        path.moveTo(w * 0.25, h * 0.5);
        path.lineTo(w * 0.65, h * 0.5);
        break;
      case 'G':
        path.addArc(Rect.fromLTWH(w * 0.2, h * 0.15, w * 0.6, h * 0.7),
            math.pi * 0.3, math.pi * 1.4);
        path.moveTo(w * 0.8, h * 0.5);
        path.lineTo(w * 0.5, h * 0.5);
        break;
      case 'H':
        path.moveTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.25, h * 0.85);
        path.moveTo(w * 0.75, h * 0.15);
        path.lineTo(w * 0.75, h * 0.85);
        path.moveTo(w * 0.25, h * 0.5);
        path.lineTo(w * 0.75, h * 0.5);
        break;
      case 'I':
        path.moveTo(w * 0.35, h * 0.15);
        path.lineTo(w * 0.65, h * 0.15);
        path.moveTo(w * 0.5, h * 0.15);
        path.lineTo(w * 0.5, h * 0.85);
        path.moveTo(w * 0.35, h * 0.85);
        path.lineTo(w * 0.65, h * 0.85);
        break;
      case 'J':
        path.moveTo(w * 0.6, h * 0.15);
        path.lineTo(w * 0.6, h * 0.7);
        path.quadraticBezierTo(w * 0.6, h * 0.85, w * 0.4, h * 0.85);
        path.quadraticBezierTo(w * 0.25, h * 0.85, w * 0.25, h * 0.7);
        break;
      case 'K':
        path.moveTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.25, h * 0.85);
        path.moveTo(w * 0.75, h * 0.15);
        path.lineTo(w * 0.25, h * 0.5);
        path.lineTo(w * 0.75, h * 0.85);
        break;
      case 'L':
        path.moveTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.25, h * 0.85);
        path.lineTo(w * 0.7, h * 0.85);
        break;
      case 'M':
        path.moveTo(w * 0.2, h * 0.85);
        path.lineTo(w * 0.2, h * 0.15);
        path.lineTo(w * 0.5, h * 0.4);
        path.lineTo(w * 0.8, h * 0.15);
        path.lineTo(w * 0.8, h * 0.85);
        break;
      case 'N':
        path.moveTo(w * 0.2, h * 0.85);
        path.lineTo(w * 0.2, h * 0.15);
        path.lineTo(w * 0.8, h * 0.85);
        path.lineTo(w * 0.8, h * 0.15);
        break;
      case 'O':
        path.addOval(Rect.fromLTWH(w * 0.2, h * 0.15, w * 0.6, h * 0.7));
        break;
      case 'P':
        path.moveTo(w * 0.25, h * 0.85);
        path.lineTo(w * 0.25, h * 0.15);
        path.quadraticBezierTo(w * 0.7, h * 0.15, w * 0.7, h * 0.35);
        path.quadraticBezierTo(w * 0.7, h * 0.5, w * 0.25, h * 0.5);
        break;
      case 'Q':
        path.addOval(Rect.fromLTWH(w * 0.2, h * 0.15, w * 0.6, h * 0.6));
        path.moveTo(w * 0.6, h * 0.6);
        path.lineTo(w * 0.8, h * 0.85);
        break;
      case 'R':
        path.moveTo(w * 0.25, h * 0.85);
        path.lineTo(w * 0.25, h * 0.15);
        path.quadraticBezierTo(w * 0.7, h * 0.15, w * 0.7, h * 0.35);
        path.quadraticBezierTo(w * 0.7, h * 0.5, w * 0.25, h * 0.5);
        path.moveTo(w * 0.25, h * 0.5);
        path.lineTo(w * 0.75, h * 0.85);
        break;
      case 'S':
        path.moveTo(w * 0.7, h * 0.25);
        path.quadraticBezierTo(w * 0.7, h * 0.15, w * 0.5, h * 0.15);
        path.quadraticBezierTo(w * 0.3, h * 0.15, w * 0.3, h * 0.3);
        path.quadraticBezierTo(w * 0.3, h * 0.45, w * 0.5, h * 0.5);
        path.quadraticBezierTo(w * 0.7, h * 0.55, w * 0.7, h * 0.7);
        path.quadraticBezierTo(w * 0.7, h * 0.85, w * 0.5, h * 0.85);
        path.quadraticBezierTo(w * 0.3, h * 0.85, w * 0.3, h * 0.75);
        break;
      case 'T':
        path.moveTo(w * 0.2, h * 0.15);
        path.lineTo(w * 0.8, h * 0.15);
        path.moveTo(w * 0.5, h * 0.15);
        path.lineTo(w * 0.5, h * 0.85);
        break;
      case 'U':
        path.moveTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.25, h * 0.7);
        path.quadraticBezierTo(w * 0.25, h * 0.85, w * 0.5, h * 0.85);
        path.quadraticBezierTo(w * 0.75, h * 0.85, w * 0.75, h * 0.7);
        path.lineTo(w * 0.75, h * 0.15);
        break;
      case 'V':
        path.moveTo(w * 0.2, h * 0.15);
        path.lineTo(w * 0.5, h * 0.85);
        path.lineTo(w * 0.8, h * 0.15);
        break;
      case 'W':
        path.moveTo(w * 0.15, h * 0.15);
        path.lineTo(w * 0.3, h * 0.85);
        path.lineTo(w * 0.5, h * 0.5);
        path.lineTo(w * 0.7, h * 0.85);
        path.lineTo(w * 0.85, h * 0.15);
        break;
      case 'X':
        path.moveTo(w * 0.2, h * 0.15);
        path.lineTo(w * 0.8, h * 0.85);
        path.moveTo(w * 0.8, h * 0.15);
        path.lineTo(w * 0.2, h * 0.85);
        break;
      case 'Y':
        path.moveTo(w * 0.2, h * 0.15);
        path.lineTo(w * 0.5, h * 0.5);
        path.moveTo(w * 0.8, h * 0.15);
        path.lineTo(w * 0.5, h * 0.5);
        path.lineTo(w * 0.5, h * 0.85);
        break;
      case 'Z':
        path.moveTo(w * 0.25, h * 0.15);
        path.lineTo(w * 0.75, h * 0.15);
        path.lineTo(w * 0.25, h * 0.85);
        path.lineTo(w * 0.75, h * 0.85);
        break;
      default:
        path.moveTo(w * 0.5, h * 0.15);
        path.lineTo(w * 0.2, h * 0.85);
        path.moveTo(w * 0.5, h * 0.15);
        path.lineTo(w * 0.8, h * 0.85);
    }
    return path;
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playSuccess() async {
    if (isMuted) return;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/success.mp3'));
    } catch (_) {}
  }

  void _onFingerMove(Offset finger) {
    if (isTraced) return;
    bool changed = false;
    for (int segIdx = 0; segIdx < pathSegments.length; segIdx++) {
      final seg = pathSegments[segIdx];
      for (int ptIdx = 0; ptIdx < seg.points.length; ptIdx++) {
        if (segmentCoverage[segIdx]!.contains(ptIdx)) continue;
        if ((seg.points[ptIdx] - finger).distance < 25) {
          segmentCoverage[segIdx]!.add(ptIdx);
          changed = true;
        }
      }
    }
    if (changed) {
      setState(() {
        _calcProgress();
        if (traceProgress >= 1.0 && !isTraced) _onCompleted();
      });
    }
  }

  void _calcProgress() {
    int total = 0, covered = 0;
    for (int i = 0; i < pathSegments.length; i++) {
      total += pathSegments[i].points.length;
      covered += segmentCoverage[i]!.length;
    }
    traceProgress = total > 0 ? (covered / total).clamp(0.0, 1.0) : 0.0;
  }

  void _onCompleted() {
    setState(() {
      isTraced = true;
      stars = List.generate(
          30,
              (i) => Offset(
            40 + math.Random().nextDouble() * 240,
            40 + math.Random().nextDouble() * 300,
          ));
    });
    _celebrationController.forward(from: 0);
    _playSuccess();
    if (currentLetterIndex == letters.length - 1) {
      Future.delayed(const Duration(milliseconds: 1500), _showDoneDialog);
    }
  }

  void _nextLetter() {
    if (currentLetterIndex < letters.length - 1) {
      setState(() {
        currentLetterIndex++;
        _saveProgress();
        _initializePath();
        stars = [];
        _celebrationController.reset();
      });
    }
  }

  void _prevLetter() {
    if (currentLetterIndex > 0) {
      setState(() {
        currentLetterIndex--;
        _saveProgress();
        _initializePath();
        stars = [];
        _celebrationController.reset();
      });
    }
  }

  void _resetLetter() {
    setState(() {
      _initializePath();
      stars = [];
      _celebrationController.reset();
    });
  }

  void _showDoneDialog() {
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
              const Text('All 26 Letters!',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text("You've traced all 26 letters!\nAmazing Zapper! ⚡",
                    style: TextStyle(
                        fontSize: 16, color: Colors.white70, height: 1.5),
                    textAlign: TextAlign.center),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _clearProgress();
                        setState(() {
                          currentLetterIndex = 0;
                          _initializePath();
                          stars = [];
                          _celebrationController.reset();
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: _accent.withOpacity(0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Retry',
                          style: TextStyle(
                              color: _accent, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _clearProgress();
                        Navigator.pop(context);
                        Navigator.pop(context);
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
              _buildProgressSection(),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildTracingArea(),
                      if (isTraced) _buildStars(),
                    ],
                  ),
                ),
              ),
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
          _headerBtn(Icons.arrow_back_ios_new, () {
            _saveProgress();
            Navigator.pop(context);
          }),
          const Expanded(
            child: Text('✏️ Trace Letters',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
          _headerBtn(Icons.refresh, _resetLetter),
          const SizedBox(width: 8),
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
          border: Border.all(color: _accent.withOpacity(0.2)),
        ),
        child: Icon(icon, color: Colors.white70, size: 20),
      ),
    );
  }

  Widget _buildProgressSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Letter ${currentLetterIndex + 1}/${letters.length}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white60)),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _accent.withOpacity(0.3)),
                ),
                child: Text(letters[currentLetterIndex],
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: _accent)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(
                    height: 10,
                    color: Colors.white.withOpacity(0.08)),
                FractionallySizedBox(
                  widthFactor: traceProgress,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFFF6B35), Color(0xFFFFCC02)]),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B35).withOpacity(0.5),
                          blurRadius: 8,
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text('${(traceProgress * 100).toInt()}% Complete',
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.5),
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildTracingArea() {
    return GestureDetector(
      onPanStart: (d) {
        if (!isTraced) {
          final box =
          _traceKey.currentContext!.findRenderObject() as RenderBox;
          _onFingerMove(box.globalToLocal(d.globalPosition));
        }
      },
      onPanUpdate: (d) {
        if (!isTraced) {
          final box =
          _traceKey.currentContext!.findRenderObject() as RenderBox;
          _onFingerMove(box.globalToLocal(d.globalPosition));
        }
      },
      child: Container(
        key: _traceKey,
        width: 320,
        height: 380,
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _accent.withOpacity(0.25), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _accent.withOpacity(0.1),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              CustomPaint(
                size: const Size(320, 380),
                painter: ZapTracePainter(
                  pathSegments: pathSegments,
                  segmentCoverage: segmentCoverage,
                  progress: traceProgress,
                  completed: isTraced,
                ),
              ),
              if (traceProgress < 0.05)
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: _accent.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.gesture, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text('Trace the letter!',
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
              if (isTraced)
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFF11998E), Color(0xFF38EF7D)]),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF11998E).withOpacity(0.5),
                            blurRadius: 12,
                          )
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle,
                              color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text('Excellent! ⚡',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStars() {
    return AnimatedBuilder(
      animation: _celebrationController,
      builder: (context, child) {
        return Stack(
          children: stars.map((star) {
            return Positioned(
              left: star.dx,
              top: star.dy - (_celebrationController.value * 120),
              child: Opacity(
                opacity: 1 - _celebrationController.value,
                child: Transform.rotate(
                  angle: _celebrationController.value * 2 * math.pi,
                  child: const Text('⚡', style: TextStyle(fontSize: 24)),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildNavButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: currentLetterIndex > 0 ? _prevLetter : null,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Previous',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: currentLetterIndex > 0
                    ? const Color(0xFF16213E)
                    : Colors.white.withOpacity(0.03),
                foregroundColor: currentLetterIndex > 0
                    ? Colors.white
                    : Colors.white30,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: currentLetterIndex > 0
                        ? _accent.withOpacity(0.4)
                        : Colors.white12,
                  ),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ElevatedButton.icon(
              onPressed:
              currentLetterIndex < letters.length - 1 ? _nextLetter : null,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Next',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                currentLetterIndex < letters.length - 1
                    ? _accent
                    : Colors.white.withOpacity(0.03),
                foregroundColor: currentLetterIndex < letters.length - 1
                    ? Colors.white
                    : Colors.white30,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PathSegment {
  final List<Offset> points;
  PathSegment({required this.points});
}

class ZapTracePainter extends CustomPainter {
  final List<PathSegment> pathSegments;
  final Map<int, Set<int>> segmentCoverage;
  final double progress;
  final bool completed;

  ZapTracePainter({
    required this.pathSegments,
    required this.segmentCoverage,
    required this.progress,
    required this.completed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int segIdx = 0; segIdx < pathSegments.length; segIdx++) {
      final seg = pathSegments[segIdx];
      final covered = segmentCoverage[segIdx] ?? {};

      // Guide
      final guidePath = Path();
      if (seg.points.isNotEmpty) {
        guidePath.moveTo(seg.points[0].dx, seg.points[0].dy);
        for (int i = 1; i < seg.points.length; i++) {
          guidePath.lineTo(seg.points[i].dx, seg.points[i].dy);
        }
      }
      canvas.drawPath(
          guidePath,
          Paint()
            ..color = Colors.white.withOpacity(0.1)
            ..strokeWidth = 14
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);

      if (covered.isNotEmpty) {
        List<List<int>> groups = [];
        List<int> current = [];
        for (int idx in (covered.toList()..sort())) {
          if (current.isEmpty || idx == current.last + 1) {
            current.add(idx);
          } else {
            if (current.isNotEmpty) groups.add(List.from(current));
            current = [idx];
          }
        }
        if (current.isNotEmpty) groups.add(current);

        for (var group in groups) {
          if (group.isEmpty) continue;
          final tracedPath = Path();
          tracedPath.moveTo(
              seg.points[group[0]].dx, seg.points[group[0]].dy);
          for (int i = 1; i < group.length; i++) {
            final idx = group[i];
            if (idx < seg.points.length) {
              tracedPath.lineTo(seg.points[idx].dx, seg.points[idx].dy);
            }
          }

          // Glow
          canvas.drawPath(
              tracedPath,
              Paint()
                ..shader = const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFFCC02)],
                ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
                ..strokeWidth = 22
                ..style = PaintingStyle.stroke
                ..strokeCap = StrokeCap.round
                ..maskFilter =
                const MaskFilter.blur(BlurStyle.normal, 6));

          // Main trace
          canvas.drawPath(
              tracedPath,
              Paint()
                ..shader = const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFFCC02)],
                ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
                ..strokeWidth = 16
                ..style = PaintingStyle.stroke
                ..strokeCap = StrokeCap.round
                ..strokeJoin = StrokeJoin.round);
        }
      }
    }

    if (completed) {
      for (final seg in pathSegments) {
        if (seg.points.isEmpty) continue;
        final fillPath = Path();
        fillPath.moveTo(seg.points[0].dx, seg.points[0].dy);
        for (int i = 1; i < seg.points.length; i++) {
          fillPath.lineTo(seg.points[i].dx, seg.points[i].dy);
        }
        canvas.drawPath(
            fillPath,
            Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
              ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
              ..strokeWidth = 18
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ZapTracePainter old) =>
      old.progress != progress ||
          old.completed != completed ||
          old.segmentCoverage != segmentCoverage;
}