import 'package:flutter/material.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/auth_shell.dart';
import 'register_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _entrar() {
    final ok = AppStore.instance.login(
      email: _email.text,
      password: _senha.text,
    );
    if (!ok) {
      setState(() => _erro = 'Email ou senha incorretos.');
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _irParaCadastro() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Olá de novo',
      subtitle: 'Acesse a sua conta e veja as tarefas do dia.',
      fields: [
        LabeledField(
          label: 'Email',
          controller: _email,
          icon: Icons.alternate_email_rounded,
          keyboard: TextInputType.emailAddress,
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
      action: ElevatedButton(onPressed: _entrar, child: const Text('Entrar')),
      footer: TextButton(
        onPressed: _irParaCadastro,
        child: const Text.rich(
          TextSpan(
            text: 'Ainda não tem conta? ',
            style: TextStyle(color: Color(0xFF8A5A78)),
            children: [
              TextSpan(
                text: 'Criar agora',
                style: TextStyle(color: kPrimaryDark, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
