import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _fileName;
  String _summary = '';
  bool _loadingSummary = false;
  bool _loadingUpload = false;

  // Pick PDF file
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      setState(() => _fileName = result.files.single.name);
    }
  }

  // Summarize notes using Groq
  Future<void> _summarize() async {
    if (_notesController.text.trim().isEmpty) {
      _showSnack('Please paste some notes first.');
      return;
    }
    setState(() { _loadingSummary = true; _summary = ''; });
    final data = await ApiService.summarize(_notesController.text.trim());
    setState(() {
      _summary = data['summary'] ?? 'Could not summarize.';
      _loadingSummary = false;
    });
  }

  // Save notes
  Future<void> _saveNotes() async {
    if (_notesController.text.trim().isEmpty) {
      _showSnack('Nothing to save.');
      return;
    }
    setState(() => _loadingUpload = true);
    await ApiService.saveNotes(
      title: _titleController.text.trim().isEmpty ? 'Untitled' : _titleController.text.trim(),
      content: _notesController.text.trim(),
    );
    setState(() => _loadingUpload = false);
    _showSnack('Notes saved successfully!');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFF5C3478)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📄 Notes & Summaries'),
        backgroundColor: const Color(0xFF3D2352),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title field
            const Text('Title', style: TextStyle(color: Color(0xFFD4B3E8), fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('e.g. Chapter 3 — Photosynthesis'),
            ),
            const SizedBox(height: 16),

            // Upload PDF button
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.4), width: 2),
                  borderRadius: BorderRadius.circular(16),
                  color: const Color(0xFF2D1B3D).withOpacity(0.5),
                ),
                child: Column(
                  children: [
                    const Text('📎', style: TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    const Text('Tap to upload PDF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      _fileName ?? 'or type notes below',
                      style: TextStyle(color: _fileName != null ? const Color(0xFFE8856A) : const Color(0xFFB88DD4), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notes text area
            const Text('Or type / paste notes here', style: TextStyle(color: Color(0xFFD4B3E8), fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: _notesController,
              maxLines: 10,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: _inputDecoration('Paste your notes here...'),
            ),
            const SizedBox(height: 20),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loadingSummary ? null : _summarize,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8856A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _loadingSummary
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('✨ Summarize', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loadingUpload ? null : _saveNotes,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5C3478),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _loadingUpload
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('💾 Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),

            // Summary output
            if (_summary.isNotEmpty) ...[
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D1B3D).withOpacity(0.6),
                  border: Border.all(color: const Color(0xFF9B6BBF).withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('✨ AI Summary', style: TextStyle(color: Color(0xFFF5BC9F), fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 10),
                    Text(_summary, style: const TextStyle(color: Color(0xFFD4B3E8), fontSize: 13, height: 1.7)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB88DD4)),
      filled: true,
      fillColor: const Color(0xFF2D1B3D).withOpacity(0.8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFF9B6BBF).withOpacity(0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFF9B6BBF).withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE8856A)),
      ),
    );
  }
}