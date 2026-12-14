import 'package:cavalink_web/utils/constants.dart';
import 'package:flutter/material.dart';

class MultiSelectDropdown extends StatefulWidget {
  final String hint;
  final List<DropdownMenuItem<String>> items;
  final List<String> selectedValues;
  final Function(List<String>) onChanged;

  const MultiSelectDropdown({
    super.key,
    required this.hint,
    required this.items,
    required this.selectedValues,
    required this.onChanged,
  });

  @override
  State<MultiSelectDropdown> createState() => _MultiSelectDropdownState();
}

class _MultiSelectDropdownState extends State<MultiSelectDropdown> {
  bool isOpen = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => isOpen = !isOpen),
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: gWhiteColor,
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                // Selected chips
                ...widget.selectedValues.map((id) {
                  final item = widget.items.firstWhere((e) => e.value == id,
                      orElse: () =>
                          DropdownMenuItem(value: '', child: Text('')));
                  final label = (item.child as Text).data ?? '';

                  return Chip(
                    label: Text(
                      label,
                      style: TextStyle(
                        color: gBlackColor,
                        fontFamily: fontMedium,
                        fontSize: fontSize12,
                      ),
                    ),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      final newList = [...widget.selectedValues];
                      newList.remove(id);
                      widget.onChanged(newList);
                    },
                  );
                }),

                if (widget.selectedValues.isEmpty)
                  Text(
                    widget.hint,
                    style: TextStyle(
                      color: gHintTextColor,
                      fontFamily: fontBook,
                      fontSize: fontSize09,
                    ),
                  ),
              ],
            ),
          ),
        ),

        // dropdown list
        if (isOpen)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade400),
              color: Colors.white,
            ),
            child: ListView(
              shrinkWrap: true,
              children: widget.items.map((item) {
                final id = item.value ?? '';
                final label = (item.child as Text).data ?? '';
                final selected = widget.selectedValues.contains(id);

                return InkWell(
                  onTap: () {
                    final newList = [...widget.selectedValues];
                    if (selected) {
                      newList.remove(id);
                    } else {
                      newList.add(id);
                    }

                    widget.onChanged(newList);

                    setState(() => isOpen = false); // CLOSE on select
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    color: selected ? Colors.blue.shade100 : Colors.white,
                    child: Text(
                      label,
                      style: TextStyle(
                        color: gHintTextColor,
                        fontFamily: fontMedium,
                        fontSize: fontSize12,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
