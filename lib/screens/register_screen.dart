import 'package:flutter/material.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/auth_shell.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _ra = TextEditingController();
  final _senha = TextEditingController();
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _ra.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _cadastrar() {
    if (_nome.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        _ra.text.trim().isEmpty ||
        _senha.text.isEmpty) {
      setState(() => _erro = 'Preencha todos os campos.');
      return;
    }
    final ok = AppStore.instance.register(
      name: _nome.text,
      email: _email.text,
      ra: _ra.text,
      password: _senha.text,
    );
    if (!ok) {
      setState(() => _erro = 'Este email já está cadastrado.');
      return;
    }
    AppStore.instance.login(email: _email.text, password: _senha.text);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Vamos começar',
      subtitle: 'Crie a sua conta para organizar a rotina.',
      fields: [
        LabeledField(
          label: 'Nome',
          controller: _nome,
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Email',
          controller: _email,
          icon: Icons.alternate_email_rounded,
          keyboard: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'RA',
          controller: _ra,
          icon: Icons.badge_outlined,
          keyboard: TextInputType.number,
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Senha',
          controller: _senha,
          icon: Icons.lock_outline_rounded,
          obscure: true,
        ),
        if (_erro != null) ...[
          const SizedBox(height: 14),
          Text(
            _erro!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kDanger, fontWeight: FontWeight.w600),
          ),
        ],
      ],
      action: ElevatedButton(
        onPressed: _cadastrar,
        child: const Text('Criar conta'),
      ),
      footer: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text.rich(
          TextSpan(
            text: 'Já tem conta? ',
            style: TextStyle(color: Color(0xFF8A5A78)),
            children: [
              TextSpan(
                text: 'Entrar',
                style: TextStyle(color: kPrimaryDark, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
