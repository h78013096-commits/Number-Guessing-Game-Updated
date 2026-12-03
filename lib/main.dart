
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'database/database_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NumberGuessingApp());
}

// COLORS

const purple = Color(0xFF32108F);
const violet = Color(0xFF7928D8);
const deepPurple = Color(0xFF19065C);
const gold = Color(0xFFFFD32A);

// ================= MAIN APP =================

// ================= MAIN APP =================

final ValueNotifier<ThemeMode> appTheme =
    ValueNotifier(ThemeMode.light);

class NumberGuessingApp extends StatelessWidget {
  const NumberGuessingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appTheme,
      builder: (context, currentTheme, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Number Guessing Game',
          themeMode: currentTheme,

          theme: ThemeData(
            brightness: Brightness.light,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: violet,
              brightness: Brightness.light,
            ),
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: violet,
              brightness: Brightness.dark,
            ),
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}

// ================= BACKGROUND =================

// ================= BACKGROUND =================

BoxDecoration gameBackground() {
  final isDark = appTheme.value == ThemeMode.dark;

  return BoxDecoration(
    gradient: LinearGradient(
      colors: isDark
          ? const [
              Color(0xFF10005B),
              Color(0xFF3210A2),
              Color(0xFF6B20D8),
            ]
          : const [
              Color(0xFFEDE7FF),
              Color(0xFFD8C8FF),
              Color(0xFFF9F5FF),
            ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
}


TextStyle titleStyle(double size) {
  return TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w900,
    color: Colors.white,
    shadows: const [
      Shadow(
        color: Color(0xFF21004D),
        blurRadius: 5,
        offset: Offset(2, 4),
      ),
    ],
  );
}

// ================= SPLASH SCREEN =================

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: gameBackground(),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.workspace_premium,
                    color: gold,
                    size: 75,
                  ),

                  Text(
                    'Number',
                    style: titleStyle(43),
                  ),

                  Text(
                    'GUESSING',
                    style: titleStyle(48).copyWith(
                      color: gold,
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 35,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: violet,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFB77AFF),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      'GAME',
                      style: titleStyle(36),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Guess the Hidden Number!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A159D),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: violet,
                        width: 3,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.card_giftcard,
                          color: gold,
                          size: 95,
                        ),
                        Text(
                          '?',
                          style: titleStyle(55).copyWith(
                            color: gold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Find the number between 1 and 100!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 35),

                  SizedBox(
                    width: 280,
                    height: 65,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GameScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.play_arrow_rounded,
                        size: 32,
                      ),
                      label: const Text(
                        'START GAME',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: const Color(0xFF4A1800),
                        shape: const StadiumBorder(),
                        elevation: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================= GAME SCREEN =================

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final controller = TextEditingController();
  final random = Random();

  Timer? guessTimer;

  late int secretNumber;

  int attempts = 0;
  int score = 100;

  bool isWon = false;
  bool isChecking = false;

  String message = 'Think Smart! Guess Right!';

  String? lastCheckedGuess;

  @override
  void initState() {
    super.initState();

    secretNumber = random.nextInt(100) + 1;
  }

  // ================= AUTOMATIC CHECK =================

  void autoCheckGuess(String value) {
    guessTimer?.cancel();

    if (isWon) return;

    if (value.isEmpty) {
      setState(() {
        isChecking = false;
        message = 'Think Smart! Guess Right!';
        lastCheckedGuess = null;
      });
      return;
    }

    if (value == lastCheckedGuess) return;

    setState(() {
      isChecking = true;
      message = 'Checking your guess...';
    });

    guessTimer = Timer(
      const Duration(milliseconds: 800),
      () {
        if (!mounted || isWon) return;

        if (controller.text == value) {
          checkGuess(value);
        }
      },
    );
  }

  // ================= CHECK GUESS =================

  Future<void> checkGuess(String value) async {
    if (!mounted || isWon) return;

    final guess = int.tryParse(value.trim());

    if (guess == null || guess < 1 || guess > 100) {
      setState(() {
        isChecking = false;
        message = 'Enter a number between 1 and 100!';
      });
      return;
    }

    lastCheckedGuess = value;

    String result = '';
    setState(() {
      isChecking = false;
      attempts++;

      if (guess == secretNumber) {
        result = 'Correct';
        isWon = true;
        message = 'Congratulations! You guessed it!';
      } else if (guess < secretNumber) {
        result = 'Too Low';
        score = max(0, score - 10);
        message = 'Too Low! Try a higher number.';
      } else {
        result = 'Too High';
        score = max(0, score - 10);
        message = 'Too High! Try a lower number.';
      }
    });

    try {
      await DatabaseHelper.instance.insertGuess(
        guess,
        result,
      );
    } catch (e) {
      debugPrint('Database Error: $e');
    }
  }

  // ================= RESET GAME =================

  void resetGame() {
    guessTimer?.cancel();

    setState(() {
      secretNumber = random.nextInt(100) + 1;

      attempts = 0;
      score = 100;

      isWon = false;
      isChecking = false;

      message = 'Think Smart! Guess Right!';

      lastCheckedGuess = null;

      controller.clear();
    });
  }

  // ================= GET HINT =================

  void getHint() {
    if (isWon) return;

    setState(() {
      if (secretNumber <= 50) {
        message = 'Hint: Hidden number is between 1 and 50!';
      } else {
        message = 'Hint: Hidden number is between 51 and 100!';
      }
    });
  }

  @override
  void dispose() {
    guessTimer?.cancel();
    controller.dispose();
    super.dispose();
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: gameBackground(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                // TOP BAR

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
    IconButton(
      onPressed: () {
        guessTimer?.cancel();

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const SplashScreen(),
          ),
          (route) => false,
        );
      },
      icon: const Icon(
        Icons.home,
        color: Colors.white,
        size: 30,
      ),
      style: IconButton.styleFrom(
        backgroundColor: violet,
      ),
    ),

    // LIGHT / DARK THEME TOGGLE
    ValueListenableBuilder<ThemeMode>(
      valueListenable: appTheme,
      builder: (context, currentTheme, child) {
        final isDark = currentTheme == ThemeMode.dark;

        return IconButton(
          onPressed: () {
            setState(() {
            appTheme.value =
            isDark ? ThemeMode.light : ThemeMode.dark;
            });
          },
          icon: Icon(
            isDark ? Icons.dark_mode : Icons.light_mode,
            color: Colors.white,
            size: 28,
          ),
          tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          style: IconButton.styleFrom(
            backgroundColor: violet,
          ),
        );
      },
    ),

    Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: deepPurple,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: violet,
          width: 3,
        ),
      ),
      child: Text(
        '🎯 Attempts: $attempts',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  ],
),

                const SizedBox(height: 20),

                // GAME TITLE

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFB85B19),
                        Color(0xFFFFB04A),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: gold,
                      width: 4,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'NUMBER',
                        style: titleStyle(34),
                      ),
                      Text(
                        'GUESSING GAME',
                        textAlign: TextAlign.center,
                        style: titleStyle(36).copyWith(
                          color: gold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // NUMBER RANGE

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: violet,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFD4A8FF),
                      width: 3,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Guess the number between',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        '1 to 100',
                        style: titleStyle(39).copyWith(
                          color: gold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // INPUT FIELD

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5E8FF),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'ENTER YOUR GUESS:',
                        style: TextStyle(
                          color: deepPurple,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: controller,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        enabled: !isWon,
                        maxLength: 3,

                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],

                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: deepPurple,
                        ),

                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Enter 1 - 100',
                          filled: true,
                          fillColor: Colors.white,

                          contentPadding:
                              const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 15,
                          ),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: violet,
                              width: 3,
                            ),
                          ),

                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: violet,
                              width: 3,
                            ),
                          ),

                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: gold,
                              width: 3,
                            ),
                          ),
                        ),

                        onChanged: autoCheckGuess,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // CHECKING INDICATOR

                if (isChecking)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5E8FF),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: violet,
                        width: 2,
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 28,
                          width: 28,
                          child: CircularProgressIndicator(
                            color: violet,
                            strokeWidth: 4,
                          ),
                        ),

                        SizedBox(width: 15),

                        Text(
                          'Checking...',
                          style: TextStyle(
                            color: deepPurple,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                // RESULT MESSAGE

                if (!isChecking)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isWon
                          ? const Color(0xFFC9FFD8)
                          : const Color(0xFFF5E8FF),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isWon ? Colors.green : violet,
                        width: 3,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          isWon
                              ? Icons.check_circle
                              : Icons.lightbulb,
                          color: isWon ? Colors.green : violet,
                          size: 45,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isWon
                                ? Colors.green.shade900
                                : deepPurple,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),

                        if (isWon)
                          const Text(
                            'You guessed the number! 🎉',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                // SCORE AND ATTEMPTS

                Row(
                  children: [
                    Expanded(
                      child: statCard('⭐ SCORE', '$score'),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: statCard(
                        '🎯 ATTEMPTS',
                        '$attempts',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // RESET AND HISTORY

                Row(
                  children: [
                    Expanded(
                      child: gameButton(
                        'RESET',
                        Icons.refresh,
                        resetGame,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: gameButton(
                        'HISTORY',
                        Icons.history,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HistoryScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // HINT BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: isWon ? null : getHint,
                    icon: const Icon(
                      Icons.lightbulb,
                      color: gold,
                    ),
                    label: const Text(
                      'GET A HINT',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: violet,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

                // PLAY AGAIN

                if (isWon) ...[
                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: resetGame,
                      icon: const Icon(Icons.replay),
                      label: const Text(
                        'PLAY AGAIN',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: deepPurple,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= STAT CARD =================

  Widget statCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF3D168D),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: violet,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,
            style: titleStyle(27).copyWith(
              color: gold,
            ),
          ),
        ],
      ),
    );
  }

  // ================= GAME BUTTON =================

  Widget gameButton(
    String text,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      height: 55,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: violet,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}

// ================= HISTORY SCREEN =================

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Map<String, dynamic>>> historyFuture;

  @override
  void initState() {
    super.initState();
    historyFuture = DatabaseHelper.instance.getGuesses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: gameBackground(),
        child: SafeArea(
          child: Column(
            children: [
              // HISTORY HEADER

              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 30,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: violet,
                      ),
                    ),

                    const Spacer(),

                    Text(
                      'HISTORY',
                      style: titleStyle(30),
                    ),

                    const Spacer(),

                    const SizedBox(width: 45),
                  ],
                ),
              ),

              const Text(
                'Your Previous Game Results',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // HISTORY DATA

              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: historyFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: gold,
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Unable to load history',
                          style: TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      );
                    }

                    final items = snapshot.data ?? [];

                    if (items.isEmpty) {
                      return const Center(
                        child: Text(
                          'No guesses yet!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];

                        final result = '${item['result']}';

                        final correct =
                            result.toLowerCase() == 'correct';

                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: correct
                                ? const Color(0xFFC9FFD8)
                                : const Color(0xFFF6E9FF),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Guess: ${item['number']}',
                                  style: const TextStyle(
                                    color: deepPurple,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),

                              Icon(
                                correct
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: correct
                                    ? Colors.green
                                    : Colors.red,
                              ),

                              const SizedBox(width: 8),

                              Text(
                                result,
                                style: TextStyle(
                                  color: correct
                                      ? Colors.green.shade900
                                      : Colors.red.shade700,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // BACK BUTTON

              Padding(
                padding: const EdgeInsets.all(22),
                child: SizedBox(
                  width: 260,
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text(
                      'BACK TO GAME',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: violet,
                      foregroundColor: Colors.white,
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
