import 'package:flutter/material.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/month_calendar.dart';
import '../widgets/watermark.dart';
import 'day_tasks_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _abrirDia(DateTime dia) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DayTasksScreen(day: dia)),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _sair() {
    AppStore.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AppStore.instance.currentUser;
    final nome = (user != null && user.name.isNotEmpty) ? user.name : 'aluna';
    final ra = user?.ra ?? '';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: ra.isNotEmpty ? 74 : 58,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Olá, $nome!',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            if (ra.isNotEmpty)
              Text(
                'RA $ra',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _sair,
            icon: const Icon(Icons.exit_to_app_rounded),
            tooltip: 'Sair',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: kPrimary.withOpacity(0.10),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: MonthCalendar(
                selected: DateTime.now(),
                onSelect: _abrirDia,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.touch_app_rounded, size: 16, color: kPrimary.withOpacity(0.7)),
                const SizedBox(width: 6),
                Text(
                  'Toque em um dia para ver as tarefas',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: kInk.withOpacity(0.65),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Watermark(),
          ],
        ),
      ),
    );
  }
}
