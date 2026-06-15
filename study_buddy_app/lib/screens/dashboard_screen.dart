import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _userName = '';
  int _streak = 0;
  int _tasksDone = 0;

  static const _peach     = Color(0xFFE8856A);
  static const _peachSoft = Color(0xFFF5BC9F);
  static const _plum      = Color(0xFF5C3478);
  static const _card      = Color(0xFF3D2352);
  static const _textMuted = Color(0xFFB88DD4);
  static const _textLight = Color(0xFFD4B3E8);

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final user  = jsonDecode(prefs.getString('user') ?? '{}');
    final streakRaw = jsonDecode(prefs.getString('streak') ?? '{"streak":0}');
    final tasks = jsonDecode(prefs.getString('tasks') ?? '[]') as List;
    final today = DateTime.now().toIso8601String().split('T')[0];
    final done  = tasks.where((t) => t['completed'] == true && t['createdDate'] == today).length;

    setState(() {
      _userName  = user['name'] ?? 'Student';
      _streak    = streakRaw['streak'] ?? 0;
      _tasksDone = done;
    });
  }

  final List<Map<String, dynamic>> _features = [
    {'icon': '🤖', 'title': 'AI Chatbot',      'desc': 'Ask questions or get support',    'index': 1},
    {'icon': '📄', 'title': 'Notes',            'desc': 'Upload & summarize your notes',   'index': 2},
    {'icon': '📝', 'title': 'Quiz',             'desc': 'Auto-generate MCQs from notes',   'index': 3},
    {'icon': '📅', 'title': 'Study Schedule',   'desc': 'AI builds your weekly plan',      'index': 4},
    {'icon': '✅', 'title': 'To-Do List',       'desc': 'Track tasks and build streaks',   'index': 5},
    {'icon': '🧠', 'title': 'Wellness Corner',  'desc': 'Mood check-in and breathing',     'index': 6},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a0f2e), Color(0xFF2D1B3D)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Top bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Study Buddy 📚',
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        )),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _peach.withOpacity(0.15),
                        border: Border.all(color: _peach.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('SDG 4 🌍',
                          style: GoogleFonts.nunito(color: _peachSoft, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Welcome banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3D2352), Color(0xFF5C3478)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _peach.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Welcome back,',
                                style: GoogleFonts.nunito(color: _peachSoft, fontSize: 13, fontWeight: FontWeight.w600)),
                            Text(_userName,
                                style: GoogleFonts.nunito(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text('Ready to make today count? 🌟',
                                style: GoogleFonts.nunito(color: _textLight, fontSize: 13)),
                          ],
                        ),
                      ),
                      const Text('📚', style: TextStyle(fontSize: 48)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Stats row
                Row(
                  children: [
                    _statCard('🔥', '$_streak', 'Day Streak'),
                    const SizedBox(width: 12),
                    _statCard('✅', '$_tasksDone', 'Done Today'),
                    const SizedBox(width: 12),
                    _statCard('📚', 'AI', 'Powered'),
                  ],
                ),
                const SizedBox(height: 24),

                // Features label
                Text('Features',
                    style: GoogleFonts.nunito(
                        color: _textMuted, fontSize: 12,
                        fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 12),

                // Feature grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                  ),
                  itemCount: _features.length,
                  itemBuilder: (_, i) {
                    final f = _features[i];
                    return GestureDetector(
                      onTap: () {
                        // Navigate via bottom nav by finding HomeShell state
                        // This uses a simple callback approach
                        final homeShell = context.findAncestorStateOfType<_HomeShellStateAccess>();
                        homeShell?.navigateTo(f['index']);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(f['icon'], style: const TextStyle(fontSize: 26)),
                            const SizedBox(height: 8),
                            Text(f['title'],
                                style: GoogleFonts.nunito(
                                    color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                            Text(f['desc'],
                                style: GoogleFonts.nunito(color: _textMuted, fontSize: 11),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(value,
                style: GoogleFonts.nunito(
                    color: _peach, fontSize: 22, fontWeight: FontWeight.w800)),
            Text(label,
                style: GoogleFonts.nunito(color: _textMuted, fontSize: 10, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// Mixin to allow dashboard cards to change the bottom nav index
mixin _HomeShellStateAccess on State {
  void navigateTo(int index);
}