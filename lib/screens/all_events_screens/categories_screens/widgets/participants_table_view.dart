import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:horizontal_data_table/horizontal_data_table.dart';

import '../../../../controllers/models/auth_models/login_model.dart';
import '../../../../controllers/models/club_models/categories_model.dart';
import '../../../../controllers/models/club_models/events_model.dart';
import '../../../../controllers/models/club_models/paricipants_model.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/navigation_helper.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/status_info.dart';
import '../fence_screen.dart';
import '../results_screen.dart';

class ParticipantsTableView extends StatefulWidget {
  final List<Participants> lst;
  final UserDetails? userDetails;
  final Event event;
  final Category categories;
  final AgeGroups ageGroups;
  final String backRoute;

  const ParticipantsTableView({
    super.key,
    required this.lst,
    this.userDetails,
    required this.event,
    required this.categories,
    required this.ageGroups, required this.backRoute,
  });

  @override
  State<ParticipantsTableView> createState() => _ParticipantsTableViewState();
}

class _ParticipantsTableViewState extends State<ParticipantsTableView> {
  // ---- CONSTANTS ----
  double nameWidth = 15.w;
  double statusWidth = 8.w;
  double rowHeight = 12.h;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final screenWidth = MediaQuery.of(context).size.width;

    // 🔥 Fence takes FULL remaining width
    final double fenceWidth = screenWidth - nameWidth - statusWidth - 40;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: HorizontalDataTable(
          leftHandSideColumnWidth: nameWidth,
          rightHandSideColumnWidth: statusWidth + fenceWidth,
          isFixedHeader: true,
          itemCount: widget.lst.length,
          itemExtent: rowHeight,
          headerWidgets: _buildHeaders(fenceWidth),
          leftSideItemBuilder: _buildLeftRow,
          rightSideItemBuilder: (c, i) =>
              _buildRightRow(c, i, fenceWidth, responsive),
          rowSeparatorWidget: const SizedBox.shrink(),
          leftHandSideColBackgroundColor: Colors.white,
          rightHandSideColBackgroundColor: Colors.white,
        ),
      ),
    );
  }

  void _onRowTap(BuildContext context, Participants p) {
    if (p.status == "registered") {
      NavigationHelper.push(
        context,
        FenceScreen(
          event: widget.event,
          categories: widget.categories,
          ageGroups: widget.ageGroups,
          participants: p,
          backRoute: widget.backRoute,
        ),
      );
    } else {
      NavigationHelper.push(
        context,
        ResultsScreen(
          event: widget.event,
          categories: widget.categories,
          ageGroups: widget.ageGroups,
          participants: p,
        ),
      );
    }
  }

  // ================= HEADERS =================
  List<Widget> _buildHeaders(double fenceWidth) {
    return [
      _headerCell('Rider / Club / Horse', nameWidth, isDivider: true),
      _headerCell('Status', statusWidth, isDivider: true),
      _headerCell('Fence', fenceWidth),
    ];
  }

  Widget _headerCell(String text, double width, {bool isDivider = false}) {
    return Container(
      width: width,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: isDivider
              ? BorderSide(color: gHintTextColor.withAlpha(40))
              : BorderSide.none,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: fontBold,
          fontSize: fontSize12,
          color: cavaLinkPrimaryColor,
        ),
      ),
    );
  }

  // ================= LEFT COLUMN =================
  Widget _buildLeftRow(BuildContext context, int index) {
    final p = widget.lst[index];

    return InkWell(
      // behavior: HitTestBehavior.opaque,
      onTap: () => _onRowTap(context, p),
      child: Container(
        width: nameWidth,
        height: rowHeight,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
            right: BorderSide(color: gHintTextColor.withAlpha(40)),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${p.riderName} | ${p.riderId}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize11,
                color: gHintTextColor,
              ),
            ),
            Text(
              p.clubName ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize09,
                color: gHintTextColor,
              ),
            ),
            Text(
              "${p.horseName} | ${p.horseId}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: fontBook,
                fontSize: fontSize09,
                color: gHintTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= RIGHT COLUMN =================
  Widget _buildRightRow(BuildContext context, int index, double fenceWidth,
      ResponsiveHelper responsive) {
    final p = widget.lst[index];
    final fences = (p.ageGroups?.fences ?? [])
        .where((f) =>
            f.resultCode != null &&
            f.resultCode != "null" &&
            f.resultCode!.trim().isNotEmpty)
        .toList();

    return InkWell(
      // behavior: HitTestBehavior.opaque, // ⭐ REQUIRED
      onTap: () => _onRowTap(context, p),
      child: Container(
        height: rowHeight,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          ),
        ),
        child: Row(
          children: [
            // -------- STATUS --------
            Container(
              width: statusWidth,
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: gHintTextColor.withAlpha(40)),
                ),
              ),
              child: Center(
                child: Text(
                  StatusHelper.getStatus(p.status).label,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    color: StatusHelper.getStatus(p.status, isNew: true).color,
                    fontSize: fontSize10,
                  ),
                ),
              ),
            ),

            // -------- FENCE (FULL WIDTH + SCROLL) --------
            SizedBox(
              width: fenceWidth,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 16), // ⭐ KEY FIX
                child: Row(
                  children: [
                    ...fences.map((f) =>
                        _fenceBox(f.resultCode!, f.name ?? '', responsive)),
                    const SizedBox(width: 16), // end spacer
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= FENCE =================
  Widget _fenceBox(String code, String name, ResponsiveHelper responsive) {
    Color color;
    switch (code.toUpperCase()) {
      case 'P':
        color = Colors.green;
        break;
      case 'R1':
        color = Colors.orange;
        break;
      case 'R2':
      case '4':
        color = Colors.red;
        break;
      default:
        color = gHintTextColor;
    }

    return Container(
      width: responsive.isMobile ? 15.w : 4.w, // ⭐ MUST
      margin: EdgeInsets.symmetric(horizontal: 0.5.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(6),
        border: Border(
          bottom: BorderSide(color: color, width: 5),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 2,
            child: Center(
              child: code == 'P'
                  ? Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 2.5.h,
                    )
                  : Text(
                      code,
                      style: TextStyle(
                        fontFamily: fontBold,
                        color: color,
                        fontSize: fontSize10,
                      ),
                    ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              color: gHintTextColor.withAlpha(
                AlphaHelper.fromOpacity(0.1),
              ),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: fontSize10,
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
