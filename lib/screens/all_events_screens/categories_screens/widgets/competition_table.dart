import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../controllers/models/auth_models/login_model.dart';
import '../../../../controllers/models/club_models/categories_model.dart';
import '../../../../controllers/models/club_models/events_model.dart';
import '../../../../controllers/models/club_models/paricipants_model.dart';
import '../../../../utils/constants.dart';

class CompetitionTable extends StatefulWidget {
  final UserDetails? userDetails;
  final Event? event;
  final Category? categories;
  final AgeGroups? ageGroups;
  final List<Participants> participants;
  const CompetitionTable({
    super.key,
    this.userDetails,
    this.event,
    this.categories,
    this.ageGroups,
    required this.participants,
  });

  @override
  State<CompetitionTable> createState() => _CompetitionTableState();
}

class _CompetitionTableState extends State<CompetitionTable> {
  static const double headerHeight = 48;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 1.h),
          _titleSection(),
          _tableHeader(),
          _tableBody(),
        ],
      ),
    );
  }

  // ---------------- TITLE ----------------
  Widget _titleSection() {
    return Column(
      children: [
        titleRow(
          child: Text(
            "${widget.event?.name}",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize14,
              fontFamily: fontBold,
              color: cavaLinkPrimaryColor,
            ),
          ),
        ),
        titleRow(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                "${widget.categories?.categoryName}",
                style: TextStyle(
                  fontSize: fontSize13,
                  fontFamily: fontBold,
                  color: gBlackColor,
                ),
              ),
              Text(
                "${widget.ageGroups?.ageGroupName}",
                style: TextStyle(
                  fontSize: fontSize13,
                  fontFamily: fontBold,
                  color: gBlackColor,
                ),
              ),
            ],
          ),
        ),
        titleRow(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Row(
                children: [
                  Text(
                    "DATE : ",
                    style: TextStyle(
                      fontSize: fontSize09,
                      fontFamily: fontBook,
                      color: gBlackColor,
                    ),
                  ),
                  Text(
                    "${widget.event?.eventStartDate}",
                    style: TextStyle(
                      fontSize: fontSize12,
                      fontFamily: fontMedium,
                      color: gBlackColor,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    "Course Walk : ",
                    style: TextStyle(
                      fontSize: fontSize09,
                      fontFamily: fontBook,
                      color: gBlackColor,
                    ),
                  ),
                  Text(
                    "${widget.event?.eventStartDate}",
                    style: TextStyle(
                      fontSize: fontSize12,
                      fontFamily: fontMedium,
                      color: gBlackColor,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    "Start Time : ",
                    style: TextStyle(
                      fontSize: fontSize09,
                      fontFamily: fontBook,
                      color: gBlackColor,
                    ),
                  ),
                  Text(
                    "${widget.event?.eventStartDate}",
                    style: TextStyle(
                      fontSize: fontSize12,
                      fontFamily: fontMedium,
                      color: gBlackColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget titleRow({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        color: const Color(0xFFE9F1DF),
      ),
      child: child,
    );
  }

  // ---------------- HEADER ----------------
  Widget _tableHeader() {
    return Table(
      border: TableBorder.all(color: Colors.black),
      columnWidths: _columnWidths(),
      children: [
        TableRow(
          children: _headerCells([
            'START\nTIME',
            'SL.\nNO.',
            'FEI Rider ID\nNo.',
            'FEI Rider ID',
            'Rider',
            'Exhibitor',
            'Horse FEI ID',
            'Horse FEI ID',
            'Name of Horse',
            // 'Round A\nPenalties',
          ]),
        ),
      ],
    );
  }

  List<Widget> _headerCells(List<String> titles) {
    return titles
        .map(
          (t) => Container(
            height: headerHeight,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(4),
            color: const Color(0xFFFFE699),
            child: Text(
              t,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize12,
                  color: cavaLinkPrimaryColor,
              ),
            ),
          ),
        )
        .toList();
  }

  // ---------------- BODY ----------------
  Widget _tableBody() {
    return Table(
      border: TableBorder.all(color: Colors.black),
      columnWidths: _columnWidths(),
      children: List.generate(
        widget.participants.length,
        (index) => _dataRow(
          widget.participants[index],
          index + 1, // SL NO
        ),
      ),
    );
  }

  TableRow _dataRow(Participants p, int slNo) {
    return TableRow(
      children: [
        _cell(p.ageGroups?.startTime ?? ''), // START TIME
        _cell(slNo.toString()), // SL NO
        _cell(p.riderId.toString()), // FEI Rider ID No
        _cell(p.riderEfiId ?? ''), // FEI Rider ID
        _cell(p.riderName ?? ''), // Rider
        _cell(p.clubName ?? ''), // Exhibitor
        _cell(p.horseId.toString()), // Horse FEI ID
        _cell(p.horseEfiId ?? ''), // Horse FEI ID
        _cell(p.horseName ?? ''), // Name of Horse
        // _cell(p.jumpingPenalty ?? ''),                           // Round A Penalties
      ],
    );
  }

  Widget _cell(String text) {
    return Container(
      padding: const EdgeInsets.all(6),
      alignment: Alignment.center,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
            fontFamily: fontMedium, fontSize: fontSize10, color: gBlackColor),
      ),
    );
  }

  // ---------------- COLUMN WIDTHS ----------------
  Map<int, TableColumnWidth> _columnWidths() {
    return const {
      0: FlexColumnWidth(1.1),
      1: FlexColumnWidth(0.8),
      2: FlexColumnWidth(1.2),
      3: FlexColumnWidth(1.2),
      4: FlexColumnWidth(2.2),
      5: FlexColumnWidth(1.5),
      6: FlexColumnWidth(1.2),
      7: FlexColumnWidth(1.2),
      8: FlexColumnWidth(2.2),
      9: FlexColumnWidth(1.3),
    };
  }
}
