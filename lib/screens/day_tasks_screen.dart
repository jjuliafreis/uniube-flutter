import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/task_tile.dart';

class DayTasksScreen extends StatefulWidget {
  const DayTasksScreen({super.key, required this.day});

  final DateTime day;

  @override
  State<DayTasksScreen> createState() => _DayTasksScreenState();
}

class _DayTasksScreenState extends State<DayTasksScreen> {
  String get _dataLabel {
    final dia = widget.day.day.toString().padLeft(2, '0');
    final mes = widget.day.month.toString().padLeft(2, '0');
    return '$dia/$mes/${widget.day.year}';
  }

  Future<String?> _painelTarefa({
    required String titulo,
    required String acao,
    String inicial = '',
  }) {
    final controller = TextEditingController(text: inicial);
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: kSoft,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: kPrimaryDark,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Descreva a tarefa'),
                onSubmitted: (value) => Navigator.of(ctx).pop(value),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(controller.text),
                  child: Text(acao),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _adicionar() async {
    final titulo = await _painelTarefa(titulo: 'Nova tarefa', acao: 'Adicionar');
    if (titulo != null && titulo.trim().isNotEmpty) {
      AppStore.instance.addTask(widget.day, titulo);
    }
  }

  Future<void> _editar(Task task) async {
    final titulo = await _painelTarefa(
      titulo: 'Editar tarefa',
      acao: 'Salvar',
      inicial: task.title,
    );
    if (titulo != null && titulo.trim().isNotEmpty) {
      AppStore.instance.editTask(widget.day, task, titulo);
    }
  }

  Future<void> _remover(Task task) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        titlePadding: const EdgeInsets.fromLTRB(24, 26, 24, 4),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        title: const Text(
          'Remover tarefa',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kPrimaryDark),
        ),
        content: Text(
          'Quer mesmo remover "${task.title}"?',
          style: const TextStyle(fontSize: 15, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF8A5A78))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kDanger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      AppStore.instance.removeTask(widget.day, task);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Tarefas',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 13, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  _dataLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionar,
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova tarefa', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final tasks = AppStore.instance.tasksOf(widget.day);
          if (tasks.isEmpty) {
            return _vazio();
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 110),
            itemCount: tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final task = tasks[i];
              return TaskTile(
                task: task,
                onToggle: () => AppStore.instance.toggleTask(widget.day, task),
                onEdit: () => _editar(task),
                onRemove: () => _remover(task),
              );
            },
          );
        },
      ),
    );
  }

  Widget _vazio() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.spa_rounded, size: 64, color: kPrimary.withOpacity(0.35)),
          const SizedBox(height: 16),
          const Text(
            'Nada para este dia ainda',
            style: TextStyle(color: kInk, fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'Toque em Nova tarefa para começar',
            style: TextStyle(color: Colors.black38, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
