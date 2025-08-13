import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final List<String> compliments = [
    'Ты моя звёздочка! 🌟',
    'Твоя улыбка — мой свет! 😊',
    'Ты делаешь мир лучше! 💖',
    'Моя любовь к тебе бесконечна! 💕',
    'Ты — моё счастье! ✨',
  ];

  String currentCompliment = '';

  @override
  void initState() {
    super.initState();
    currentCompliment = compliments[Random().nextInt(compliments.length)];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 140.0,
        backgroundColor: const Color(0xFFC9A0DC),
        elevation: 4,
        centerTitle: true,
        title: Column(
          children: [
            const Icon(
              Icons.favorite,
              color: Colors.white,
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              'Привет, 😘',
              style: const TextStyle(
                fontFamily: 'Pacifico',
                fontSize: 24,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              currentCompliment,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white70,
                fontFamily: 'Roboto',
              ),
              textAlign: TextAlign.center,
              semanticsLabel: 'Комплимент: $currentCompliment',
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF3E5F5), Color(0xFFE1BEE7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              Center(
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'До нашей встречи осталось 😻:',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF6A1B9A),
                            fontFamily: 'Roboto',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        CountdownText(targetDate: DateTime.utc(2025, 08, 28, 11, 59, 59)),
                        const SizedBox(height: 20),
                        const Icon(
                          Icons.favorite,
                          color: Colors.pinkAccent,
                          size: 36,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          label: 'Сообщение для тебя: Хочу чтобы ты себя не чувствовала одна, поэтому специально для тебя, баночка с пожеланиями на каждый день. Я тебя люблю! Не скучай, пожалуйста!',
                          child: const Text(
                            'Хочу чтобы ты себя не чувствовала одна, поэтому специально для тебя, баночка с пожеланиями на каждый день. Я тебя люблю! Не скучай, пожалуйста!',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF8E24AA),
                              height: 1.5,
                              fontFamily: 'Roboto',
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Icon(
                          Icons.favorite,
                          color: Colors.pinkAccent,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              JarOfWishes(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class JarOfWishes extends StatefulWidget {
  const JarOfWishes({super.key});

  @override
  State<JarOfWishes> createState() => _JarOfWishesState();
}

class _JarOfWishesState extends State<JarOfWishes> with SingleTickerProviderStateMixin {
  final List<String> wishes = [
    'Ты моё солнышко, которое согревает каждый понедельник! 🌞',
    'Твоя улыбка делает вторник самым ярким днём! 😊',
    'В среду я думаю только о тебе, моя любовь! 💖',
    'Четверг прекрасен, потому что ты рядом в моём сердце! 💕',
    'Пятница — день, чтобы мечтать о тебе ещё больше! ✨',
    'Ты делаешь мои субботы волшебными, моя принцесса! 🧚',
    'Воскресенье — время любить тебя ещё сильнее! 😘',
  ];

  String? currentWish;
  DateTime? lastTapDate;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _loadLastTapDate();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadLastTapDate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDate = prefs.getString('lastTapDate');
      if (savedDate != null) {
        setState(() {
          lastTapDate = DateTime.parse(savedDate);
        });
        debugPrint('Loaded last tap date: $lastTapDate');
      } else {
        debugPrint('No last tap date found');
      }
    } catch (e) {
      debugPrint('Error loading SharedPreferences: $e');
    }
  }

  Future<void> _saveLastTapDate(DateTime date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastTapDate', date.toIso8601String());
      setState(() {
        lastTapDate = date;
      });
      debugPrint('Saved last tap date: $date');
    } catch (e) {
      debugPrint('Error saving SharedPreferences: $e');
    }
  }

  void _showWishDialog(BuildContext context) async {
    debugPrint('Jar tapped at ${DateTime.now()}');
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 100);
    }
    _controller.forward().then((_) => _controller.reverse());

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastTap = lastTapDate != null
        ? DateTime(lastTapDate!.year, lastTapDate!.month, lastTapDate!.day)
        : null;

    if (lastTap == null || today.isAfter(lastTap)) {
      final weekday = now.weekday % 7; // 0 (Monday) to 6 (Sunday)
      setState(() {
        currentWish = wishes[weekday];
        lastTapDate = now;
      });
      await _saveLastTapDate(now);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Твоё пожелание на сегодня 💌',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6A1B9A),
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
          content: Text(
            currentWish!,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF8E24AA),
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                debugPrint('Dialog closed');
                Navigator.pop(context);
              },
              child: const Text(
                'Закрыть',
                style: TextStyle(
                  color: Color(0xFF8E24AA),
                  fontFamily: 'Roboto',
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Упс! 😺',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6A1B9A),
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Ты уже получила пожелание на сегодня! Возвращайся завтра! 💕',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF8E24AA),
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                debugPrint('Dialog closed');
                Navigator.pop(context);
              },
              child: const Text(
                'Закрыть',
                style: TextStyle(
                  color: Color(0xFF8E24AA),
                  fontFamily: 'Roboto',
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Банка с пожеланиями для тебя 💕',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6A1B9A),
                  fontFamily: 'Roboto',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => _showWishDialog(context),
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Semantics(
                    label: 'Нажми, чтобы получить пожелание на сегодня',
                    child: Image.asset(
                      'assets/jar.png',
                      height: 150,
                      width: 150,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 150,
                        width: 150,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Center(
                          child: Text(
                            'Тут будет банка',
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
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
}

class CountdownText extends StatefulWidget {
  final DateTime targetDate;
  const CountdownText({super.key, required this.targetDate});

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  late Timer _timer;
  Duration remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    remainingTime = widget.targetDate.difference(DateTime.now().toUtc());
    if (!remainingTime.isNegative) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          remainingTime = widget.targetDate.difference(DateTime.now().toUtc());
          if (remainingTime.isNegative) {
            _timer.cancel();
            remainingTime = Duration.zero;
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTime(Duration duration) {
    if (duration.isNegative || duration == Duration.zero) {
      return 'Момент наступил!';
    }
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    return '$days дней\n$hours ч : $minutes м : $seconds с';
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: remainingTime.isNegative || remainingTime == Duration.zero
          ? 'Момент наступил!'
          : 'Осталось ${remainingTime.inDays} дней, ${remainingTime.inHours % 24} часов, ${remainingTime.inMinutes % 60} минут, ${remainingTime.inSeconds % 60} секунд',
      child: Text(
        _formatTime(remainingTime),
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Color(0xFF8E24AA),
          height: 1.5,
          fontFamily: 'Roboto',
        ),
        textAlign: TextAlign.center,
        textScaler: const TextScaler.linear(1.0),
      ),
    );
  }
}