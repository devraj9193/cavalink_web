import 'package:cavalink_web/utils/responsive_helper.dart';
import 'package:flutter/material.dart';

import '../../utils/constants.dart';

class CommonActionIcon extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const CommonActionIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<CommonActionIcon> createState() => _CommonActionIconState();
}

class _CommonActionIconState extends State<CommonActionIcon> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final res = ScreenSizeHelper(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Tooltip(
          message: widget.tooltip,
          child: Card(
            elevation: isHovered ? 4 : 2,
            margin: EdgeInsets.zero,
            color: isHovered ? cavaLinkPrimaryColor : gWhiteColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: BorderSide(
                color: cavaLinkPrimaryColor,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                widget.icon,
                color: isHovered ? gWhiteColor : cavaLinkPrimaryColor,
                size: res.isMobile || res.isTablet ? 13 : 15,
              ),
            ),
          ),
        ),
      ),
    );
  }
}