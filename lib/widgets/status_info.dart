import 'package:flutter/material.dart';

import '../utils/constants.dart';

class StatusInfo {
  final String label;
  final Color color;

  StatusInfo({required this.label, required this.color});
}

class StatusHelper {
  static StatusInfo getStatus(String? status, {bool isNew = false}) {
    switch (status?.toLowerCase()) {
      case "registered":
        return StatusInfo(label: "New", color: isNew ? primaryColor : gWhiteColor);

      case "withdrawn":
        return StatusInfo(label: "Withdrawn", color: Colors.orange);

      case "eliminated":
        return StatusInfo(label: "Eliminated", color: cavaLinkErrorColor);

      case "active":
        return StatusInfo(label: "Qualified", color: Colors.green);

      case "disqualified":
        return StatusInfo(label: "Disqualified", color: cavaLinkErrorColor);

      default:
        return StatusInfo(label: "Unknown", color: gGreyColor);
    }
  }
}
