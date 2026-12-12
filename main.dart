import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String supabasePublishableKey =
    String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

const Color gold = Color(0xFFE7B96F);
const Color deepBlack = Color(0xFF090909);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabasePublishableKey,
    );
  }

  runApp(const SouhaApp());
}

class SouhaApp extends StatelessWidget {
  const SouhaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SouhaApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: deepBlack,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _openAuth(BuildContext context, {required bool createAccount}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AuthScreen(createAccount: createAccount),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/welcome_girl.png',
            fit: BoxFit.cover,
            alignment: const Alignment(0.5, 0.42),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xB8000000),
                  Color(0x16000000),
                  Color(0x4A000000),
                  Color(0xF5000000),
                ],
                stops: [0.0, 0.34, 0.63, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const _BrandMark(),
                  const SizedBox(height: 12),
                  const Text(
                    'Connect  •  Share  •  Belong',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFF4D9AE),
                      fontSize: 13,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Spacer(flex: 5),
                  const Text(
                    'A different world together',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1.12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Share your thoughts...\nBe part of something greater.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFE9E2D9),
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: () =>
                          _openAuth(context, createAccount: true),
                      style: FilledButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: const Color(0xFF17110A),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Create Account   →'),
                    ),
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () =>
                          _openAuth(context, createAccount: false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: gold, width: 1.2),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(fontSize: 15),
                      ),
                      child: const Text('Sign In'),
                    ),
                  ),
                  SizedBox(height: size.height < 700 ? 8 : 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'S',
          style: TextStyle(
            fontSize: 76,
            height: 0.95,
            fontWeight: FontWeight.w300,
            color: gold,
            fontFamily: 'serif',
            shadows: [
              Shadow(
                color: gold.withValues(alpha: 0.35),
                blurRadius: 18,
              ),
            ],
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'SouhaApp',
          style: TextStyle(
            color: Color(0xFFFFE0AF),
            fontSize: 31,
            height: 1,
            fontFamily: 'serif',
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class AuthScreen extends StatefulWidget {
  final bool createAccount;

  const AuthScreen({super.key, required this.createAccount});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;
  bool _obscurePassword = true;
  String _message = '';

  Future<void> _submit() async {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      setState(() => _message =
          'Supabase settings are missing. Check the GitHub Actions secrets.');
      return;
    }

    setState(() {
      _busy = true;
      _message = '';
    });

    try {
      final auth = Supabase.instance.client.auth;
      if (widget.createAccount) {
        final response = await auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (response.session == null) {
          _message = 'Check your email to confirm your account.';
        } else {
          _message = 'Your account has been created.';
        }
      } else {
        await auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        _message = 'Signed in successfully.';
      }
    } on AuthException catch (e) {
      _message = e.message;
    } catch (_) {
      _message = 'Could not connect. Check your internet connection.';
    }

    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.createAccount ? 'Create your account' : 'Welcome back';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: deepBlack,
        foregroundColor: gold,
        title: const Text('SouhaApp'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _BrandMark(),
                const SizedBox(height: 28),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFFFE0AF),
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                _field(
                  controller: _emailController,
                  label: 'Email address',
                  icon: Icons.mail_outline,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline, color: gold),
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: gold,
                      ),
                    ),
                    labelStyle: const TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFF6F5837)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: gold, width: 1.4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _busy ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: const Color(0xFF17110A),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(_busy
                        ? 'Please wait...'
                        : widget.createAccount
                            ? 'Create Account'
                            : 'Sign In'),
                  ),
                ),
                if (_message.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    _message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFFFD99B)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: gold),
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF6F5837)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: gold, width: 1.4),
        ),
      ),
    );
  }
}
