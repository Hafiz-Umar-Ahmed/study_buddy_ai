import 'package:flutter/material.dart';

class MultidaysSelector extends StatefulWidget {
  final Color color;
  final Function(String) onSelectionChanged;

  const MultidaysSelector({
    super.key,
    required this.color,
    required this.onSelectionChanged,
  });

  @override
  State<MultidaysSelector> createState() => _MultidaysSelectorState();
}

class _MultidaysSelectorState extends State<MultidaysSelector> {
  final List<_DayModel> _days = [
    _DayModel(name: 'Mon'),
    _DayModel(name: 'Tue'),
    _DayModel(name: 'Wed'),
    _DayModel(name: 'Thu'),
    _DayModel(name: 'Fri'),
    _DayModel(name: 'Sat'),
    _DayModel(name: 'Sun'),
  ];

  void _onDayTapped(int index) {
    setState(() {
      _days[index].isChecked = !_days[index].isChecked;
    });
    widget.onSelectionChanged(getSelectedDaysString());
  }

  String getSelectedDaysString() {
    return _days
        .where((day) => day.isChecked)
        .map((day) => day.name)
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(_days.length, (index) {
            final day = _days[index];
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: FilterChip(
                label: Text(day.name, style: TextStyle(color: Colors.black)),
                selected: day.isChecked,
                selectedColor: widget.color,
                onSelected: (_) => _onDayTapped(index),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _DayModel {
  final String name;
  bool isChecked;
  _DayModel({required this.name, this.isChecked = false});
}
