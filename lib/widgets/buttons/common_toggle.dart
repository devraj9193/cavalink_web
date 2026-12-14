import 'package:flutter/material.dart';

import '../../utils/constants.dart';

class CommonToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String onTooltip;
  final String offTooltip;

  final double width;
  final double height;
  final double circleSize;
  final double padding;
  final double borderRadius;
  final Duration duration;

  const CommonToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onTooltip,
    required this.offTooltip,
    this.width = 38,
    this.height = 20,
    this.circleSize = 14,
    this.padding = 3,
    this.borderRadius = 20,
    this.duration = const Duration(milliseconds: 220),
  });

  @override
  State<CommonToggle> createState() => _CommonToggleState();
}

class _CommonToggleState extends State<CommonToggle> {
  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.value
          ? widget.onTooltip
          : widget.offTooltip,
      child: GestureDetector(
        onTap: () => widget.onChanged(!widget.value),
        child: AnimatedContainer(
          duration: widget.duration,
          curve: Curves.easeOut,
          width: widget.width,
          height: widget.height,
          padding: EdgeInsets.all(widget.padding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            color: widget.value
                ? cavaLinkPrimaryButtonColor
                : Colors.grey.shade300,
          ),
          child: AnimatedAlign(
            duration: widget.duration,
            curve: Curves.easeOut,
            alignment: widget.value
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              width: widget.circleSize,
              height: widget.circleSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}