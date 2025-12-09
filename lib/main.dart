import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() => runApp(const QuizApp());

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz Game',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

// Modello domanda
class Question {
  final String question;
  final List<String> options;
  final String correctAnswer;

  Question({required this.question, required this.options, required this.correctAnswer});

  factory Question.fromJson(Map<String, dynamic> json) {
    List<String> opts = List<String>.from(json['incorrect_answers'])..add(json['correct_answer'])..shuffle();
    return Question(
      question: _decode(json['question']),
      options: opts.map(_decode).toList(),
      correctAnswer: _decode(json['correct_answer']),
    );
  }

  static String _decode(String text) => text
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&amp;', '&');
}

// Servizio API
class QuizService {
  static Future<List<Question>> fetch(String? difficulty) async {
    String url = 'https://opentdb.com/api.php?amount=10';
    if (difficulty != null) url += '&difficulty=$difficulty';
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);
    return (data['results'] as List).map((q) => Question.fromJson(q)).toList();
  }
}

// Home Screen
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.purple.shade400]),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.quiz, size: 100, color: Colors.white),
              const SizedBox(height: 20),
              const Text('Quiz Game', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 50),
              _buildButton(context, 'Facile', 'easy', Colors.green),
              const SizedBox(height: 15),
              _buildButton(context, 'Medio', 'medium', Colors.orange),
              const SizedBox(height: 15),
              _buildButton(context, 'Difficile', 'hard', Colors.red),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(BuildContext context, String label, String difficulty, Color color) {
    return ElevatedButton(
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(difficulty: difficulty))),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
      ),
      child: Text(label, style: const TextStyle(fontSize: 20)),
    );
  }
}

// Quiz Screen
class QuizScreen extends StatefulWidget {
  final String difficulty;
  const QuizScreen({super.key, required this.difficulty});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question>? questions;
  int index = 0;
  int score = 0;
  String? selected;
  bool answered = false;

  @override
  void initState() {
    super.initState();
    QuizService.fetch(widget.difficulty).then((q) => setState(() => questions = q));
  }

  void answer(String ans) {
    if (answered) return;
    setState(() {
      selected = ans;
      answered = true;
      if (ans == questions![index].correctAnswer) score++;
    });
  }

  void next() {
    if (index < questions!.length - 1) {
      setState(() {
        index++;
        selected = null;
        answered = false;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(score: score, total: questions!.length)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (questions == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final q = questions![index];

    return Scaffold(
      appBar: AppBar(
        title: Text('${index + 1}/${questions!.length}'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(q.question, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 40),
            ...q.options.map((opt) {
              Color? color;
              if (answered) {
                if (opt == q.correctAnswer) color = Colors.green;
                if (opt == selected && opt != q.correctAnswer) color = Colors.red;
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => answer(opt),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: color != null ? Colors.white : null,
                      padding: const EdgeInsets.all(15),
                    ),
                    child: Text(opt, style: const TextStyle(fontSize: 16)),
                  ),
                ),
              );
            }),
            const Spacer(),
            if (answered)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: next,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(15)),
                  child: Text(
                    index < questions!.length - 1 ? 'Avanti' : 'Risultati',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Result Screen
class ResultScreen extends StatelessWidget {
  final int score;
  final int total;

  const ResultScreen({super.key, required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    double perc = (score / total) * 100;
    String msg = perc >= 80 ? 'Eccellente!' : perc >= 60 ? 'Bravo!' : perc >= 40 ? 'Non male!' : 'Riprova!';
    Color color = perc >= 80 ? Colors.amber : perc >= 60 ? Colors.green : perc >= 40 ? Colors.orange : Colors.red;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events, size: 120, color: color),
            const SizedBox(height: 30),
            Text(msg, style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 20),
            Text('$score/$total', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (_) => false,
              ),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15)),
              child: const Text('Nuova Partita', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}