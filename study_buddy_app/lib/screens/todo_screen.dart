import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});
  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  List<Map<String, dynamic>> _tasks = [];
  int _streak = 0;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _todayStr() => DateTime.now().toIso8601String().split('T')[0];

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('tasks') ?? '[]';
    final streakRaw = prefs.getString('streak') ?? '{"streak":0,"last_streak_date":null}';
    final streakData = jsonDecode(streakRaw);
    setState(() {
      _tasks = List<Map<String, dynamic>>.from(jsonDecode(raw));
      _streak = streakData['streak'] ?? 0;
    });
    _checkStreak(prefs, streakData);
  }

  Future<void> _checkStreak(SharedPreferences prefs, Map streakData) async {
    final today = _todayStr();
    final last = streakData['last_streak_date'];
    final todayTasks = _tasks.where((t) => t['createdDate'] == today).toList();
    final allDone = todayTasks.isNotEmpty && todayTasks.every((t) => t['completed'] == true);

    if (allDone && last != today) {
      final yesterday = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
      int newStreak = last == yesterday ? (_streak + 1) : 1;
      streakData['streak'] = newStreak;
      streakData['last_streak_date'] = today;
      await prefs.setString('streak', jsonEncode(streakData));
      setState(() => _streak = newStreak);
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', jsonEncode(_tasks));
  }

  void _addTask() {
    if (_taskController.text.trim().isEmpty) return;
    setState(() {
      _tasks.insert(0, {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': _taskController.text.trim(),
        'subject': _subjectController.text.trim(),
        'completed': false,
        'createdDate': _todayStr(),
      });
    });
    _taskController.clear();
    _subjectController.clear();
    _saveTasks();
  }

  Future<void> _toggleTask(int index) async {
    setState(() => _tasks[index]['completed'] = !_tasks[index]['completed']);
    await _saveTasks();
    final prefs = await SharedPreferences.getInstance();
    final streakRaw = prefs.getString('streak') ?? '{"streak":0,"last_streak_date":null}';
    await _checkStreak(prefs, jsonDecode(streakRaw));
  }

  void _deleteTask(int index) {
    setState(() => _tasks.removeAt(index));
    _saveTasks();
  }

  List<Map<String, dynamic>> get _filteredTasks {
    if (_filter == 'pending') return _tasks.where((t) => t['completed'] == false).toList();
    if (_filter == 'done') return _tasks.where((t) => t['completed'] == true).toList();
    return _tasks;
  }

  @override
  Widget build(BuildContext context) {
    final todayTasks = _tasks.where((t) => t['createdDate'] == _todayStr()).toList();
    final doneToday = todayTasks.where((t) => t['completed'] == true).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ To-Do List'),
        backgroundColor: const Color(0xFF3D2352),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Streak Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF3D2352), Color(0xFF5C3478)]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8856A).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 44)),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$_streak', style: const TextStyle(color: Color(0xFFE8856A), fontSize: 38, fontWeight: FontWeight.w800)),
                      const Text('Day Streak', style: TextStyle(color: Color(0xFFB88DD4), fontSize: 12, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('$doneToday / ${todayTasks.length}',
                          style: const TextStyle(color: Color(0xFFD4B3E8), fontWeight: FontWeight.w700, fontSize: 14)),
                      const Text('done today', style: TextStyle(color: Color(0xFFB88DD4), fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Add task
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF3D2352),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _taskController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Add a new task...',
                      hintStyle: TextStyle(color: Color(0xFFB88DD4)),
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                  const Divider(color: Color(0xFF5C3478)),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _subjectController,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: const InputDecoration(
                            hintText: 'Subject (optional)',
                            hintStyle: TextStyle(color: Color(0xFFB88DD4), fontSize: 13),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _addTask,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE8856A),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('+ Add', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Filter tabs
            Row(
              children: ['all', 'pending', 'done'].map((f) => GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: _filter == f
                        ? const LinearGradient(colors: [Color(0xFF9B6BBF), Color(0xFFE8856A)])
                        : null,
                    color: _filter == f ? null : Colors.transparent,
                    border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    f[0].toUpperCase() + f.substring(1),
                    style: TextStyle(
                      color: _filter == f ? Colors.white : const Color(0xFFB88DD4),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 14),

            // Task list
            if (_filteredTasks.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 50),
                  child: Column(
                    children: [
                      const Text('📋', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 12),
                      Text(
                        _filter == 'done' ? 'No completed tasks yet' : 'No tasks here!',
                        style: const TextStyle(color: Color(0xFFB88DD4), fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._filteredTasks.asMap().entries.map((entry) {
                final task = entry.value;
                final realIndex = _tasks.indexWhere((t) => t['id'] == task['id']);
                return Dismissible(
                  key: Key(task['id']),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('🗑', style: TextStyle(fontSize: 20)),
                  ),
                  onDismissed: (_) => _deleteTask(realIndex),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3D2352).withOpacity(task['completed'] ? 0.4 : 0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => _toggleTask(realIndex),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: task['completed'] ? const Color(0xFFE8856A) : Colors.transparent,
                              border: Border.all(
                                color: task['completed'] ? const Color(0xFFE8856A) : const Color(0xFF9B6BBF).withOpacity(0.5),
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: task['completed']
                                ? const Icon(Icons.check, color: Colors.white, size: 14)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task['name'],
                                style: TextStyle(
                                  color: task['completed'] ? const Color(0xFFB88DD4) : Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  decoration: task['completed'] ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              if ((task['subject'] ?? '').isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF5C3478).withOpacity(0.4),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(task['subject'], style: const TextStyle(color: Color(0xFF9B6BBF), fontSize: 11, fontWeight: FontWeight.w700)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}