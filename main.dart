import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() => runApp(const AuroraApp());

// ══════════════════════════════════════════════
//  APP ROOT
// ══════════════════════════════════════════════
class AuroraApp extends StatelessWidget {
  const AuroraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF1A0A00)),
      home: const LoginScreen(),
    );
  }
}

// ══════════════════════════════════════════════
//  DESIGN TOKENS
// ══════════════════════════════════════════════
class T {
  static const Color ember = Color(0xFFFF6B35);
  static const Color sunrise = Color(0xFFFF9A5C);
  static const Color gold = Color(0xFFFFD166);
  static const Color rose = Color(0xFFFF4D6D);
  static const Color cardBg = Color(0xFF251007);
  static const Color inputBg = Color(0xFF1E0D05);
  static const Color textPrimary = Color(0xFFFFF0E0);
  static const Color textMuted = Color(0xFF9E7A6A);
  static const Color errorRed = Color(0xFFFF5252);

  static const Gradient bgGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A0A00), Color(0xFF3D1500), Color(0xFF1A0A00)],
    stops: [0.0, 0.5, 1.0],
  );
  static const Gradient profileGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D1A2D), Color(0xFF1A2D0D), Color(0xFF0D1A2D)],
    stops: [0.0, 0.5, 1.0],
  );
  static const Gradient helloGrad = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3D1500), Color(0xFF1A0A00), Color(0xFF0D0500)],
  );
  static const Gradient signupGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A001A), Color(0xFF1A003D), Color(0xFF0A001A)],
    stops: [0.0, 0.5, 1.0],
  );
}

// ══════════════════════════════════════════════
//  SHARED PAGE TRANSITION
// ══════════════════════════════════════════════
PageRouteBuilder<T> _slideRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, anim, __) => page,
  transitionsBuilder: (_, anim, __, child) => FadeTransition(
    opacity: anim,
    child: SlideTransition(
      position: Tween<Offset>(
          begin: const Offset(0.06, 0), end: Offset.zero)
          .animate(
          CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: child,
    ),
  ),
  transitionDuration: const Duration(milliseconds: 500),
);

// ══════════════════════════════════════════════
//  PAGE 1 — LOGIN (email + password)
// ══════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  String? _emailError;

  late AnimationController _entranceCtrl;
  late AnimationController _floatCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _float;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100));
    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);

    _fade = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceCtrl, curve: Curves.easeOutCubic));
    _float = Tween<double>(begin: -6, end: 6).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    Future.delayed(const Duration(milliseconds: 100),
            () {
          if (mounted) _entranceCtrl.forward();
        });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[\w\-.]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(email);

  Future<void> _handleLogin() async {
    final email = _emailCtrl.text.trim();
    setState(() {
      _emailError = email.isEmpty
          ? 'Email cannot be empty'
          : !_isValidEmail(email)
          ? 'Enter a valid email address'
          : null;
    });
    if (_emailError != null) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.push(
        context, _slideRoute(ProfileInfoScreen(email: email)));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(gradient: T.bgGrad),
        child: Stack(
          children: [
            const _AmbientOrbs(color1: T.rose, color2: T.gold),
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: FadeTransition(
                    opacity: _fade,
                    child: SlideTransition(
                      position: _slide,
                      child: Column(
                        children: [
                          const SizedBox(height: 32),

                          // Floating illustration
                          AnimatedBuilder(
                            animation: _float,
                            builder: (_, child) => Transform.translate(
                                offset: Offset(0, _float.value), child: child),
                            child: SizedBox(
                                width: 200,
                                height: 200,
                                child: CustomPaint(
                                    painter: _LoginIllustrationPainter())),
                          ),

                          const SizedBox(height: 36),

                          ShaderMask(
                            shaderCallback: (b) => const LinearGradient(
                                colors: [T.gold, T.sunrise, T.rose])
                                .createShader(b),
                            child: const Text('Welcome Back',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 38,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1)),
                          ),
                          const SizedBox(height: 8),
                          Text('Sign in to continue your journey',
                              style:
                              TextStyle(color: T.textMuted, fontSize: 15)),

                          const SizedBox(height: 32),

                          _Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('Email Address'),
                                const SizedBox(height: 8),
                                _GlowTextField(
                                  controller: _emailCtrl,
                                  hint: 'you@example.com',
                                  icon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  hasError: _emailError != null,
                                  onChanged: (_) {
                                    if (_emailError != null)
                                      setState(() => _emailError = null);
                                  },
                                ),
                                const SizedBox(height: 6),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: _emailError != null
                                      ? _InlineMessage(
                                      key: const ValueKey('err'),
                                      text: _emailError!,
                                      isError: true)
                                      : _InlineMessage(
                                      key: const ValueKey('hint'),
                                      text: 'Enter a valid email address',
                                      isError: false),
                                ),

                                const SizedBox(height: 20),

                                const _FieldLabel('Password'),
                                const SizedBox(height: 8),
                                _GlowTextField(
                                  controller: _passwordCtrl,
                                  hint: 'Enter your password',
                                  icon: Icons.lock_outline_rounded,
                                  obscure: _obscure,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                        _obscure
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: T.textMuted,
                                        size: 20),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                ),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {},
                                    style: TextButton.styleFrom(
                                        foregroundColor: T.sunrise,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8, horizontal: 4)),
                                    child: const Text('Forgot password?',
                                        style: TextStyle(fontSize: 13)),
                                  ),
                                ),

                                const SizedBox(height: 8),
                                _GradientButton(
                                  label: 'Continue',
                                  icon: Icons.arrow_forward_rounded,
                                  isLoading: _isLoading,
                                  onPressed: _handleLogin,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ── Sign-up footer — navigates to SignUpScreen ──
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Don't have an account? ",
                                  style: TextStyle(
                                      color: T.textMuted, fontSize: 14)),
                              GestureDetector(
                                onTap: () => Navigator.push(
                                    context, _slideRoute(const SignUpScreen())),
                                child: ShaderMask(
                                  shaderCallback: (b) =>
                                      const LinearGradient(
                                          colors: [T.ember, T.rose])
                                          .createShader(b),
                                  child: const Text('Sign up',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
//  PAGE — SIGN UP
// ══════════════════════════════════════════════
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with TickerProviderStateMixin {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  bool _agreedToTerms = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _termsError;

  String _selectedGender = 'Prefer not to say';
  final _genders = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  late AnimationController _entranceCtrl;
  late AnimationController _floatCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _float;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))
      ..repeat(reverse: true);

    _fade = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceCtrl, curve: Curves.easeOutCubic));
    _float = Tween<double>(begin: -5, end: 5).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    Future.delayed(const Duration(milliseconds: 80),
            () {
          if (mounted) _entranceCtrl.forward();
        });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _phoneCtrl.dispose();
    _dobCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  bool _isValidEmail(String e) =>
      RegExp(r'^[\w\-.]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(e);

  bool _isStrongPassword(String p) => p.length >= 8;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
              primary: Color(0xFF9B59F5),
              onPrimary: Colors.white,
              surface: Color(0xFF1A0A2E),
              onSurface: T.textPrimary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _dobCtrl.text =
      '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    }
  }

  Future<void> _handleSignUp() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;

    setState(() {
      _nameError = name.isEmpty ? 'Full name is required' : null;
      _emailError = email.isEmpty
          ? 'Email cannot be empty'
          : !_isValidEmail(email)
          ? 'Enter a valid email address'
          : null;
      _passwordError = password.isEmpty
          ? 'Password is required'
          : !_isStrongPassword(password)
          ? 'Password must be at least 8 characters'
          : null;
      _confirmError = confirm.isEmpty
          ? 'Please confirm your password'
          : confirm != password
          ? 'Passwords do not match'
          : null;
      _termsError = !_agreedToTerms ? 'You must agree to the terms' : null;
    });

    if (_nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmError != null ||
        _termsError != null) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isLoading = false);

    // Navigate to profile info screen (reuse existing page)
    Navigator.push(
        context,
        _slideRoute(ProfileInfoScreen(email: email)));
  }

  // Accent colours for the sign-up screen
  static const Color _accent = Color(0xFF9B59F5);
  static const Color _accent2 = Color(0xFF5B8AF5);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(gradient: T.signupGrad),
        child: Stack(
          children: [
            const _AmbientOrbs(
                color1: Color(0xFF9B59F5), color2: Color(0xFF5B8AF5)),
            SafeArea(
              child: Column(
                children: [
                  // ── Top bar ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: FadeTransition(
                      opacity: _fade,
                      child: Row(
                        children: [
                          _BackButton(),
                          const SizedBox(width: 12),
                          const Text('Create Account',
                              style: TextStyle(
                                  color: T.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700)),
                          const Spacer(),
                          _StepBadge(step: '1 / 3'),
                        ],
                      ),
                    ),
                  ),

                  Expanded(
                    child: FadeTransition(
                      opacity: _fade,
                      child: SlideTransition(
                        position: _slide,
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding:
                          const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            children: [
                              const SizedBox(height: 20),

                              // Floating illustration
                              AnimatedBuilder(
                                animation: _float,
                                builder: (_, child) => Transform.translate(
                                    offset: Offset(0, _float.value),
                                    child: child),
                                child: SizedBox(
                                    width: 140,
                                    height: 140,
                                    child: CustomPaint(
                                        painter:
                                        _SignUpIllustrationPainter())),
                              ),

                              const SizedBox(height: 12),

                              ShaderMask(
                                shaderCallback: (b) => const LinearGradient(
                                    colors: [
                                      Color(0xFF9B59F5),
                                      Color(0xFF5B8AF5),
                                      Color(0xFFAA80FF)
                                    ]).createShader(b),
                                child: const Text('Join Aurora',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1)),
                              ),
                              const SizedBox(height: 4),
                              Text('Start your journey today',
                                  style: TextStyle(
                                      color: T.textMuted, fontSize: 14)),

                              const SizedBox(height: 24),

                              // ── Section 1: Account Details ──
                              _Card(
                                accentColor: _accent,
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    _SectionHeader(
                                        icon: Icons.lock_person_outlined,
                                        label: 'Account Details',
                                        color: _accent),
                                    const SizedBox(height: 16),

                                    // Full name
                                    const _FieldLabel('Full Name *'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _nameCtrl,
                                      hint: 'e.g. Alex Johnson',
                                      icon: Icons.badge_outlined,
                                      accentColor: _accent,
                                      hasError: _nameError != null,
                                      onChanged: (_) {
                                        if (_nameError != null)
                                          setState(
                                                  () => _nameError = null);
                                      },
                                    ),
                                    if (_nameError != null) ...[
                                      const SizedBox(height: 6),
                                      _InlineMessage(
                                          text: _nameError!,
                                          isError: true),
                                    ],

                                    const SizedBox(height: 16),

                                    // Email
                                    const _FieldLabel('Email Address *'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _emailCtrl,
                                      hint: 'you@example.com',
                                      icon: Icons.email_outlined,
                                      keyboardType:
                                      TextInputType.emailAddress,
                                      accentColor: _accent,
                                      hasError: _emailError != null,
                                      onChanged: (_) {
                                        if (_emailError != null)
                                          setState(
                                                  () => _emailError = null);
                                      },
                                    ),
                                    if (_emailError != null) ...[
                                      const SizedBox(height: 6),
                                      _InlineMessage(
                                          text: _emailError!,
                                          isError: true),
                                    ],

                                    const SizedBox(height: 16),

                                    // Password
                                    const _FieldLabel('Password *'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _passwordCtrl,
                                      hint: 'Min. 8 characters',
                                      icon: Icons.lock_outline_rounded,
                                      obscure: _obscurePass,
                                      accentColor: _accent,
                                      hasError: _passwordError != null,
                                      onChanged: (_) {
                                        if (_passwordError != null)
                                          setState(
                                                  () => _passwordError = null);
                                      },
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                            _obscurePass
                                                ? Icons
                                                .visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: T.textMuted,
                                            size: 20),
                                        onPressed: () => setState(
                                                () => _obscurePass =
                                            !_obscurePass),
                                      ),
                                    ),
                                    if (_passwordError != null) ...[
                                      const SizedBox(height: 6),
                                      _InlineMessage(
                                          text: _passwordError!,
                                          isError: true),
                                    ],

                                    const SizedBox(height: 16),

                                    // Confirm password
                                    const _FieldLabel('Confirm Password *'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _confirmCtrl,
                                      hint: 'Repeat your password',
                                      icon:
                                      Icons.lock_reset_outlined,
                                      obscure: _obscureConfirm,
                                      accentColor: _accent,
                                      hasError: _confirmError != null,
                                      onChanged: (_) {
                                        if (_confirmError != null)
                                          setState(
                                                  () => _confirmError = null);
                                      },
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                            _obscureConfirm
                                                ? Icons
                                                .visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: T.textMuted,
                                            size: 20),
                                        onPressed: () => setState(
                                                () => _obscureConfirm =
                                            !_obscureConfirm),
                                      ),
                                    ),
                                    if (_confirmError != null) ...[
                                      const SizedBox(height: 6),
                                      _InlineMessage(
                                          text: _confirmError!,
                                          isError: true),
                                    ],
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              // ── Section 2: Personal Details (optional) ──
                              _Card(
                                accentColor: _accent2,
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    _SectionHeader(
                                        icon: Icons.person_outline_rounded,
                                        label: 'Personal Details',
                                        color: _accent2),
                                    const SizedBox(height: 4),
                                    Text('All fields below are optional',
                                        style: TextStyle(
                                            color: T.textMuted,
                                            fontSize: 12)),
                                    const SizedBox(height: 16),

                                    // Phone
                                    const _FieldLabel(
                                        'Phone Number (optional)'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _phoneCtrl,
                                      hint: '+1 234 567 8900',
                                      icon: Icons.phone_outlined,
                                      accentColor: _accent2,
                                      keyboardType: TextInputType.phone,
                                    ),

                                    const SizedBox(height: 16),

                                    // DOB
                                    const _FieldLabel(
                                        'Date of Birth (optional)'),
                                    const SizedBox(height: 8),
                                    GestureDetector(
                                      onTap: _pickDate,
                                      child: AbsorbPointer(
                                        child: _GlowTextField(
                                          controller: _dobCtrl,
                                          hint: 'DD / MM / YYYY',
                                          icon: Icons.cake_outlined,
                                          accentColor: _accent2,
                                          suffixIcon: const Icon(
                                              Icons.calendar_today_outlined,
                                              color: T.textMuted,
                                              size: 18),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    // City
                                    const _FieldLabel('City (optional)'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _cityCtrl,
                                      hint: 'e.g. New York',
                                      icon:
                                      Icons.location_city_outlined,
                                      accentColor: _accent2,
                                    ),

                                    const SizedBox(height: 16),

                                    // Gender
                                    const _FieldLabel('Gender (optional)'),
                                    const SizedBox(height: 8),
                                    _GenderPicker(
                                      selected: _selectedGender,
                                      options: _genders,
                                      accentColor: _accent2,
                                      onChanged: (v) => setState(
                                              () => _selectedGender = v),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              // ── Terms & Conditions ──
                              GestureDetector(
                                onTap: () => setState(
                                        () => _agreedToTerms = !_agreedToTerms),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: T.cardBg,
                                    borderRadius:
                                    BorderRadius.circular(16),
                                    border: Border.all(
                                        color: _termsError != null
                                            ? T.errorRed
                                            : _agreedToTerms
                                            ? _accent.withOpacity(0.5)
                                            : _accent.withOpacity(0.15)),
                                  ),
                                  child: Row(
                                    children: [
                                      AnimatedContainer(
                                        duration: const Duration(
                                            milliseconds: 200),
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: _agreedToTerms
                                              ? _accent
                                              : Colors.transparent,
                                          borderRadius:
                                          BorderRadius.circular(6),
                                          border: Border.all(
                                              color: _agreedToTerms
                                                  ? _accent
                                                  : T.textMuted,
                                              width: 1.5),
                                        ),
                                        child: _agreedToTerms
                                            ? const Icon(Icons.check,
                                            color: Colors.white,
                                            size: 14)
                                            : null,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            style: TextStyle(
                                                color: T.textMuted,
                                                fontSize: 13),
                                            children: [
                                              const TextSpan(
                                                  text: 'I agree to the '),
                                              TextSpan(
                                                  text: 'Terms of Service',
                                                  style: TextStyle(
                                                      color: _accent,
                                                      fontWeight:
                                                      FontWeight.w600)),
                                              const TextSpan(text: ' and '),
                                              TextSpan(
                                                  text: 'Privacy Policy',
                                                  style: TextStyle(
                                                      color: _accent,
                                                      fontWeight:
                                                      FontWeight.w600)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (_termsError != null) ...[
                                const SizedBox(height: 6),
                                Padding(
                                  padding:
                                  const EdgeInsets.only(left: 4),
                                  child: _InlineMessage(
                                      text: _termsError!, isError: true),
                                ),
                              ],

                              const SizedBox(height: 24),

                              _GradientButton(
                                label: 'Create My Account',
                                icon: Icons.rocket_launch_rounded,
                                isLoading: _isLoading,
                                colors: const [
                                  Color(0xFF9B59F5),
                                  Color(0xFF7040D0),
                                  Color(0xFF5B8AF5),
                                ],
                                glowColor: const Color(0xFF9B59F5),
                                onPressed: _handleSignUp,
                              ),

                              const SizedBox(height: 20),

                              // Login footer
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Text('Already have an account? ',
                                      style: TextStyle(
                                          color: T.textMuted,
                                          fontSize: 14)),
                                  GestureDetector(
                                    onTap: () =>
                                        Navigator.pop(context),
                                    child: ShaderMask(
                                      shaderCallback: (b) =>
                                          const LinearGradient(colors: [
                                            Color(0xFF9B59F5),
                                            Color(0xFF5B8AF5)
                                          ]).createShader(b),
                                      child: const Text('Sign in',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight:
                                              FontWeight.w700)),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
//  PAGE 2 — PROFILE INFO (name, phone, DOB, city)
// ══════════════════════════════════════════════
class ProfileInfoScreen extends StatefulWidget {
  final String email;

  const ProfileInfoScreen({super.key, required this.email});

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen>
    with TickerProviderStateMixin {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  String? _nameError;
  bool _isLoading = false;

  late AnimationController _entranceCtrl;
  late AnimationController _floatCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _float;

  String _selectedGender = 'Prefer not to say';
  final _genders = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))
      ..repeat(reverse: true);

    _fade = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceCtrl, curve: Curves.easeOutCubic));
    _float = Tween<double>(begin: -5, end: 5).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    Future.delayed(const Duration(milliseconds: 80),
            () {
          if (mounted) _entranceCtrl.forward();
        });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dobCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: now,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
              primary: T.ember,
              onPrimary: Colors.white,
              surface: Color(0xFF2D1200),
              onSurface: T.textPrimary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _dobCtrl.text =
      '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    }
  }

  Future<void> _handleContinue() async {
    final name = _nameCtrl.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Full name is required' : null;
    });
    if (_nameError != null) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.push(
        context,
        _slideRoute(HelloScreen(
          username: name,
          email: widget.email,
          phone: _phoneCtrl.text.trim(),
          dob: _dobCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          gender: _selectedGender,
        )));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(gradient: T.profileGrad),
        child: Stack(
          children: [
            const _AmbientOrbs(
                color1: Color(0xFF00D4FF), color2: Color(0xFF00FF88)),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: FadeTransition(
                      opacity: _fade,
                      child: Row(
                        children: [
                          _BackButton(),
                          const SizedBox(width: 12),
                          const Text('Your Profile',
                              style: TextStyle(
                                  color: T.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700)),
                          const Spacer(),
                          _StepBadge(step: '2 / 3'),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: FadeTransition(
                      opacity: _fade,
                      child: SlideTransition(
                        position: _slide,
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding:
                          const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            children: [
                              const SizedBox(height: 24),
                              AnimatedBuilder(
                                animation: _float,
                                builder: (_, child) => Transform.translate(
                                    offset: Offset(0, _float.value),
                                    child: child),
                                child: SizedBox(
                                    width: 160,
                                    height: 160,
                                    child: CustomPaint(
                                        painter:
                                        _ProfileIllustrationPainter())),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: T.cardBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: const Color(0xFF00D4FF)
                                          .withOpacity(0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified_outlined,
                                        color: Color(0xFF00D4FF), size: 14),
                                    const SizedBox(width: 6),
                                    Text(widget.email,
                                        style: const TextStyle(
                                            color: Color(0xFF00D4FF),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              _Card(
                                accentColor: const Color(0xFF00D4FF),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    _SectionHeader(
                                        icon: Icons.person_outline_rounded,
                                        label: 'Basic Info',
                                        color: const Color(0xFF00D4FF)),
                                    const SizedBox(height: 16),
                                    const _FieldLabel('Full Name *'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _nameCtrl,
                                      hint: 'e.g. Alex Johnson',
                                      icon: Icons.badge_outlined,
                                      accentColor: const Color(0xFF00D4FF),
                                      hasError: _nameError != null,
                                      onChanged: (_) {
                                        if (_nameError != null)
                                          setState(
                                                  () => _nameError = null);
                                      },
                                    ),
                                    if (_nameError != null) ...[
                                      const SizedBox(height: 6),
                                      _InlineMessage(
                                          text: _nameError!, isError: true),
                                    ],
                                    const SizedBox(height: 16),
                                    const _FieldLabel(
                                        'Phone Number (optional)'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _phoneCtrl,
                                      hint: '+1 234 567 8900',
                                      icon: Icons.phone_outlined,
                                      accentColor: const Color(0xFF00D4FF),
                                      keyboardType: TextInputType.phone,
                                    ),
                                    const SizedBox(height: 16),
                                    const _FieldLabel(
                                        'Date of Birth (optional)'),
                                    const SizedBox(height: 8),
                                    GestureDetector(
                                      onTap: _pickDate,
                                      child: AbsorbPointer(
                                        child: _GlowTextField(
                                          controller: _dobCtrl,
                                          hint: 'DD / MM / YYYY',
                                          icon: Icons.cake_outlined,
                                          accentColor: const Color(0xFF00D4FF),
                                          suffixIcon: const Icon(
                                              Icons.calendar_today_outlined,
                                              color: T.textMuted,
                                              size: 18),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    const _FieldLabel('City (optional)'),
                                    const SizedBox(height: 8),
                                    _GlowTextField(
                                      controller: _cityCtrl,
                                      hint: 'e.g. New York',
                                      icon: Icons.location_city_outlined,
                                      accentColor: const Color(0xFF00D4FF),
                                    ),
                                    const SizedBox(height: 16),
                                    const _FieldLabel('Gender (optional)'),
                                    const SizedBox(height: 8),
                                    _GenderPicker(
                                      selected: _selectedGender,
                                      options: _genders,
                                      onChanged: (v) => setState(
                                              () => _selectedGender = v),
                                    ),
                                    const SizedBox(height: 24),
                                    _GradientButton(
                                      label: 'Create My Profile',
                                      icon:
                                      Icons.check_circle_outline_rounded,
                                      isLoading: _isLoading,
                                      colors: const [
                                        Color(0xFF00D4FF),
                                        Color(0xFF0099CC),
                                        Color(0xFF00FF88),
                                      ],
                                      glowColor: const Color(0xFF00D4FF),
                                      onPressed: _handleContinue,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
//  PAGE 3 — HELLO SCREEN
// ══════════════════════════════════════════════
class HelloScreen extends StatefulWidget {
  final String username;
  final String email;
  final String phone;
  final String dob;
  final String city;
  final String gender;

  const HelloScreen({
    super.key,
    required this.username,
    required this.email,
    required this.phone,
    required this.dob,
    required this.city,
    required this.gender,
  });

  @override
  State<HelloScreen> createState() => _HelloScreenState();
}

class _HelloScreenState extends State<HelloScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _ringCtrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _float;
  late Animation<double> _ring;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))
      ..repeat(reverse: true);
    _ringCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat();

    _fade = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(
        parent: _entranceCtrl, curve: Curves.easeOutCubic));
    _float = Tween<double>(begin: -8, end: 8).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));
    _ring = Tween<double>(begin: 0, end: 2 * math.pi).animate(_ringCtrl);

    Future.delayed(const Duration(milliseconds: 80),
            () {
          if (mounted) _entranceCtrl.forward();
        });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    _ringCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: T.helloGrad),
        child: Stack(
          children: [
            const _AmbientOrbs(color1: T.rose, color2: T.gold),
            SafeArea(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            _BackButton(),
                            const Spacer(),
                            _StepBadge(step: '3 / 3'),
                          ],
                        ),
                        const SizedBox(height: 32),
                        AnimatedBuilder(
                          animation: _float,
                          builder: (_, child) => Transform.translate(
                              offset: Offset(0, _float.value), child: child),
                          child: AnimatedBuilder(
                            animation: _ring,
                            builder: (_, __) => SizedBox(
                                width: 200,
                                height: 200,
                                child: CustomPaint(
                                    painter: _WelcomeIllustrationPainter(
                                        _ring.value))),
                          ),
                        ),
                        const SizedBox(height: 32),
                        _HelloCard(
                          username: widget.username,
                          email: widget.email,
                          phone: widget.phone,
                          dob: widget.dob,
                          city: widget.city,
                          gender: widget.gender,
                        ),
                        const SizedBox(height: 20),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              '🔥 Dashboard',
                              '✨ Analytics',
                              '🚀 Settings',
                              '💬 Messages'
                            ]
                                .map((f) => Padding(
                              padding:
                              const EdgeInsets.only(right: 8),
                              child: _Chip(label: f),
                            ))
                                .toList(),
                          ),
                        ),
                        const Spacer(),
                        _GradientButton(
                          label: 'Explore the App',
                          icon: Icons.rocket_launch_rounded,
                          onPressed: () {},
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
//  HELLO CARD
// ══════════════════════════════════════════════
class _HelloCard extends StatelessWidget {
  final String username, email, phone, dob, city, gender;

  const _HelloCard({
    required this.username,
    required this.email,
    required this.phone,
    required this.dob,
    required this.city,
    required this.gender,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: T.cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: T.ember.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
              color: T.rose.withOpacity(0.1),
              blurRadius: 40,
              spreadRadius: -4,
              offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFF4D6D)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('✦  Profile Complete!',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5)),
          ),
          const SizedBox(height: 16),
          const Text('Hello,',
              style: TextStyle(
                  color: T.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  height: 1.1)),
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
                colors: [T.gold, T.ember, T.rose]).createShader(b),
            child: Text(
              username.isEmpty ? 'Friend' : username,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.5,
                  height: 1.0),
            ),
          ),
          const SizedBox(height: 6),
          Text('Welcome to the app! Your journey starts now. ✨',
              style:
              TextStyle(color: T.textMuted, fontSize: 13, height: 1.5)),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF3D1500), thickness: 1),
          const SizedBox(height: 12),
          _InfoRow(icon: Icons.email_outlined, label: 'Email', value: email),
          if (phone.isNotEmpty)
            _InfoRow(
                icon: Icons.phone_outlined, label: 'Phone', value: phone),
          if (dob.isNotEmpty)
            _InfoRow(icon: Icons.cake_outlined, label: 'DOB', value: dob),
          if (city.isNotEmpty)
            _InfoRow(
                icon: Icons.location_city_outlined,
                label: 'City',
                value: city),
          _InfoRow(
              icon: Icons.person_outline_rounded,
              label: 'Gender',
              value: gender),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: T.ember, size: 16),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(
                  color: T.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: T.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════
//  SHARED SMALL WIDGETS
// ══════════════════════════════════════════════
class _Card extends StatelessWidget {
  final Widget child;
  final Color accentColor;

  const _Card({required this.child, this.accentColor = T.ember});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: T.cardBg,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: accentColor.withOpacity(0.15)),
      boxShadow: [
        BoxShadow(
            color: accentColor.withOpacity(0.08),
            blurRadius: 40,
            spreadRadius: -4,
            offset: const Offset(0, 12)),
        BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 8)),
      ],
    ),
    child: child,
  );
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: T.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4));
}

class _InlineMessage extends StatelessWidget {
  final String text;
  final bool isError;

  const _InlineMessage(
      {super.key, required this.text, required this.isError});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(isError ? Icons.error_outline : Icons.info_outline,
          color: isError ? T.errorRed : T.textMuted, size: 14),
      const SizedBox(width: 5),
      Text(text,
          style: TextStyle(
              color: isError ? T.errorRed : T.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w400)),
    ],
  );
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SectionHeader(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 8),
      Text(label,
          style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3)),
    ],
  );
}

class _StepBadge extends StatelessWidget {
  final String step;

  const _StepBadge({required this.step});

  @override
  Widget build(BuildContext context) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: T.cardBg,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: T.ember.withOpacity(0.3)),
    ),
    child: Text('Step $step',
        style: const TextStyle(
            color: T.ember, fontSize: 12, fontWeight: FontWeight.w600)),
  );
}

class _Chip extends StatelessWidget {
  final String label;

  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: T.cardBg,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: T.ember.withOpacity(0.15)),
    ),
    child: Text(label,
        style: const TextStyle(
            color: T.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w500)),
  );
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Navigator.pop(context),
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: T.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: T.ember.withOpacity(0.2)),
      ),
      child: const Icon(Icons.arrow_back_ios_new_rounded,
          color: T.textPrimary, size: 18),
    ),
  );
}

// ══════════════════════════════════════════════
//  GENDER PICKER (with optional accentColor)
// ══════════════════════════════════════════════
class _GenderPicker extends StatelessWidget {
  final String selected;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final Color accentColor;

  const _GenderPicker({
    required this.selected,
    required this.options,
    required this.onChanged,
    this.accentColor = const Color(0xFF00D4FF),
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: options.map((g) {
      final active = g == selected;
      return GestureDetector(
        onTap: () => onChanged(g),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? accentColor.withOpacity(0.15)
                : T.inputBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: active
                    ? accentColor
                    : T.ember.withOpacity(0.12),
                width: active ? 1.5 : 1),
          ),
          child: Text(g,
              style: TextStyle(
                  color: active ? accentColor : T.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
        ),
      );
    }).toList(),
  );
}

// ══════════════════════════════════════════════
//  GLOW TEXT FIELD
// ══════════════════════════════════════════════
class _GlowTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final Color accentColor;
  final bool hasError;
  final ValueChanged<String>? onChanged;

  const _GlowTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.accentColor = T.ember,
    this.hasError = false,
    this.onChanged,
  });

  @override
  State<_GlowTextField> createState() => _GlowTextFieldState();
}

class _GlowTextFieldState extends State<_GlowTextField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.hasError
        ? T.errorRed
        : _focused
        ? widget.accentColor.withOpacity(0.7)
        : widget.accentColor.withOpacity(0.12);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: borderColor,
            width: (_focused || widget.hasError) ? 1.5 : 1),
        boxShadow: _focused && !widget.hasError
            ? [
          BoxShadow(
              color: widget.accentColor.withOpacity(0.18),
              blurRadius: 16,
              spreadRadius: -2)
        ]
            : widget.hasError
            ? [
          BoxShadow(
              color: T.errorRed.withOpacity(0.15),
              blurRadius: 12,
              spreadRadius: -2)
        ]
            : [],
      ),
      child: Focus(
        onFocusChange: (v) => setState(() => _focused = v),
        child: TextField(
          controller: widget.controller,
          obscureText: widget.obscure,
          keyboardType: widget.keyboardType,
          onChanged: widget.onChanged,
          style: const TextStyle(color: T.textPrimary, fontSize: 15),
          cursorColor: widget.accentColor,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
                color: T.textMuted.withOpacity(0.6), fontSize: 14),
            prefixIcon: Icon(widget.icon,
                color: widget.hasError
                    ? T.errorRed
                    : _focused
                    ? widget.accentColor
                    : T.textMuted,
                size: 20),
            suffixIcon: widget.suffixIcon,
            filled: true,
            fillColor: T.inputBg,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
//  GRADIENT BUTTON
// ══════════════════════════════════════════════
class _GradientButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback onPressed;
  final List<Color> colors;
  final Color glowColor;

  const _GradientButton({
    required this.label,
    required this.icon,
    this.isLoading = false,
    required this.onPressed,
    this.colors = const [
      Color(0xFFFF6B35),
      Color(0xFFFF4D6D),
      Color(0xFFFF9A5C)
    ],
    this.glowColor = T.rose,
  });

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(begin: 1.0, end: 0.95)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _scale,
    child: GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.colors),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: widget.glowColor.withOpacity(0.45),
                blurRadius: 20,
                spreadRadius: -4,
                offset: const Offset(0, 8)),
          ],
        ),
        child: Center(
          child: widget.isLoading
              ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2.5))
              : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3)),
              const SizedBox(width: 8),
              Icon(widget.icon, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    ),
  );
}

// ══════════════════════════════════════════════
//  AMBIENT ORBS
// ══════════════════════════════════════════════
class _AmbientOrbs extends StatelessWidget {
  final Color color1, color2;

  const _AmbientOrbs({required this.color1, required this.color2});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        Positioned(
          top: -size.width * 0.2,
          right: -size.width * 0.1,
          child: Container(
            width: size.width * 0.65,
            height: size.width * 0.65,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                color1.withOpacity(0.22),
                color1.withOpacity(0.06),
                Colors.transparent
              ]),
            ),
          ),
        ),
        Positioned(
          bottom: -size.width * 0.15,
          left: -size.width * 0.1,
          child: Container(
            width: size.width * 0.55,
            height: size.width * 0.55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                color2.withOpacity(0.15),
                color2.withOpacity(0.04),
                Colors.transparent
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════
//  SIGN UP ILLUSTRATION PAINTER
// ══════════════════════════════════════════════
class _SignUpIllustrationPainter extends CustomPainter {
  static const Color _accent = Color(0xFF9B59F5);
  static const Color _accent2 = Color(0xFF5B8AF5);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;

    // Outer ring
    canvas.drawCircle(
        Offset(cx, cy),
        size.width * 0.46,
        Paint()
          ..color = _accent.withOpacity(0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);

    // Glow circles
    canvas.drawCircle(Offset(cx, cy), size.width * 0.38,
        Paint()..color = _accent.withOpacity(0.08));
    canvas.drawCircle(
        Offset(cx, cy),
        size.width * 0.30,
        Paint()
          ..shader = RadialGradient(colors: [
            const Color(0xFF1A0A2E),
            const Color(0xFF0D0520)
          ]).createShader(Rect.fromCircle(
              center: Offset(cx, cy), radius: size.width * 0.30)));

    // Person silhouette - head
    canvas.drawCircle(
        Offset(cx, cy - 36),
        22,
        Paint()
          ..shader = const LinearGradient(
              colors: [Color(0xFFFFD0A0), Color(0xFFFFB880)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight)
              .createShader(
              Rect.fromLTWH(cx - 22, cy - 58, 44, 44)));

    // Hair
    canvas.drawPath(
        Path()
          ..moveTo(cx - 22, cy - 24)
          ..quadraticBezierTo(cx - 24, cy - 66, cx, cy - 68)
          ..quadraticBezierTo(cx + 24, cy - 66, cx + 22, cy - 24)
          ..quadraticBezierTo(cx + 14, cy - 56, cx, cy - 58)
          ..quadraticBezierTo(cx - 14, cy - 56, cx - 22, cy - 24)
          ..close(),
        Paint()..color = const Color(0xFF2D0A4A));

    // Body
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - 28, cy - 12, 56, 42),
            const Radius.circular(16)),
        Paint()
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF9B59F5), Color(0xFF5B8AF5)])
              .createShader(Rect.fromLTWH(cx - 28, cy - 12, 56, 42)));

    // Plus icon on body (sign up symbol)
    final plusPaint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 8, cy + 9), Offset(cx + 8, cy + 9), plusPaint);
    canvas.drawLine(Offset(cx, cy + 1), Offset(cx, cy + 17), plusPaint);

    // Orbiting dots
    for (int i = 0; i < 6; i++) {
      final a = (i / 6) * 2 * math.pi - math.pi / 6;
      canvas.drawCircle(
          Offset(cx + math.cos(a) * size.width * 0.44,
              cy + math.sin(a) * size.width * 0.44),
          i % 2 == 0 ? 3.5 : 2.5,
          Paint()
            ..color = i % 2 == 0
                ? _accent.withOpacity(0.7)
                : _accent2.withOpacity(0.5));
    }

    _sparkle(canvas, Offset(cx - 56, cy - 48), _accent.withOpacity(0.8), 6);
    _sparkle(canvas, Offset(cx + 58, cy - 36), _accent2.withOpacity(0.7), 5);
    _sparkle(canvas, Offset(cx + 50, cy + 40), _accent.withOpacity(0.6), 4);
  }

  void _sparkle(Canvas canvas, Offset c, Color color, double s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c.dx - s, c.dy), Offset(c.dx + s, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - s), Offset(c.dx, c.dy + s), p);
    final d = s * 0.6;
    canvas.drawLine(Offset(c.dx - d, c.dy - d), Offset(c.dx + d, c.dy + d), p);
    canvas.drawLine(
        Offset(c.dx + d, c.dy - d), Offset(c.dx - d, c.dy + d), p);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ══════════════════════════════════════════════
//  LOGIN ILLUSTRATION PAINTER
// ══════════════════════════════════════════════
class _LoginIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;

    canvas.drawCircle(Offset(cx, cy), size.width * 0.46,
        Paint()..color = T.ember.withOpacity(0.18));
    canvas.drawCircle(Offset(cx, cy), size.width * 0.38,
        Paint()..color = T.rose.withOpacity(0.10));
    canvas.drawCircle(
        Offset(cx, cy),
        size.width * 0.32,
        Paint()
          ..shader = const RadialGradient(
              colors: [Color(0xFF4D2010), Color(0xFF2D1200)])
              .createShader(Rect.fromCircle(
              center: Offset(cx, cy), radius: size.width * 0.32)));
    canvas.drawCircle(
        Offset(cx, cy - 44),
        28,
        Paint()
          ..shader = const LinearGradient(
              colors: [Color(0xFFFFD0A0), Color(0xFFFFB880)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight)
              .createShader(Rect.fromLTWH(cx - 28, cy - 72, 56, 56)));
    canvas.drawPath(
        Path()
          ..moveTo(cx - 28, cy - 52)
          ..quadraticBezierTo(cx - 30, cy - 82, cx, cy - 84)
          ..quadraticBezierTo(cx + 30, cy - 82, cx + 28, cy - 52)
          ..quadraticBezierTo(cx + 20, cy - 70, cx, cy - 72)
          ..quadraticBezierTo(cx - 20, cy - 70, cx - 28, cy - 52)
          ..close(),
        Paint()..color = const Color(0xFF3D1A00));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - 36, cy - 14, 72, 50),
            const Radius.circular(20)),
        Paint()
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFF6B35), Color(0xFFFF4D6D)])
              .createShader(Rect.fromLTWH(cx - 36, cy - 14, 72, 50)));
    final envPaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - 14, cy + 2, 28, 20),
            const Radius.circular(4)),
        envPaint);
    canvas.drawLine(Offset(cx - 14, cy + 2), Offset(cx, cy + 12), envPaint);
    canvas.drawLine(Offset(cx + 14, cy + 2), Offset(cx, cy + 12), envPaint);
    for (int i = 0; i < 8; i++) {
      final a = (i / 8) * 2 * math.pi - math.pi / 2;
      canvas.drawCircle(
          Offset(cx + math.cos(a) * size.width * 0.44,
              cy + math.sin(a) * size.width * 0.44),
          i % 2 == 0 ? 3.5 : 2.5,
          Paint()
            ..color = i % 2 == 0
                ? T.ember.withOpacity(0.7)
                : T.gold.withOpacity(0.5));
    }
    _sparkle(canvas, Offset(cx - 70, cy - 60), T.gold.withOpacity(0.8), 6);
    _sparkle(canvas, Offset(cx + 72, cy - 40), T.sunrise.withOpacity(0.7), 5);
    _sparkle(canvas, Offset(cx + 60, cy + 40), T.rose.withOpacity(0.6), 4);
  }

  void _sparkle(Canvas canvas, Offset c, Color color, double s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c.dx - s, c.dy), Offset(c.dx + s, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - s), Offset(c.dx, c.dy + s), p);
    final d = s * 0.6;
    canvas.drawLine(Offset(c.dx - d, c.dy - d), Offset(c.dx + d, c.dy + d), p);
    canvas.drawLine(
        Offset(c.dx + d, c.dy - d), Offset(c.dx - d, c.dy + d), p);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ══════════════════════════════════════════════
//  PROFILE ILLUSTRATION PAINTER
// ══════════════════════════════════════════════
class _ProfileIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final accent = const Color(0xFF00D4FF);

    canvas.drawCircle(Offset(cx, cy), size.width * 0.46,
        Paint()..color = accent.withOpacity(0.10));
    canvas.drawCircle(Offset(cx, cy), size.width * 0.36,
        Paint()..color = accent.withOpacity(0.06));
    canvas.drawCircle(
        Offset(cx, cy),
        size.width * 0.28,
        Paint()
          ..shader = RadialGradient(colors: [
            const Color(0xFF0D2A3D),
            const Color(0xFF061A2D)
          ]).createShader(Rect.fromCircle(
              center: Offset(cx, cy), radius: size.width * 0.28)));

    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - 34, cy - 26, 68, 50),
            const Radius.circular(10)),
        Paint()..color = const Color(0xFF0D2A3D));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - 34, cy - 26, 68, 50),
            const Radius.circular(10)),
        Paint()
          ..color = accent.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);

    canvas.drawCircle(Offset(cx - 18, cy - 4), 14,
        Paint()..color = accent.withOpacity(0.3));
    canvas.drawCircle(Offset(cx - 18, cy - 4), 10,
        Paint()..color = accent.withOpacity(0.7));

    final linePaint = Paint()
      ..color = accent.withOpacity(0.5)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(cx + 2, cy - 10), Offset(cx + 26, cy - 10), linePaint);
    linePaint.color = accent.withOpacity(0.25);
    canvas.drawLine(Offset(cx + 2, cy), Offset(cx + 22, cy), linePaint);
    canvas.drawLine(
        Offset(cx + 2, cy + 10), Offset(cx + 18, cy + 10), linePaint);

    for (int i = 0; i < 6; i++) {
      final a = (i / 6) * 2 * math.pi;
      canvas.drawCircle(
          Offset(cx + math.cos(a) * size.width * 0.44,
              cy + math.sin(a) * size.width * 0.44),
          3,
          Paint()..color = accent.withOpacity(0.5));
    }
    _sparkle(canvas, Offset(cx - 58, cy - 50), accent.withOpacity(0.7), 5);
    _sparkle(canvas, Offset(cx + 60, cy - 40), T.gold.withOpacity(0.7), 4);
    _sparkle(canvas, Offset(cx + 52, cy + 48), accent.withOpacity(0.5), 4);
  }

  void _sparkle(Canvas canvas, Offset c, Color color, double s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c.dx - s, c.dy), Offset(c.dx + s, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - s), Offset(c.dx, c.dy + s), p);
    final d = s * 0.6;
    canvas.drawLine(Offset(c.dx - d, c.dy - d), Offset(c.dx + d, c.dy + d), p);
    canvas.drawLine(
        Offset(c.dx + d, c.dy - d), Offset(c.dx - d, c.dy + d), p);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ══════════════════════════════════════════════
//  WELCOME ILLUSTRATION PAINTER (animated ring)
// ══════════════════════════════════════════════
class _WelcomeIllustrationPainter extends CustomPainter {
  final double ringAngle;

  _WelcomeIllustrationPainter(this.ringAngle);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final r = size.width * 0.42;

    canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..color = T.ember.withOpacity(0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);

    final d1x = cx + math.cos(ringAngle) * r;
    final d1y = cy + math.sin(ringAngle) * r;
    canvas.drawCircle(
        Offset(d1x, d1y), 10, Paint()..color = T.gold.withOpacity(0.2));
    canvas.drawCircle(Offset(d1x, d1y), 5, Paint()..color = T.gold);

    final d2x = cx + math.cos(ringAngle + math.pi * 0.7) * r;
    final d2y = cy + math.sin(ringAngle + math.pi * 0.7) * r;
    canvas.drawCircle(
        Offset(d2x, d2y), 9, Paint()..color = T.rose.withOpacity(0.2));
    canvas.drawCircle(Offset(d2x, d2y), 4, Paint()..color = T.rose);

    canvas.drawCircle(
        Offset(cx, cy),
        r * 0.8,
        Paint()
          ..shader = RadialGradient(colors: [
            T.ember.withOpacity(0.3),
            T.rose.withOpacity(0.1),
            Colors.transparent
          ]).createShader(
              Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.8)));

    canvas.drawCircle(
        Offset(cx, cy),
        r * 0.6,
        Paint()
          ..shader = const RadialGradient(
              colors: [Color(0xFF3D1500), Color(0xFF2D1000)])
              .createShader(
              Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.6)));

    canvas.drawCircle(
        Offset(cx, cy),
        38,
        Paint()
          ..shader = const LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFFF4D6D)])
              .createShader(Rect.fromLTWH(cx - 38, cy - 38, 76, 76)));
    canvas.drawPath(
        Path()
          ..moveTo(cx - 15, cy + 2)
          ..lineTo(cx - 4, cy + 13)
          ..lineTo(cx + 16, cy - 12),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke);

    _sparkle(
        canvas, Offset(cx - 70, cy - 30), T.gold.withOpacity(0.9), 7);
    _sparkle(
        canvas, Offset(cx + 68, cy + 20), T.sunrise.withOpacity(0.8), 6);
    _sparkle(
        canvas, Offset(cx + 20, cy - 80), T.rose.withOpacity(0.7), 5);
  }

  void _sparkle(Canvas canvas, Offset c, Color color, double s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c.dx - s, c.dy), Offset(c.dx + s, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - s), Offset(c.dx, c.dy + s), p);
    final d = s * 0.65;
    canvas.drawLine(Offset(c.dx - d, c.dy - d), Offset(c.dx + d, c.dy + d), p);
    canvas.drawLine(
        Offset(c.dx + d, c.dy - d), Offset(c.dx - d, c.dy + d), p);
  }

  @override
  bool shouldRepaint(_WelcomeIllustrationPainter old) =>
      old.ringAngle != ringAngle;
}