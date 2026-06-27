import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const ChromaBlitzApp());
}

class ChromaBlitzApp extends StatelessWidget {
  const ChromaBlitzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          brightness: Brightness.light,
        ),
      ),
      home: const GameController(),
    );
  }
}

enum GameStage { menu, settings, ready, countdown, memorize, guessing, result, winner }
enum GameMode { solo, duel }

class GameController extends StatefulWidget {
  const GameController({super.key});

  @override
  State<GameController> createState() => _GameControllerState();
}

class _GameControllerState extends State<GameController> {
  GameStage _stage = GameStage.menu;
  GameMode _mode = GameMode.solo;
  int _totalRounds = 1;
  int _currentRound = 1;
  int _currentPlayer = 1;

  HSVColor _targetColor = const HSVColor.fromAHSV(1.0, 0, 1.0, 1.0);
  HSVColor _playerColor = const HSVColor.fromAHSV(1.0, 180.0, 0.5, 0.5);

  double _lastScore = 0.0;
  final Map<int, List<double>> _scores = {1: [], 2: []};

  void _startGame(int rounds) {
    setState(() {
      _totalRounds = rounds;
      _currentRound = 1;
      _currentPlayer = 1;
      _scores[1] = [];
      _scores[2] = [];
      _stage = GameStage.ready;
    });
  }

  void _goToReady() => setState(() => _stage = GameStage.ready);
  void _startCountdown() => setState(() => _stage = GameStage.countdown);

  void _startMemorize() {
    final random = Random();
    _targetColor = HSVColor.fromAHSV(
      1.0,
      random.nextDouble() * 360,
      0.3 + random.nextDouble() * 0.7,
      0.3 + random.nextDouble() * 0.7,
    );
    _playerColor = const HSVColor.fromAHSV(1.0, 180.0, 0.5, 0.5);
    setState(() => _stage = GameStage.memorize);
  }

  void _startGuessing() => setState(() => _stage = GameStage.guessing);

  void _submitGuess() {
    double hDiff = (_targetColor.hue - _playerColor.hue).abs() / 360;
    if (hDiff > 0.5) hDiff = 1.0 - hDiff;
    double sDiff = (_targetColor.saturation - _playerColor.saturation).abs();
    double vDiff = (_targetColor.value - _playerColor.value).abs();

    double totalDiff = (hDiff * 0.6) + (sDiff * 0.2) + (vDiff * 0.2); 
    _lastScore = max(0, 100 - (totalDiff * 100));
    _scores[_currentPlayer]!.add(_lastScore);

    setState(() => _stage = GameStage.result);
  }

  void _nextTurn() {
    if (_mode == GameMode.solo) {
      if (_currentRound < _totalRounds) {
        setState(() {
          _currentRound++;
          _goToReady();
        });
      } else {
        setState(() => _stage = GameStage.winner);
      }
    } else {
      if (_currentPlayer == 1) {
        setState(() {
          _currentPlayer = 2;
          _goToReady();
        });
      } else {
        if (_currentRound < _totalRounds) {
          setState(() {
            _currentRound++;
            _currentPlayer = 1;
            _goToReady();
          });
        } else {
          setState(() => _stage = GameStage.winner);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: _buildStageContent(),
    );
  }

  Widget _buildStageContent() {
    switch (_stage) {
      case GameStage.menu: return _buildMenu();
      case GameStage.settings: return _buildSettings();
      case GameStage.ready: return _buildReady();
      case GameStage.countdown: return _buildCountdown();
      case GameStage.memorize: return _buildMemorize();
      case GameStage.guessing: return _buildGuessing();
      case GameStage.result: return _buildResult();
      case GameStage.winner: return _buildWinner();
    }
  }

  Widget _buildMenu() {
    return Scaffold(
      key: const ValueKey('menu'),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE0F7FA), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.cyan.withOpacity(0.2), blurRadius: 30, spreadRadius: 10)
                ],
              ),
              child: const Icon(Icons.palette_rounded, size: 80, color: Colors.cyan),
            ),
            const SizedBox(height: 30),
            const Text("CHROMA BLITZ", 
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: 2, color: Color(0xFF263238))),
            const Text("TEST YOUR COLOR INSTINCT", 
              style: TextStyle(fontSize: 14, letterSpacing: 4, color: Colors.cyan, fontWeight: FontWeight.bold)),
            const SizedBox(height: 80),
            _lobbyButton("SOLO CLASSIC", () {
              setState(() {
                _mode = GameMode.solo;
                _stage = GameStage.settings;
              });
            }),
            const SizedBox(height: 20),
            _lobbyButton("DUO DUEL", () {
              setState(() {
                _mode = GameMode.duel;
                _stage = GameStage.settings;
              });
            }, isDuel: true),
          ],
        ),
      ),
    );
  }

  Widget _lobbyButton(String text, VoidCallback onTap, {bool isDuel = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 280,
        height: 70,
        decoration: BoxDecoration(
          color: isDuel ? Colors.cyan : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.cyan, width: 2),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
          ],
        ),
        child: Center(
          child: Text(text, 
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: isDuel ? Colors.white : Colors.cyan)),
        ),
      ),
    );
  }

  Widget _buildSettings() {
    return Scaffold(
      key: const ValueKey('settings'),
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black), 
          onPressed: () => setState(() => _stage = GameStage.menu)
        )
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_mode == GameMode.solo ? "SOLO MODE" : "DUO DUEL", 
              style: const TextStyle(fontSize: 20, color: Colors.cyan, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("SELECT ROUNDS", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [1, 3, 5].map((r) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: InkWell(
                  onTap: () => _startGame(r),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 85, height: 85,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.cyan, width: 3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(child: Text("$r", style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.cyan))),
                  ),
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReady() {
    return _AutoReadyScreen(
      player: _currentPlayer, 
      onReady: _startCountdown,
      isSolo: _mode == GameMode.solo,
    );
  }

  Widget _buildCountdown() {
    return _CountdownScreen(onFinished: _startMemorize);
  }

  Widget _buildMemorize() {
    return _MemorizeScreen(
      key: const ValueKey('memorize'),
      color: _targetColor.toColor(), 
      round: "$_currentRound/$_totalRounds",
      onFinished: _startGuessing
    );
  }

  Widget _buildGuessing() {
    return Scaffold(
      key: const ValueKey('guessing'),
      body: Stack(
        children: [
          Container(color: _playerColor.toColor()),
          TweenAnimationBuilder<Offset>(
            tween: Tween(begin: const Offset(-1.2, 0), end: Offset.zero),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, offset, child) => FractionalTranslation(translation: offset, child: child),
            child: Container(
              width: 110,
              padding: const EdgeInsets.fromLTRB(15, 60, 0, 60),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.black.withOpacity(0.3), Colors.transparent], begin: Alignment.centerLeft, end: Alignment.centerRight),
              ),
              child: Column(
                children: [
                  _verticalSlider(
                    value: _playerColor.hue, min: 0, max: 360,
                    gradient: [Colors.red, Colors.yellow, Colors.green, Colors.cyan, Colors.blue, const Color(0xFFFF00FF), Colors.red],
                    onChanged: (v) => setState(() => _playerColor = _playerColor.withHue(v)),
                  ),
                  _verticalSlider(
                    value: _playerColor.saturation, min: 0, max: 1,
                    gradient: [Colors.white, _playerColor.withSaturation(1).toColor()],
                    onChanged: (v) => setState(() => _playerColor = _playerColor.withSaturation(v)),
                  ),
                  _verticalSlider(
                    value: _playerColor.value, min: 0, max: 1,
                    gradient: [Colors.black, Colors.white],
                    onChanged: (v) => setState(() => _playerColor = _playerColor.withValue(v)),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 60, left: 20, right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("ROUND $_currentRound/$_totalRounds", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                if (_mode == GameMode.duel)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20)),
                    child: Text("PLAYER $_currentPlayer", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
          Positioned(
            bottom: 40, right: 30,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _dragInfo("HUE", "${_playerColor.hue.toInt()}°"),
                _dragInfo("SAT", "${(_playerColor.saturation * 100).toInt()}%"),
                _dragInfo("VAL", "${(_playerColor.value * 100).toInt()}%"),
                const SizedBox(height: 25),
                FloatingActionButton.large(
                  backgroundColor: Colors.white,
                  onPressed: _submitGuess,
                  child: const Icon(Icons.check, color: Colors.black, size: 45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dragInfo(String label, String val) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
      child: Text("$label: $val", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
    );
  }

  Widget _verticalSlider({required double value, required double min, required double max, required List<Color> gradient, required ValueChanged<double> onChanged}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Container(
          width: 32,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradient, begin: Alignment.bottomCenter, end: Alignment.topCenter),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white24),
          ),
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 32,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 16),
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
              thumbColor: Colors.white,
            ),
            child: RotatedBox(quarterTurns: 3, child: Slider(value: value, min: min, max: max, onChanged: onChanged)),
          ),
        ),
      ),
    );
  }

  Widget _buildResult() {
    return Scaffold(
      key: const ValueKey('result'),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: _playerColor.toColor(),
              child: Stack(
                children: [
                  Positioned(top: 80, right: 30, child: Text("${_lastScore.toStringAsFixed(2)}%", style: const TextStyle(fontSize: 85, fontWeight: FontWeight.w900, color: Colors.white))),
                  const Positioned(top: 170, right: 40, child: Text("ACCURACY", style: TextStyle(fontSize: 20, letterSpacing: 5, color: Colors.white70))),
                  Positioned(bottom: 30, left: 25, child: Text("YOUR SELECTION\nH:${_playerColor.hue.toInt()} S:${(_playerColor.saturation * 100).toInt()} B:${(_playerColor.value * 100).toInt()}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: _targetColor.toColor(),
              child: Stack(
                children: [
                  Positioned(bottom: 30, left: 25, child: Text("TARGET COLOR\nH${_targetColor.hue.toInt()} S${(_targetColor.saturation * 100).toInt()} B${(_targetColor.value * 100).toInt()}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  Positioned(bottom: 40, right: 30, child: FloatingActionButton(backgroundColor: Colors.white, onPressed: _nextTurn, child: const Icon(Icons.arrow_forward, color: Colors.black))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWinner() {
    double p1Avg = _scores[1]!.isEmpty ? 0 : _scores[1]!.reduce((a, b) => a + b) / _scores[1]!.length;
    double p2Avg = _scores[2]!.isEmpty ? 0 : _scores[2]!.reduce((a, b) => a + b) / _scores[2]!.length;
    
    String title = _mode == GameMode.solo ? "YOUR SCORE" : "THE WINNER";
    String resultText = _mode == GameMode.solo 
        ? "${p1Avg.toStringAsFixed(2)}%" 
        : (p1Avg > p2Avg ? "PLAYER 1" : (p2Avg > p1Avg ? "PLAYER 2" : "DRAW"));

    return Scaffold(
      key: const ValueKey('winner'),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFE0F7FA), Colors.white], begin: Alignment.topCenter, end: Alignment.bottomCenter)
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_mode == GameMode.solo ? Icons.stars_rounded : Icons.emoji_events, size: 120, color: Colors.amber),
            const SizedBox(height: 20),
            Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF263238))),
            Text(resultText, style: const TextStyle(fontSize: 54, color: Colors.cyan, fontWeight: FontWeight.bold)),
            const SizedBox(height: 60),
            if (_mode == GameMode.duel) ...[
              _finalScoreTile("PLAYER 1", p1Avg, p1Avg >= p2Avg),
              const SizedBox(height: 15),
              _finalScoreTile("PLAYER 2", p2Avg, p2Avg >= p1Avg),
            ],
            const SizedBox(height: 80),
            _lobbyButton("BACK TO HOME", () => setState(() => _stage = GameStage.menu)),
          ],
        ),
      ),
    );
  }

  Widget _finalScoreTile(String name, double score, bool isWinner) {
    return Container(
      width: 300,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      decoration: BoxDecoration(
        color: isWinner ? Colors.cyan.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.cyan, width: isWinner ? 2 : 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: TextStyle(fontSize: 18, fontWeight: isWinner ? FontWeight.bold : FontWeight.normal)),
          Text("${score.toStringAsFixed(2)}%", style: const TextStyle(fontSize: 22, color: Colors.cyan, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _AutoReadyScreen extends StatefulWidget {
  final int player;
  final VoidCallback onReady;
  final bool isSolo;
  const _AutoReadyScreen({required this.player, required this.onReady, required this.isSolo});

  @override
  State<_AutoReadyScreen> createState() => _AutoReadyScreenState();
}

class _AutoReadyScreenState extends State<_AutoReadyScreen> {
  int _timeLeft = 10;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) setState(() => _timeLeft--); else { _timer?.cancel(); widget.onReady(); }
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(widget.isSolo ? "GET READY" : "PLAYER ${widget.player}", 
              style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: Color(0xFF263238))),
            if (!widget.isSolo) const Text("PREPARE TO DUEL", style: TextStyle(fontSize: 20, color: Colors.cyan, fontWeight: FontWeight.bold)),
            const SizedBox(height: 80),
            InkWell(
              onTap: () { _timer?.cancel(); widget.onReady(); },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                decoration: BoxDecoration(border: Border.all(color: Colors.cyan, width: 3), borderRadius: BorderRadius.circular(40)),
                child: const Text("READY", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.cyan)),
              ),
            ),
            const SizedBox(height: 40),
            Text("AUTO START IN $_timeLeft...", style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _CountdownScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const _CountdownScreen({required this.onFinished});
  @override
  State<_CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<_CountdownScreen> {
  int _count = 3;
  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 1), (t) {
      if (_count > 1) setState(() => _count--); else { t.cancel(); widget.onFinished(); }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text("$_count", style: const TextStyle(fontSize: 160, fontWeight: FontWeight.w900, color: Colors.cyan))));
  }
}

class _MemorizeScreen extends StatefulWidget {
  final Color color;
  final String round;
  final VoidCallback onFinished;
  const _MemorizeScreen({super.key, required this.color, required this.round, required this.onFinished});
  @override
  State<_MemorizeScreen> createState() => _MemorizeScreenState();
}

class _MemorizeScreenState extends State<_MemorizeScreen> {
  int _timeLeft = 5;
  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 1) setState(() => _timeLeft--); else { t.cancel(); widget.onFinished(); }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.color,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("ROUND ${widget.round}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white, shadows: [Shadow(blurRadius: 10, color: Colors.black26)])),
            const SizedBox(height: 60),
            Text("$_timeLeft", style: const TextStyle(fontSize: 150, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 20),
            const Text("MEMORIZE THE COLOR", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
          ],
        ),
      ),
    );
  }
}
