import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class LetterQuizPage extends StatefulWidget {
  const LetterQuizPage({super.key});

  @override
  State<LetterQuizPage> createState() => _LetterQuizPageState();
}

class _LetterQuizPageState extends State<LetterQuizPage> {
  //final supabase = Supabase.instance.client;
  final player = AudioPlayer();

  Map<String, dynamic>? currentQuestion;
  List<String> shuffledOptions = [];
  bool isLoading = true;
  String? selectedAnswer;
  bool? isCorrect;

  int correctAnswered = 0;
  int totalAnswered = 0;

  @override
  void initState() {
    super.initState();
    fetchAndPickQuestion();
  }

  Future<List<Map<String, dynamic>>> loadJsonQuizData() async {
    final String jsonString = await rootBundle.loadString(
      'dulieu/letters_quiz.json',
    );
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return List<Map<String, dynamic>>.from(jsonList);
  }

  Future<void> fetchAndPickQuestion() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await loadJsonQuizData();

      if (data.isEmpty) {
        setState(() {
          isLoading = false;
          currentQuestion = null;
          shuffledOptions = [];
        });
        return;
      }

      data.shuffle();
      final randomQuestion = data.first;

      List<String> options = [
        randomQuestion['option1'] as String,
        randomQuestion['option2'] as String,
        randomQuestion['option3'] as String,
        randomQuestion['option4'] as String,
      ];

      options.shuffle();

      setState(() {
        currentQuestion = randomQuestion;
        shuffledOptions = options;
        selectedAnswer = null;
        isCorrect = null;
        isLoading = false;
      });
    } catch (e) {
      print('Lỗi đọc JSON: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  void checkAnswer(String answer) {
    final correct = currentQuestion?['correct_answer'] as String?;
    if (correct == null) return;

    setState(() {
      selectedAnswer = answer;
      isCorrect = answer == correct;
      totalAnswered++;
      if (isCorrect == true) {
        correctAnswered++;
      }
    });
  }

  /*Future<void> playAudio() async {
    final url = currentQuestion?['audio_url'] as String?;
    if (url != null && url.isNotEmpty) {
      try {
        await player.setUrl(url);
        await player.play();
      } catch (e) {
        print('Lỗi phát audio: $e');
      }
    }
  }
*/

  Future<void> playAudio() async {
    final assetPath = currentQuestion?['audio_url'] as String?;
    if (assetPath != null && assetPath.isNotEmpty) {
      try {
        await player.setAsset(assetPath);
        await player.play();
      } catch (e) {
        print('Lỗi phát audio: $e');
      }
    }
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (currentQuestion == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Letters Quiz')),
        body: const Center(child: Text('Không có câu hỏi nào')),
      );
    }

    return Scaffold(
      //appBar: AppBar(title: const Text('Letters Quiz')),
      appBar: AppBar(
        title: const Text(
          'Letters Quiz',
          style: TextStyle(fontSize: 16), // Hoặc 16 nếu muốn nhỏ hơn nữa
        ),
      ),
      body: Padding(
        //padding: const EdgeInsets.all(20),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            // Bộ đếm + thông báo sai nếu cần
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Correct: $correctAnswered / Total: $totalAnswered',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          correctAnswered = 0;
                          totalAnswered = 0;
                        });
                      },
                      child: const Text(
                        '🔄 Reset',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                if (selectedAnswer != null && isCorrect == false)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '❌ Wrong! The correct answer is : ${currentQuestion?['correct_answer']}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox.shrink(),
            ElevatedButton(
              onPressed: playAudio,
              child: const Text('🔊 Listen'),
            ),
            const SizedBox(height: 12),
            // Hiển thị các lựa chọn đã xáo trộn
            ...shuffledOptions.map((opt) {
              final isSelected = selectedAnswer == opt;
              final correctAnswer =
                  currentQuestion!['correct_answer'] as String;
              final color = selectedAnswer == null
                  ? Colors.blue
                  : opt == correctAnswer
                  ? Colors.green
                  : isSelected
                  ? Colors.red
                  : Colors.grey;

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: color),
                  onPressed: selectedAnswer == null
                      ? () => checkAnswer(opt)
                      : null,
                  child: Text(
                    opt,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),
            if (selectedAnswer != null)
              ElevatedButton(
                onPressed: fetchAndPickQuestion,
                child: const Text('Next '),
              ),
          ],
        ),
      ),
    );
  }
}
