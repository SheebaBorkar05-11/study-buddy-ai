import 'package:flutter/material.dart';
import '../services/api_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final TextEditingController _notesController = TextEditingController();
  List<dynamic> _questions = [];
  int _current = 0;
  int _score = 0;
  bool _loading = false;
  bool _answered = false;
  String? _selectedOption;
  String _phase = 'input'; // input → quiz → result

  Future<void> _generateQuiz() async {
    if (_notesController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please paste your notes first.'), backgroundColor: Color(0xFF5C3478)),
      );
      return;
    }
    setState(() => _loading = true);
    final data = await ApiService.generateQuiz(_notesController.text.trim());
    setState(() {
      _questions = data['questions'] ?? [];
      _current = 0;
      _score = 0;
      _answered = false;
      _selectedOption = null;
      _phase = 'quiz';
      _loading = false;
    });
  }

  void _selectOption(String option) {
    if (_answered) return;
    final correct = _questions[_current]['answer'];
    setState(() {
      _answered = true;
      _selectedOption = option;
      if (option[0] == correct) _score++;
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (_current + 1 >= _questions.length) {
        setState(() => _phase = 'result');
      } else {
        setState(() {
          _current++;
          _answered = false;
          _selectedOption = null;
        });
      }
    });
  }

  Color _optionColor(String option) {
    if (!_answered) return const Color(0xFF3D2352);
    final correct = _questions[_current]['answer'];
    if (option[0] == correct) return const Color(0xFF1B5E20);
    if (option == _selectedOption) return const Color(0xFF7F0000);
    return const Color(0xFF3D2352);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📝 Quiz Generator'),
        backgroundColor: const Color(0xFF3D2352),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _phase == 'input' ? _buildInput()
            : _phase == 'quiz' ? _buildQuiz()
            : _buildResult(),
      ),
    );
  }

  Widget _buildInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Paste your notes', style: TextStyle(color: Color(0xFFD4B3E8), fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 8),
        Expanded(
          child: TextField(
            controller: _notesController,
            maxLines: null,
            expands: true,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Paste the topic or notes you want to be quizzed on...',
              hintStyle: const TextStyle(color: Color(0xFFB88DD4)),
              filled: true,
              fillColor: const Color(0xFF2D1B3D).withOpacity(0.8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: const Color(0xFF9B6BBF).withOpacity(0.3))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: const Color(0xFF9B6BBF).withOpacity(0.3))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8856A))),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _loading ? null : _generateQuiz,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE8856A),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: _loading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('✨ Generate Quiz', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ),
      ],
    );
  }

  Widget _buildQuiz() {
    final q = _questions[_current];
    final progress = (_current + 1) / _questions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Question ${_current + 1} of ${_questions.length}',
                style: const TextStyle(color: Color(0xFFB88DD4), fontSize: 13, fontWeight: FontWeight.w700)),
            Text('Score: $_score', style: const TextStyle(color: Color(0xFFE8856A), fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: const Color(0xFF3D2352),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE8856A)),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 24),

        // Question
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF3D2352),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
          ),
          child: Text(q['question'], style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, height: 1.5)),
        ),
        const SizedBox(height: 20),

        // Options
        ...List<Widget>.from((q['options'] as List).map((opt) => GestureDetector(
          onTap: () => _selectOption(opt),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _optionColor(opt),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _answered && opt[0] == _questions[_current]['answer']
                  ? Colors.green
                  : const Color(0xFF9B6BBF).withOpacity(0.3)),
            ),
            child: Text(opt, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ))),
      ],
    );
  }

  Widget _buildResult() {
    final pct = ((_score / _questions.length) * 100).round();
    final emoji = pct >= 80 ? '🎉' : pct >= 50 ? '👍' : '💪';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 20),
          const Text('Quiz Complete!', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('You scored', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
          const SizedBox(height: 12),
          Text('$_score / ${_questions.length}',
              style: const TextStyle(color: Color(0xFFE8856A), fontSize: 56, fontWeight: FontWeight.w800)),
          Text('$pct%', style: const TextStyle(color: Color(0xFFF5BC9F), fontSize: 20)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => setState(() { _phase = 'input'; _notesController.clear(); }),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE8856A),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('🔁 Try Again', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}