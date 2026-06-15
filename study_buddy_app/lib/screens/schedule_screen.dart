import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final List<Map<String, String>> _subjects = [
    {'name': '', 'priority': 'high', 'difficulty': 'medium'}
  ];
  final TextEditingController _hoursController = TextEditingController(text: '4');
  Map<String, dynamic> _schedule = {};
  bool _loading = false;
  bool _generated = false;

  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  Future<void> _generate() async {
    final subjects = _subjects.where((s) => s['name']!.trim().isNotEmpty).toList();
    if (subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one subject.'), backgroundColor: Color(0xFF5C3478)),
      );
      return;
    }
    setState(() => _loading = true);
    final data = await ApiService.generateSchedule(
      subjects: subjects,
      hoursPerDay: int.tryParse(_hoursController.text) ?? 4,
    );
    setState(() {
      _schedule = data['schedule'] ?? {};
      _loading = false;
      _generated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📅 Study Schedule'),
        backgroundColor: const Color(0xFF3D2352),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subjects list
            const Text('Your Subjects', style: TextStyle(color: Color(0xFFD4B3E8), fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 12),
            ..._subjects.asMap().entries.map((entry) => _buildSubjectRow(entry.key)),
            const SizedBox(height: 10),

            // Add subject button
            GestureDetector(
              onTap: () => setState(() => _subjects.add({'name': '', 'priority': 'medium', 'difficulty': 'medium'})),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(child: Text('+ Add Subject', style: TextStyle(color: Color(0xFF9B6BBF), fontWeight: FontWeight.w700))),
              ),
            ),
            const SizedBox(height: 20),

            // Hours per day
            const Text('Available hours per day', style: TextStyle(color: Color(0xFFD4B3E8), fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            SizedBox(
              width: 120,
              child: TextField(
                controller: _hoursController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF2D1B3D).withOpacity(0.8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: const Color(0xFF9B6BBF).withOpacity(0.3))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: const Color(0xFF9B6BBF).withOpacity(0.3))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE8856A))),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Generate button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _generate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8856A),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('✨ Generate My Schedule', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),

            // Schedule output
            if (_generated && _schedule.isNotEmpty) ...[
              const SizedBox(height: 28),
              const Text('Your Weekly Plan 📅', style: TextStyle(color: Color(0xFFD4B3E8), fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 14),
              ..._days.map((day) => _buildDayCard(day)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectRow(int index) {
    final subject = _subjects[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF3D2352),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
      ),
      child: Column(
        children: [
          TextField(
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Subject name (e.g. Mathematics)',
              hintStyle: const TextStyle(color: Color(0xFFB88DD4), fontSize: 13),
              border: InputBorder.none,
            ),
            onChanged: (val) => _subjects[index]['name'] = val,
          ),
          const Divider(color: Color(0xFF5C3478)),
          Row(
            children: [
              Expanded(child: _buildDropdown('Priority', ['high', 'medium', 'low'], subject['priority']!, (val) => setState(() => _subjects[index]['priority'] = val!))),
              const SizedBox(width: 10),
              Expanded(child: _buildDropdown('Difficulty', ['hard', 'medium', 'easy'], subject['difficulty']!, (val) => setState(() => _subjects[index]['difficulty'] = val!))),
              if (_subjects.length > 1)
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFff8a80), size: 20),
                  onPressed: () => setState(() => _subjects.removeAt(index)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> options, String value, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFFB88DD4), fontSize: 11),
        border: InputBorder.none,
      ),
      dropdownColor: const Color(0xFF3D2352),
      style: const TextStyle(color: Colors.white, fontSize: 13),
      items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildDayCard(String day) {
    final slots = (_schedule[day] as List?) ?? [];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF3D2352).withOpacity(0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(day, style: const TextStyle(color: Color(0xFFF5BC9F), fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 10),
          if (slots.isEmpty)
            const Text('Rest day 😌', style: TextStyle(color: Color(0xFFB88DD4), fontSize: 13))
          else
            ...slots.map((slot) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF5C3478).withOpacity(0.4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${slot['start_time']} – ${slot['end_time']}',
                      style: const TextStyle(color: Color(0xFFE8856A), fontSize: 11, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(slot['subject'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                  Text(slot['task'] ?? '', style: const TextStyle(color: Color(0xFFB88DD4), fontSize: 12)),
                ],
              ),
            )),
        ],
      ),
    );
  }
}