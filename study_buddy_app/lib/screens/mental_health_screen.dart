import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MentalHealthScreen extends StatefulWidget {
  const MentalHealthScreen({super.key});
  @override
  State<MentalHealthScreen> createState() => _MentalHealthScreenState();
}

class _MentalHealthScreenState extends State<MentalHealthScreen> {
  String? _selectedMood;
  final TextEditingController _detailController = TextEditingController();
  String _aiResponse = '';
  bool _loading = false;
  bool _breathing = false;
  String _breathPhase = 'Press Start';
  double _breathScale = 1.0;

  final List<Map<String, String>> _moods = [
    {'emoji': '😭', 'label': 'Awful', 'value': 'awful'},
    {'emoji': '😰', 'label': 'Stressed', 'value': 'stressed'},
    {'emoji': '😐', 'label': 'Okay', 'value': 'okay'},
    {'emoji': '🙂', 'label': 'Good', 'value': 'good'},
    {'emoji': '🤩', 'label': 'Great', 'value': 'great'},
  ];

  final List<Map<String, String>> _tips = [
    {'icon': '⏰', 'title': 'Pomodoro Method', 'desc': 'Study 25 mins, break 5 mins. After 4 rounds, take a 20-min break.'},
    {'icon': '💧', 'title': 'Stay Hydrated', 'desc': 'Mild dehydration hurts focus. Keep water nearby while studying.'},
    {'icon': '😴', 'title': 'Sleep is Revision', 'desc': 'Your brain consolidates memories during sleep. Aim for 7–8 hours before exams.'},
    {'icon': '🚶', 'title': 'Move Your Body', 'desc': 'A 10-min walk between sessions improves focus and lowers anxiety.'},
    {'icon': '📵', 'title': 'Phone-Free Zones', 'desc': 'Even seeing your phone reduces concentration. Put it in another room.'},
  ];

  Future<void> _getSupport() async {
    if (_selectedMood == null) return;
    setState(() { _loading = true; _aiResponse = ''; });
    final prompt = '''A student is feeling "$_selectedMood" right now. ${_detailController.text.trim().isNotEmpty ? 'They said: "${_detailController.text.trim()}"' : ''}

Respond as a warm, caring study companion. Give them:
1. A brief empathetic acknowledgement (1-2 sentences)
2. 2-3 gentle, practical suggestions
3. A short encouraging closing message

Keep the tone warm, supportive, and age-appropriate. Do not diagnose anything.''';

    final data = await ApiService.chat([{'role': 'user', 'content': prompt}]);
    setState(() {
      _aiResponse = data['reply'] ?? '';
      _loading = false;
    });
  }

  void _startBreathing() {
    if (_breathing) {
      setState(() { _breathing = false; _breathPhase = 'Press Start'; _breathScale = 1.0; });
      return;
    }
    setState(() => _breathing = true);
    _runBreathCycle();
  }

  void _runBreathCycle() async {
    if (!_breathing) return;
    // Inhale 4s
    setState(() { _breathPhase = 'Breathe In... 🌬'; _breathScale = 1.6; });
    await Future.delayed(const Duration(seconds: 4));
    if (!_breathing) return;
    // Hold 7s
    setState(() { _breathPhase = 'Hold... ⏸'; });
    await Future.delayed(const Duration(seconds: 7));
    if (!_breathing) return;
    // Exhale 8s
    setState(() { _breathPhase = 'Breathe Out... 💨'; _breathScale = 1.0; });
    await Future.delayed(const Duration(seconds: 8));
    if (_breathing) _runBreathCycle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧠 Wellness Corner'),
        backgroundColor: const Color(0xFF3D2352),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Mood Check-In
            _sectionTitle('How are you feeling?'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _moods.map((mood) => GestureDetector(
                onTap: () => setState(() => _selectedMood = mood['value']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  decoration: BoxDecoration(
                    color: _selectedMood == mood['value']
                        ? const Color(0xFFE8856A).withOpacity(0.2)
                        : const Color(0xFF3D2352),
                    border: Border.all(
                      color: _selectedMood == mood['value']
                          ? const Color(0xFFE8856A)
                          : const Color(0xFF9B6BBF).withOpacity(0.3),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(mood['emoji']!, style: const TextStyle(fontSize: 26)),
                      const SizedBox(height: 4),
                      Text(mood['label']!, style: const TextStyle(color: Color(0xFFB88DD4), fontSize: 10, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              )).toList(),
            ),

            if (_selectedMood != null) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _detailController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Want to tell me more? (optional)',
                  hintStyle: const TextStyle(color: Color(0xFFB88DD4)),
                  filled: true,
                  fillColor: const Color(0xFF2D1B3D).withOpacity(0.8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: const Color(0xFF9B6BBF).withOpacity(0.3))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: const Color(0xFF9B6BBF).withOpacity(0.3))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE8856A))),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _getSupport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8856A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('💬 Get Support from AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              ),
              if (_aiResponse.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D1B3D).withOpacity(0.6),
                    border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💜 StudyBuddy says:', style: TextStyle(color: Color(0xFFF5BC9F), fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 10),
                      Text(_aiResponse, style: const TextStyle(color: Color(0xFFD4B3E8), fontSize: 13, height: 1.7)),
                    ],
                  ),
                ),
              ],
            ],

            // Breathing Exercise
            const SizedBox(height: 28),
            _sectionTitle('🌬 Breathing Exercise'),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3D2352), Color(0xFF2D1B3D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  const Text('4-7-8 Breathing', style: TextStyle(color: Color(0xFFD4B3E8), fontWeight: FontWeight.w700)),
                  const Text('Inhale 4s · Hold 7s · Exhale 8s', style: TextStyle(color: Color(0xFFB88DD4), fontSize: 12)),
                  const SizedBox(height: 20),
                  AnimatedScale(
                    scale: _breathScale,
                    duration: const Duration(seconds: 4),
                    child: Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [const Color(0xFFE8856A).withOpacity(0.5), const Color(0xFF5C3478).withOpacity(0.3)],
                        ),
                      ),
                      child: Center(
                        child: Text(_breathPhase, textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFFF5BC9F), fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _startBreathing,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _breathing ? const Color(0xFF5C3478) : const Color(0xFFE8856A),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(_breathing ? '⏹ Stop' : '▶ Start',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),

            // Wellness Tips
            const SizedBox(height: 28),
            _sectionTitle('💡 Wellness Tips'),
            const SizedBox(height: 12),
            ..._tips.map((tip) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF3D2352).withOpacity(0.7),
                border: Border(left: BorderSide(color: const Color(0xFFE8856A), width: 4)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tip['icon']!, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tip['title']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(tip['desc']!, style: const TextStyle(color: Color(0xFFB88DD4), fontSize: 12, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            )),

            // Crisis Resources
            const SizedBox(height: 28),
            _sectionTitle('🆘 Need More Help?'),
            const SizedBox(height: 12),
            ...[
              {'icon': '📞', 'title': 'iCall (India)', 'desc': 'Free counselling — 9152987821'},
              {'icon': '💬', 'title': 'Crisis Text Line', 'desc': 'Text HOME to 741741 — 24/7'},
              {'icon': '🌍', 'title': 'Find a Helpline', 'desc': 'findahelpline.com — any country'},
            ].map((r) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF3D2352).withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF5C3478), Color(0xFFE8856A)]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(child: Text(r['icon']!, style: const TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r['title']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                      Text(r['desc']!, style: const TextStyle(color: Color(0xFFB88DD4), fontSize: 12)),
                    ],
                  ),
                ],
              ),
            )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(text, style: const TextStyle(color: Color(0xFFF5BC9F), fontWeight: FontWeight.w800, fontSize: 16));
  }
}