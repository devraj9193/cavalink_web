import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../../utils/constants.dart';

class FixedColumnWidget extends StatelessWidget {
  final List<DataRow> rowList;
  final String title;
  final String status;

  const FixedColumnWidget({
    super.key,
    required this.rowList,
    required this.title,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return DataTable(
      showCheckboxColumn: false,
      dataRowMinHeight: 7.h,
      dataRowMaxHeight: 17.h,
      dataTextStyle: TextStyle(
        fontFamily: fontMedium,
        fontSize: fontSize12,
        color: gBlackColor,
      ),
      headingTextStyle: TextStyle(
        fontFamily: fontMedium,
        fontSize: fontSize15,
        color: gHintTextColor,
      ),
      columns: [
        DataColumn(label: Text(title)),
        DataColumn(label: Text(status)),
      ],
      rows: rowList,
    );
  }
}
