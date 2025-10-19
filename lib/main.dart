import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import 'conversation_quiz_page.dart';
import 'letter_quiz_page.dart';
import 'van_quiz_page.dart';
import 'fill_blank_quiz_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Learn Vietnamese',
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vietnamese Quiz: A to Z')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Các nút chọn quiz
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ConversationQuizPage(),
                      ),
                    );
                  },
                  child: const Text('Dialog quiz'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VanQuizPage(),
                      ),
                    );
                  },
                  child: const Text('Syllables'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FillBlankQuizPage(),
                      ),
                    );
                  },
                  child: const Text('Fill in quiz'),
                ),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              'Vietnamese ABC',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 10),

            // ✅ Gắn LetterQuizPage vào màn hình chính
            Container(
              height: MediaQuery.of(context).size.height * 0.65,
              child: const LetterQuizPage(),
            ),
          ],
        ),
      ),
    );
  }
}

/*import 'dart:convert';
import 'package:flutter/services.dart';
import 'conversation_quiz_page.dart';
import 'letter_quiz_page.dart';
import 'van_quiz_page.dart';
import 'fill_blank_quiz_page.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Learn vietnamese ',
      home: Scaffold(
        appBar: AppBar(title: Text('Vietnamese  Quiz: From A to Z')),
        body: AuthPage(),
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  String message = '';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> signUp() async {
    // Bỏ đăng ký thật, chỉ giả lập thành công luôn
    setState(() {
      message = 'Đăng ký thành công (local mock)';
    });
  }

  Future<void> signIn() async {
    // Bỏ đăng nhập, chỉ hiển thị thông báo đã đăng nhập thành công
    setState(() {
      message = 'Đã đăng nhập (local mock)';
    });
  }

  Future<void> signOut() async {
    // Không làm gì cả, chỉ cập nhật message thôi
    setState(() {
      message = 'Đã đăng xuất (local mock)';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: ListView(
        children: [
          Wrap(
            spacing: 10, // Khoảng cách ngang giữa các nút
            runSpacing: 10, // Khoảng cách dọc giữa các hàng
            alignment: WrapAlignment.center, // Căn giữa các nút
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ConversationQuizPage(),
                    ),
                  );
                },
                child: Text('Dialog quiz'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const VanQuizPage(),
                    ),
                  );
                },
                child: Text('Syllables'),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FillBlankQuizPage(),
                    ),
                  );
                },
                child: Text('Fill in quiz'),
              ),
            ],
          ),

          SizedBox(height: 30),
          Text('Vietnamese ABC', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 500, child: LetterQuizPage()),
        ],
      ),
    );
  }
}

class LetterAudioList extends StatefulWidget {
  @override
  _LetterAudioListState createState() => _LetterAudioListState();
}

class _LetterAudioListState extends State<LetterAudioList> {
  final player = AudioPlayer();

  List<Map<String, dynamic>> letters = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLetters();
  }

  /*
  Future<void> fetchLetters() async {
    final String jsonString = await rootBundle.loadString(
      'dulieu/letters_audio.json',
    );
    final List<dynamic> jsonData = jsonDecode(jsonString);
    setState(() {
      letters = List<Map<String, dynamic>>.from(jsonData);
      isLoading = false;
    });
  } */

  Future<void> fetchLetters() async {
    final String jsonString = await rootBundle.loadString(
      'dulieu/letters_audio.json',
    );
    final List<dynamic> jsonData = jsonDecode(jsonString);
    List<Map<String, dynamic>> tempLetters = List<Map<String, dynamic>>.from(
      jsonData,
    );

    // Sắp xếp theo trường 'letter'
    tempLetters.sort((a, b) {
      final aLetter = a['letter'] ?? '';
      final bLetter = b['letter'] ?? '';

      // Nếu là số, so sánh theo số
      final aNum = int.tryParse(aLetter);
      final bNum = int.tryParse(bLetter);

      if (aNum != null && bNum != null) {
        return aNum.compareTo(bNum);
      } else {
        return aLetter.compareTo(bLetter); // sắp xếp chữ cái theo alphabet
      }
    });

    setState(() {
      letters = tempLetters;
      isLoading = false;
    });
  }

  Future<void> playAudio(String assetPath) async {
    try {
      await player.setAsset(assetPath); // 👈 Dùng asset thay vì URL
      await player.play();
    } catch (e) {
      print('Lỗi phát audio local: $e');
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
      return Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      itemCount: letters.length,
      itemBuilder: (context, index) {
        final letter = letters[index];
        return ListTile(
          contentPadding: EdgeInsets.symmetric(
            vertical: 12.0,
            horizontal: 16.0,
          ), // 👈 dòng quan trọng nè
          title: Text('Letter: ${letter['letter']}'),
          trailing: IconButton(
            icon: Icon(Icons.play_arrow),
            onPressed: () => playAudio(letter['audio_url']),
          ),
        );
      },
    );
  }
}
*/
