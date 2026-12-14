import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../../utils/constants.dart';

class ScrollableColumnWidget extends StatelessWidget {
  final List<DataRow> rowList;
  final List<DataColumn> columnList;

  const ScrollableColumnWidget({
    super.key,
    required this.rowList,
    required this.columnList,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        showCheckboxColumn: false,
        columnSpacing: 40,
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
        dataRowMinHeight: 7.h,
        dataRowMaxHeight: 17.h,
        columns: columnList,
        rows: rowList,
      ),
    );
  }
}
