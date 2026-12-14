import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../utils/constants.dart';
import '../../../../utils/opacity_to_alpha.dart';

class FenceBoxWidget extends StatelessWidget {
  final String resultCode;
  final String fenceNo;

  const FenceBoxWidget({
    super.key,
    required this.resultCode,
    required this.fenceNo,
  });

  Color _getColor() {
    switch (resultCode.toUpperCase()) {
      case "P":
        return Colors.green;
      case "R1":
        return Colors.orange;
      case "R2":
      case "4":
        return Colors.red;
      default:
        return gHintTextColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border(
          bottom: BorderSide(color: color, width: 8),
        ),
        boxShadow: [
          BoxShadow(
            color: gHintTextColor.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: Offset(2, 0),
          ),
        ],
        color: gWhiteColor,
      ),
      child: Column(
        children: [
          // RESULT
          Expanded(
            flex: 2,
            child: Center(
              child: resultCode.toUpperCase() == "P"
                  ? Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 3.h,
                    )
                  : Text(
                      resultCode,
                      style: TextStyle(
                        fontSize: fontSize13,
                        fontFamily: fontBold,
                        color: color,
                      ),
                    ),
            ),
          ),

          // FENCE NAME
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                border: Border(
                  top: BorderSide(
                    color:
                        gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                fenceNo,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: fontMedium,
                  color: gHintTextColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
