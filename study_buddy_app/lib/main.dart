import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/chatbot_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/todo_screen.dart';
import 'screens/mental_health_screen.dart';

void main() => runApp(const StudyBuddyApp());

class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF2D1B3D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE8856A),
          secondary: Color(0xFF9B6BBF),
          surface: Color(0xFF3D2352),
        ),
        textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme),
      ),
      // LoginScreen shows first
      // After login it pushes HomeShell
      home: const LoginScreen(),
    );
  }
}

// This is the main shell shown AFTER login
// It holds the bottom nav and all screens
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const ChatbotScreen(),
    const NotesScreen(),
    const QuizScreen(),
    const ScheduleScreen(),
    const TodoScreen(),
    const MentalHealthScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     body: IndexedStack(
  index: _currentIndex,
  children: _screens,
),
      bottomNavigationBar: CurvedNavigationBar(
        index: _currentIndex,
        height: 60,
        backgroundColor: const Color(0xFF2D1B3D),
        color: const Color(0xFF3D2352),
        buttonBackgroundColor: const Color(0xFFE8856A),
        animationDuration: const Duration(milliseconds: 300),
        animationCurve: Curves.easeInOut,
        items: const [
          Icon(Icons.home_rounded,          color: Colors.white, size: 26),
          Icon(Icons.chat_bubble_rounded,   color: Colors.white, size: 26),
          Icon(Icons.description_rounded,   color: Colors.white, size: 26),
          Icon(Icons.quiz_rounded,          color: Colors.white, size: 26),
          Icon(Icons.calendar_month_rounded,color: Colors.white, size: 26),
          Icon(Icons.check_circle_rounded,  color: Colors.white, size: 26),
          Icon(Icons.favorite_rounded,      color: Colors.white, size: 26),
        ],
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}