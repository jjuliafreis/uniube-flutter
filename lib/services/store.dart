import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class Account {
  Account({
    required this.name,
    required this.email,
    required this.ra,
    required this.password,
  });

  final String name;
  final String email;
  final String ra;
  final String password;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'ra': ra,
        'password': password,
      };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        name: json['name'] as String,
        email: json['email'] as String,
        ra: (json['ra'] as String?) ?? '',
        password: json['password'] as String,
      );
}

class AppStore extends ChangeNotifier {
  AppStore._();

  static final AppStore instance = AppStore._();

  static const String _kAccounts = 'julia_accounts';
  static const String _kTasks = 'julia_tasks';

  final Map<String, Account> _accounts = {};
  final Map<String, List<Task>> _tasksByDay = {};
  int _seq = 0;

  SharedPreferences? _prefs;
  Account? currentUser;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _carregarContas();
    _carregarTarefas();
  }

  String _dayKey(DateTime day) {
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return '${day.year}-$m-$d';
  }

  void _carregarContas() {
    final raw = _prefs?.getString(_kAccounts);
    if (raw == null) {
      return;
    }
    final data = jsonDecode(raw) as Map<String, dynamic>;
    data.forEach((key, value) {
      _accounts[key] = Account.fromJson(value as Map<String, dynamic>);
    });
  }

  void _carregarTarefas() {
    final raw = _prefs?.getString(_kTasks);
    if (raw == null) {
      return;
    }
    final data = jsonDecode(raw) as Map<String, dynamic>;
    var maior = 0;
    data.forEach((day, lista) {
      final tarefas = (lista as List).map((e) {
        final m = e as Map<String, dynamic>;
        final id = m['id'] as String;
        final numero = int.tryParse(id.replaceAll('t', '')) ?? 0;
        if (numero > maior) {
          maior = numero;
        }
        return Task(
          id: id,
          title: m['title'] as String,
          done: m['done'] as bool,
        );
      }).toList();
      _tasksByDay[day] = tarefas;
    });
    _seq = maior;
  }

  void _salvarContas() {
    final map = _accounts.map((key, value) => MapEntry(key, value.toJson()));
    _prefs?.setString(_kAccounts, jsonEncode(map));
  }

  void _salvarTarefas() {
    final map = _tasksByDay.map(
      (key, value) => MapEntry(
        key,
        value
            .map((t) => {'id': t.id, 'title': t.title, 'done': t.done})
            .toList(),
      ),
    );
    _prefs?.setString(_kTasks, jsonEncode(map));
  }

  bool register({
    required String name,
    required String email,
    required String ra,
    required String password,
  }) {
    final key = email.trim().toLowerCase();
    if (key.isEmpty || _accounts.containsKey(key)) {
      return false;
    }
    _accounts[key] = Account(
      name: name.trim(),
      email: key,
      ra: ra.trim(),
      password: password,
    );
    _salvarContas();
    return true;
  }

  bool login({required String email, required String password}) {
    final key = email.trim().toLowerCase();
    final account = _accounts[key];
    if (account == null || account.password != password) {
      return false;
    }
    currentUser = account;
    notifyListeners();
    return true;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  List<Task> tasksOf(DateTime day) {
    final list = List<Task>.from(_tasksByDay[_dayKey(day)] ?? const []);
    list.sort((a, b) {
      if (a.done != b.done) {
        return a.done ? 1 : -1;
      }
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
    return list;
  }

  void addTask(DateTime day, String title) {
    final clean = title.trim();
    if (clean.isEmpty) {
      return;
    }
    _seq += 1;
    _tasksByDay.putIfAbsent(_dayKey(day), () => []).add(
          Task(id: 't$_seq', title: clean),
        );
    _salvarTarefas();
    notifyListeners();
  }

  void toggleTask(DateTime day, Task task) {
    task.done = !task.done;
    _salvarTarefas();
    notifyListeners();
  }

  void editTask(DateTime day, Task task, String title) {
    final clean = title.trim();
    if (clean.isEmpty) {
      return;
    }
    task.title = clean;
    _salvarTarefas();
    notifyListeners();
  }

  void removeTask(DateTime day, Task task) {
    _tasksByDay[_dayKey(day)]?.removeWhere((t) => t.id == task.id);
    _salvarTarefas();
    notifyListeners();
  }

  bool hasTasks(DateTime day) {
    final list = _tasksByDay[_dayKey(day)];
    return list != null && list.isNotEmpty;
  }
}
