import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';
import '../main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  // ── Controllers ──────────────────────────────────────────
  final _loginEmailCtrl    = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();
  final _regNameCtrl       = TextEditingController();
  final _regEmailCtrl      = TextEditingController();
  final _regPasswordCtrl   = TextEditingController();

  // ── State ─────────────────────────────────────────────────
  bool _isLogin         = true;   // toggle login / register
  bool _loading         = false;
  bool _obscureLogin    = true;
  bool _obscureReg      = true;
  String _errorMsg      = '';

  late AnimationController _animController;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  // ── Colours ───────────────────────────────────────────────
  static const _bg        = Color(0xFF2D1B3D);
  static const _card      = Color(0xFF3D2352);
  static const _plum      = Color(0xFF5C3478);
  static const _plumLight = Color(0xFF9B6BBF);
  static const _peach     = Color(0xFFE8856A);
  static const _peachSoft = Color(0xFFF5BC9F);
  static const _textMuted = Color(0xFFB88DD4);
  static const _textLight = Color(0xFFD4B3E8);

  @override
  void initState() {
    super.initState();

    // Fade + slide animation on screen open
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim  = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _animController.forward();
    _checkAlreadyLoggedIn();
  }

  @override
  void dispose() {
    _animController.dispose();
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _regNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPasswordCtrl.dispose();
    super.dispose();
  }

  // If token exists skip login screen
  Future<void> _checkAlreadyLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
    }
  }

  // ── Login ─────────────────────────────────────────────────
  Future<void> _login() async {
    final email    = _loginEmailCtrl.text.trim();
    final password = _loginPasswordCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _setError('Please fill in all fields.');
      return;
    }
    if (!email.contains('@')) {
      _setError('Enter a valid email address.');
      return;
    }

    setState(() { _loading = true; _errorMsg = ''; });

    try {
      final data = await ApiService.login(email, password);

      if (data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        await prefs.setString('user', jsonEncode(data['user']));

        if (mounted) {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => const HomeShell(),
              transitionsBuilder: (_, anim, __, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        }
      } else {
        _setError(data['error'] ?? 'Login failed. Check your credentials.');
      }
    } catch (e) {
      _setError('Could not connect to server. Make sure backend is running.');
    }

    if (mounted) setState(() => _loading = false);
  }

  // ── Register ──────────────────────────────────────────────
  Future<void> _register() async {
    final name     = _regNameCtrl.text.trim();
    final email    = _regEmailCtrl.text.trim();
    final password = _regPasswordCtrl.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _setError('Please fill in all fields.');
      return;
    }
    if (!email.contains('@')) {
      _setError('Enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      _setError('Password must be at least 6 characters.');
      return;
    }

    setState(() { _loading = true; _errorMsg = ''; });

    try {
      final data = await ApiService.register(name, email, password);

      if (data['message'] != null) {
        // Auto-fill login fields and switch tab
        _loginEmailCtrl.text = email;
        _loginPasswordCtrl.text = password;
        _switchTab(true);
        _showSuccess('Account created! You can now log in.');
      } else {
        _setError(data['error'] ?? 'Registration failed.');
      }
    } catch (e) {
      _setError('Could not connect to server. Make sure backend is running.');
    }

    if (mounted) setState(() => _loading = false);
  }

  void _setError(String msg) {
    if (mounted) setState(() { _errorMsg = msg; _loading = false; });
  }

  void _switchTab(bool toLogin) {
    setState(() {
      _isLogin  = toLogin;
      _errorMsg = '';
    });
    _animController
      ..reset()
      ..forward();
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white)),
      backgroundColor: _plum,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Container(
        // Full-screen gradient background
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a0f2e), Color(0xFF2D1B3D), Color(0xFF3D1F4A)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    _buildHeader(),
                    const SizedBox(height: 36),
                    _buildTabSwitcher(),
                    const SizedBox(height: 28),
                    _isLogin ? _buildLoginForm() : _buildRegisterForm(),
                    const SizedBox(height: 40),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _buildHeader() {
    return Column(
      children: [
        // Logo with glow effect
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_plum, _peach],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: _peach.withOpacity(0.3),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Text('📚', style: TextStyle(fontSize: 38)),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Study Buddy',
          style: GoogleFonts.nunito(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your AI-powered learning companion',
          style: GoogleFonts.nunito(
            fontSize: 14,
            color: _textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ── Tab Switcher ──────────────────────────────────────────
  Widget _buildTabSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _plumLight.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          _tabBtn('Login', true),
          _tabBtn('Register', false),
        ],
      ),
    );
  }

  Widget _tabBtn(String label, bool isLoginTab) {
    final isActive = _isLogin == isLoginTab;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTab(isLoginTab),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isActive
                ? const LinearGradient(colors: [_plum, _peach])
                : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.nunito(
                color: isActive ? Colors.white : _textMuted,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Login Form ────────────────────────────────────────────
  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Email'),
        _inputField(
          controller: _loginEmailCtrl,
          hint: 'you@example.com',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          onSubmit: (_) => FocusScope.of(context).nextFocus(),
        ),
        const SizedBox(height: 16),
        _label('Password'),
        _inputField(
          controller: _loginPasswordCtrl,
          hint: '••••••••',
          icon: Icons.lock_outline,
          obscure: _obscureLogin,
          toggleObscure: () => setState(() => _obscureLogin = !_obscureLogin),
          onSubmit: (_) => _login(),
        ),
        const SizedBox(height: 8),

        // Forgot password placeholder
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            child: Text(
              'Forgot password?',
              style: GoogleFonts.nunito(
                color: _peachSoft,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        if (_errorMsg.isNotEmpty) _errorWidget(),
        const SizedBox(height: 10),
        _primaryButton('Login →', _login),
      ],
    );
  }

  // ── Register Form ─────────────────────────────────────────
  Widget _buildRegisterForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Full Name'),
        _inputField(
          controller: _regNameCtrl,
          hint: 'Your full name',
          icon: Icons.person_outline,
          onSubmit: (_) => FocusScope.of(context).nextFocus(),
        ),
        const SizedBox(height: 16),
        _label('Email'),
        _inputField(
          controller: _regEmailCtrl,
          hint: 'you@example.com',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          onSubmit: (_) => FocusScope.of(context).nextFocus(),
        ),
        const SizedBox(height: 16),
        _label('Password'),
        _inputField(
          controller: _regPasswordCtrl,
          hint: 'Min. 6 characters',
          icon: Icons.lock_outline,
          obscure: _obscureReg,
          toggleObscure: () => setState(() => _obscureReg = !_obscureReg),
          onSubmit: (_) => _register(),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 4),
          child: Text(
            '🔒 Your data is stored securely.',
            style: GoogleFonts.nunito(color: _textMuted, fontSize: 12),
          ),
        ),
        if (_errorMsg.isNotEmpty) _errorWidget(),
        const SizedBox(height: 16),
        _primaryButton('Create Account →', _register),
      ],
    );
  }

  // ── Footer ────────────────────────────────────────────────
  Widget _buildFooter() {
    return Column(
      children: [
        // Divider with OR
        Row(
          children: [
            Expanded(child: Divider(color: _plumLight.withOpacity(0.2))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('SDG 4 — Quality Education 🌍',
                  style: GoogleFonts.nunito(color: _textMuted, fontSize: 11)),
            ),
            Expanded(child: Divider(color: _plumLight.withOpacity(0.2))),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _featurePill('🤖 AI Chat'),
            const SizedBox(width: 8),
            _featurePill('📝 Quizzes'),
            const SizedBox(width: 8),
            _featurePill('📅 Planner'),
          ],
        ),
      ],
    );
  }

  Widget _featurePill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _plum.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _plumLight.withOpacity(0.2)),
      ),
      child: Text(label,
          style: GoogleFonts.nunito(color: _textLight, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  // ── Reusable Widgets ──────────────────────────────────────
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: GoogleFonts.nunito(
          color: _textLight,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    VoidCallback? toggleObscure,
    void Function(String)? onSubmit,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      onSubmitted: onSubmit,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _textMuted, fontSize: 14),
        prefixIcon: Icon(icon, color: _textMuted, size: 20),
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: _textMuted,
                  size: 20,
                ),
                onPressed: toggleObscure,
              )
            : null,
        filled: true,
        fillColor: _card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _plumLight.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _plumLight.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _peach, width: 1.5),
        ),
      ),
    );
  }

  Widget _errorWidget() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFff8a80), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMsg,
              style: GoogleFonts.nunito(
                color: const Color(0xFFff8a80),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((_) => Colors.transparent),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: _loading
                ? null
                : const LinearGradient(colors: [_plum, _peach]),
            color: _loading ? _card : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: _loading
                ? const SizedBox(
                    height: 20, width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    label,
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}