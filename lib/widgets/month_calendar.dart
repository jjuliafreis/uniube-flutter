import 'package:flutter/material.dart';
import '../services/store.dart';
import '../theme.dart';

class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month;

  static const List<String> _meses = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  static const List<String> _semana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    _month = DateTime(widget.selected.year, widget.selected.month, 1);
  }

  void _mudarMes(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta, 1));
  }

  bool _mesmoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();
    final primeiroDiaSemana = _month.weekday % 7;
    final diasNoMes = DateTime(_month.year, _month.month + 1, 0).day;

    final celulas = <Widget>[];
    for (var i = 0; i < primeiroDiaSemana; i++) {
      celulas.add(const SizedBox());
    }
    for (var dia = 1; dia <= diasNoMes; dia++) {
      final data = DateTime(_month.year, _month.month, dia);
      celulas.add(
        _celula(
          data,
          dia,
          _mesmoDia(data, widget.selected),
          _mesmoDia(data, hoje),
          AppStore.instance.hasTasks(data),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_meses[_month.month - 1]} de ${_month.year}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: kPrimaryDark,
                  ),
                ),
              ),
              _setinha(Icons.keyboard_arrow_left_rounded, () => _mudarMes(-1)),
              const SizedBox(width: 8),
              _setinha(Icons.keyboard_arrow_right_rounded, () => _mudarMes(1)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: _semana
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: kPrimary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: celulas,
          ),
        ],
      ),
    );
  }

  Widget _setinha(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: kSoft.withOpacity(0.6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: kPrimaryDark, size: 22),
      ),
    );
  }

  Widget _celula(
    DateTime data,
    int dia,
    bool selecionado,
    bool hoje,
    bool temTarefa,
  ) {
    final Color fundo = selecionado
        ? kPrimary
        : hoje
            ? kSoft.withOpacity(0.55)
            : Colors.transparent;

    return GestureDetector(
      onTap: () => widget.onSelect(data),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$dia',
              style: TextStyle(
                fontSize: 14,
                fontWeight: selecionado ? FontWeight.w800 : FontWeight.w500,
                color: selecionado ? Colors.white : kInk,
              ),
            ),
            if (temTarefa && !selecionado)
              Positioned(
                bottom: 6,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: kPrimary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
