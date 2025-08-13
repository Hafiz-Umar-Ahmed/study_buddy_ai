import 'package:flutter/material.dart';
import 'package:study_buddy_ai/models/module.dart';

class ModuleTypeDropdown extends StatefulWidget {
  final ModuleType? initialValue;
  final ValueChanged<ModuleType> onChanged;

  const ModuleTypeDropdown({
    super.key,
    this.initialValue,
    required this.onChanged,
  });

  @override
  State<ModuleTypeDropdown> createState() => _ModuleTypeDropdownState();
}

class _ModuleTypeDropdownState extends State<ModuleTypeDropdown> {
  late ModuleType _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialValue ?? ModuleType.exploration;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: DropdownButton<ModuleType>(
        value: _selectedType,
        hint: Text('Module Type'),
        isExpanded: true,
        items: ModuleType.values.map((type) {
          return DropdownMenuItem<ModuleType>(
            value: type,
            child: Text(moduleTypeToReadable(type)),
          );
        }).toList(),
        onChanged: (ModuleType? newValue) {
          if (newValue != null) {
            setState(() {
              _selectedType = newValue;
            });
            widget.onChanged(newValue);
          }
        },
      ),
    );
  }
}
