import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class FillBlankQuizPage extends StatefulWidget {
  const FillBlankQuizPage({super.key});

  @override
  State<FillBlankQuizPage> createState() => _FillBlankQuizPageState();
}

class _FillBlankQuizPageState extends State<FillBlankQuizPage> {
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

  Future<void> fetchAndPickQuestion() async {
    setState(() {
      isLoading = true;
    });

    try {
      final String jsonString = await rootBundle.loadString(
        'dulieu/fill_in_blank_quiz.json',
      );
      final List<dynamic> jsonData = jsonDecode(jsonString);

      if (jsonData.isEmpty) {
        setState(() {
          isLoading = false;
          currentQuestion = null;
          shuffledOptions = [];
        });
        return;
      }

      jsonData.shuffle(); // shuffle danh sách câu hỏi
      final randomQuestion = jsonData.first as Map<String, dynamic>;

      List<String> options = [
        randomQuestion['option1'],
        randomQuestion['option2'],
        randomQuestion['option3'],
        randomQuestion['option4'],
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
  /*
  Future<void> playAudio() async {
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
        appBar: AppBar(title: const Text('Fill in blank quiz')),
        body: const Center(child: Text('No dialog')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Fill in blank quiz')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Phần thống kê + nút reset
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
                  child: const Text('🔄 Reset', style: TextStyle(fontSize: 14)),
                ),
              ],
            ),

            // Thông báo đúng/sai
            if (selectedAnswer != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  isCorrect == true
                      ? '✅ Correct!'
                      : '❌Wrong! Correct answer is : ${currentQuestion!['correct_answer']}',
                  style: TextStyle(
                    fontSize: 14,
                    color: isCorrect == true ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            const SizedBox(height: 10),

            // Nút play audio
            ElevatedButton(
              onPressed: playAudio,
              child: const Text('🔊 Listen'),
            ),

            const SizedBox(height: 10),

            // Hiển thị câu hỏi
            Center(
              child: Text(
                currentQuestion!['question_text'] as String,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 16),

            // Danh sách lựa chọn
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
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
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

            const SizedBox(height: 10),

            if (selectedAnswer != null)
              Center(
                child: ElevatedButton(
                  onPressed: fetchAndPickQuestion,
                  child: const Text('Next'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
