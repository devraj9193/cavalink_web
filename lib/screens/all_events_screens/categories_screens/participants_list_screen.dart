import 'package:cavalink_web/screens/all_events_screens/categories_screens/widgets/common_participant_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/auth_models/login_model.dart';
import '../../../controllers/models/club_models/categories_model.dart';
import '../../../controllers/models/club_models/events_model.dart';
import '../../../controllers/models/club_models/paricipants_model.dart';
import '../../../controllers/providers/add_event_provider.dart';
import '../../../controllers/providers/fence_providers.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/buttons/common_action_icon.dart';
import '../../../widgets/buttons/common_toggle.dart';
import '../../../widgets/common_empty_state.dart';
import '../../../widgets/common_search_bar.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/status_info.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../add_Events/add_participant_screen.dart';
import '../../add_Events/widgets/common_form_dialog.dart';
import '../../add_Events/widgets/text_field_heading.dart';
import 'category_screen.dart';
import 'score_sheet_page.dart';
import 'widgets/competition_table.dart';
import 'fence_screen.dart';
import 'results_screen.dart';
import 'widgets/participants_table_view.dart';

class ParticipantsListScreen extends StatefulWidget {
  final UserDetails? userDetails;
  final Event event;
  final Category categories;
  final AgeGroups ageGroups;
  final String backRoute;
  const ParticipantsListScreen({
    super.key,
    this.userDetails,
    required this.event,
    required this.categories,
    required this.ageGroups,
    required this.backRoute,
  });

  @override
  State<ParticipantsListScreen> createState() => _ParticipantsListScreenState();
}

class _ParticipantsListScreenState extends State<ParticipantsListScreen> {
  final searchController = TextEditingController();
  bool isSearching = false;
  bool showCompetitionTable = false; // ✅ new switch state

  List<Participants> filteredParticipants = [];
  String selectedCompany = "All Clubs";
  String selectedStatus = "All Status";

  bool get isSearchActive =>
      isSearching && searchController.text.trim().isNotEmpty;

  List headingList = ["Fence"];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<FenceProvider>(context, listen: false);

      // Decide which fetch method to call
      final isOwnClub = widget.userDetails?.clubId == widget.event.clubId;
      debugPrint("Club : $isOwnClub");
      Future<void> fetchData = isOwnClub
          ? provider.fetchParticipants(
              context,
              widget.event.id ?? 0,
              widget.categories.categoryId ?? 0,
            )
          : provider.fetchAllParticipants(
              context,
              widget.userDetails?.clubId ?? 0,
              widget.event.id ?? 0,
              widget.categories.categoryId ?? 0,
            );

      fetchData.then((_) {
        setState(() {
          List filteredList = isOwnClub
              ? provider.participants ?? []
              : provider.allParticipants ?? [];

          filteredParticipants = [
            ...filteredList.where((p) => p.status == "registered"),
            ...filteredList.where((p) => p.status != "registered"),
          ];
        });
      });
    });

    searchController.addListener(applyFilters);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void applyFilters() {
    final provider = Provider.of<FenceProvider>(context, listen: false);
    final query = searchController.text.toLowerCase();

    final isOwnClub = widget.userDetails?.clubId == widget.event.clubId;
    final list = isOwnClub
        ? provider.participants ?? []
        : provider.allParticipants ?? [];

    setState(() {
      filteredParticipants = list.where((p) {
        final matchesSearch =
            (p.clubName ?? "").toLowerCase().contains(query) ||
                (p.riderName ?? "").toLowerCase().contains(query) ||
                (p.horseName ?? "").toLowerCase().contains(query);

        final matchesCompany = selectedCompany == "All Clubs"
            ? true
            : p.clubName == selectedCompany;

        final matchesStatus = selectedStatus == "All Status"
            ? true
            : StatusHelper.getStatus(p.status).label == selectedStatus;

        return matchesSearch && matchesCompany && matchesStatus;
      }).toList();
    });
  }

  Widget _buildSearchBar(ResponsiveHelper responsible) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 3.w),
              child: CommonSearchBar(
                controller: searchController,
                onChanged: (val) => applyFilters(),
                width: double.infinity,
                autoFocus: true,
                onClear: () {
                  searchController.clear();
                  applyFilters();
                },
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => isSearching = false),
            icon: Icon(Icons.close, color: gBlackColor, size: 2.5.h),
          )
        ],
      ),
    );
  }

  PreferredSizeWidget buildParticipantsHeader(
      FenceProvider provider, ResponsiveHelper responsive) {
    final bool isMobile = responsive.isMobile || responsive.isTablet;

    return CommonParticipantHeader(
      eventName: widget.event.name ?? "Event",
      categoryName: widget.categories.categoryName ?? "Category",
      ageGroupName: widget.ageGroups.ageGroupName ?? "Age Group",
      onBack: () {
        NavigationHelper.push(
          context,
          CategoryScreen(
            userDetails: widget.userDetails,
            event: widget.event,
            backRoute: widget.backRoute,
          ),
        );
      },
      actions: [
        CommonActionIcon(
          icon: Icons.picture_as_pdf_outlined,
          tooltip: "Participant Score",
          onTap: () {
            NavigationHelper.push(
              context,
              ScoreSheetPage(
                event: widget.event,
                categories: widget.categories,
                ageGroups: widget.ageGroups,
                backRoute: widget.backRoute,
              ),
            );
          },
        ),
        SizedBox(width: isMobile ? 1.5.w : 0.8.w),
        CommonActionIcon(
          icon: Icons.add,
          tooltip: "Add Participant",
          onTap: () {
            NavigationHelper.push(
              context,
              AddParticipantScreen(
                userDetails: widget.userDetails,
                event: widget.event,
                categories: widget.categories,
                ageGroups: widget.ageGroups,
              ),
            );
          },
        ),
        SizedBox(width: isMobile ? 1.5.w : 0.8.w),
        CommonToggle(
          value: showCompetitionTable,
          onChanged: (value) {
            setState(() {
              showCompetitionTable = value;
            });
          },
          onTooltip: "Show Participants",
          offTooltip: "Show Competition Table",
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FenceProvider>(context);
    final responsive = ResponsiveHelper(context);

    List<String> companyList = [
      "All Clubs",
      ...{...(provider.participants ?? []).map((e) => e.clubName ?? "")}
    ];

    List<String> statusList = [
      "All Status",
      ...{
        ...(provider.participants ?? [])
            .map((e) => StatusHelper.getStatus(e.status).label)
      }
    ];

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        appBar: buildParticipantsHeader(provider, responsive),
        body: provider.isParticipantsLoading
            ? LoadingIndicator()
            : (provider.participants ?? []).isEmpty
                ? CommonEmptyState(
                    icon: Icons.groups_outlined,
                    title: "No Participants Found",
                    subText:
                        "No participants are available for ${widget.ageGroups.ageGroupName ?? "this age group"}.",
                  )
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 1.5.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (isSearching)
                                Expanded(
                                  child: _buildSearchBar(responsive),
                                )
                              else
                                Row(
                                  children: [
                                    SizedBox(
                                      width: responsive.isMobile ? 35.w : 15.w,
                                      child: CommonDropdown(
                                        label: "Club",
                                        value: selectedCompany,
                                        priority: companyList,
                                        isFullBorder: true,
                                        showCheckIcon: false,
                                        onChanged: (v) {
                                          selectedCompany = v!;
                                          applyFilters();
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 1.w),
                                    SizedBox(
                                      width: responsive.isMobile ? 35.w : 15.w,
                                      child: CommonDropdown(
                                        label: "Status",
                                        value: selectedStatus,
                                        priority: statusList,
                                        isFullBorder: true,
                                        showCheckIcon: false,
                                        onChanged: (v) {
                                          selectedStatus = v!;
                                          applyFilters();
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 1.w),
                                    GestureDetector(
                                      onTap: () =>
                                          setState(() => isSearching = true),
                                      child: Card(
                                        color: gWhiteColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          side: BorderSide(
                                            color: gHintTextColor.withAlpha(
                                                AlphaHelper.fromOpacity(
                                                    0.3)), // border color
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Icon(
                                            Icons.search,
                                            color: gHintTextColor,
                                            size: 2.5.h,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                            ],
                          ),
                        ),
                        Expanded(
                          child: filteredParticipants.isEmpty
                              ? CommonEmptyState(
                                  icon: Icons.search_off_rounded,
                                  title: "No Participants Found",
                                  subText: searchController.text
                                          .trim()
                                          .isNotEmpty
                                      ? "No participants match your search."
                                      : "No participants match the selected filters.",
                                )
                              : showCompetitionTable
                                  ? CompetitionTable(
                                      userDetails: widget.userDetails,
                                      event: widget.event,
                                      categories: widget.categories,
                                      ageGroups: widget.ageGroups,
                                      participants: filteredParticipants,
                                    )
                                  : ParticipantsTableView(
                                      lst: filteredParticipants,
                                      userDetails: widget.userDetails,
                                      event: widget.event,
                                      categories: widget.categories,
                                      ageGroups: widget.ageGroups,
                                      backRoute: widget.backRoute,
                                    ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  //
  // // -------------------------------
  // // WEB TABLE VIEW
  // // -------------------------------
  //
  // Widget buildWebTableView(ResponsiveHelper responsive) {
  //   return Column(
  //     children: [
  //       Expanded(
  //         child: Container(
  //           margin: EdgeInsets.only(bottom: 1.h),
  //           decoration: BoxDecoration(
  //             color: gWhiteColor,
  //             border: Border.all(color: gHintTextColor, width: 1),
  //             borderRadius: BorderRadius.circular(12),
  //           ),
  //           child: SingleChildScrollView(
  //             child: Row(
  //               children: [
  //                 // ================= LEFT FIXED COLUMN 30% =================
  //                 Expanded(
  //                   flex: 3,
  //                   child: FixedColumnWidget(
  //                     rowList: filteredParticipants.map((p) {
  //                       return DataRow(
  //                         onSelectChanged: (isSelected) {
  //                           if (p.status == "registered") {
  //                             NavigationHelper.push(
  //                               context,
  //                               FenceScreen(
  //                                 event: widget.event,
  //                                 categories: widget.categories,
  //                                 ageGroups: widget.ageGroups,
  //                                 participants: p,
  //                               ),
  //                             );
  //                           } else {
  //                             NavigationHelper.push(
  //                               context,
  //                               ResultsScreen(
  //                                 event: widget.event,
  //                                 categories: widget.categories,
  //                                 ageGroups: widget.ageGroups,
  //                                 participants: p,
  //                               ),
  //                             );
  //                           }
  //                         },
  //                         cells: [
  //                           DataCell(
  //                             Padding(
  //                               padding: const EdgeInsets.all(10),
  //                               child: Column(
  //                                 crossAxisAlignment: CrossAxisAlignment.start,
  //                                 mainAxisAlignment: MainAxisAlignment.center,
  //                                 children: [
  //                                   Text("${p.riderName} | ${p.riderId}"),
  //                                   Text(p.clubName ?? ""),
  //                                   Text("${p.horseName} | ${p.horseId}"),
  //                                 ],
  //                               ),
  //                             ),
  //                           ),
  //                           DataCell(
  //                             Padding(
  //                               padding: const EdgeInsets.all(10),
  //                               child: Text(
  //                                 StatusHelper.getStatus(p.status).label,
  //                                 style: TextStyle(
  //                                   fontFamily: fontMedium,
  //                                   color: StatusHelper.getStatus(p.status,
  //                                           isNew: true)
  //                                       .color,
  //                                   fontSize: fontSize12,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       );
  //                     }).toList(),
  //                     title: 'Rider/Club/Horse',
  //                     status: 'Status',
  //                   ),
  //                 ),
  //
  //                 // ================= RIGHT SCROLLABLE COLUMNS 70% =================
  //                 Expanded(
  //                   flex: 7,
  //                   child: ScrollableColumnWidget(
  //                     columnList: headingList.map((e) {
  //                       return DataColumn(
  //                         label: Text(e),
  //                       );
  //                     }).toList(),
  //                     rowList: filteredParticipants.map((p) {
  //                       final fences = p.ageGroups?.fences
  //                               ?.where((f) => (f.resultCode != "null" &&
  //                                   f.resultCode!.trim().isNotEmpty))
  //                               .toList() ??
  //                           [];
  //                       return DataRow(
  //                         onSelectChanged: (isSelected) {
  //                           if (p.status == "registered") {
  //                             NavigationHelper.push(
  //                               context,
  //                               FenceScreen(
  //                                 event: widget.event,
  //                                 categories: widget.categories,
  //                                 ageGroups: widget.ageGroups,
  //                                 participants: p,
  //                               ),
  //                             );
  //                           } else {
  //                             NavigationHelper.push(
  //                               context,
  //                               ResultsScreen(
  //                                 event: widget.event,
  //                                 categories: widget.categories,
  //                                 ageGroups: widget.ageGroups,
  //                                 participants: p,
  //                               ),
  //                             );
  //                           }
  //                         },
  //                         cells: [
  //                           DataCell(
  //                             Padding(
  //                               padding: const EdgeInsets.all(10),
  //                               child: SingleChildScrollView(
  //                                 scrollDirection: Axis.horizontal,
  //                                 child: Row(
  //                                   children: [
  //                                     for (var f in fences)
  //                                       Padding(
  //                                         padding:
  //                                             const EdgeInsets.only(right: 12),
  //                                         child: fenceBox(f.resultCode ?? '',
  //                                             f.name ?? '', responsive),
  //                                       )
  //                                   ],
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       );
  //                     }).toList(),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }
  //
  // Widget fenceBox(
  //     String resultCode, String fenceNo, ResponsiveHelper responsive) {
  //   Color getColor() {
  //     switch (resultCode.toUpperCase()) {
  //       case "P":
  //         return Colors.green;
  //       case "R1":
  //         return Colors.orange;
  //       case "R2":
  //       case "4":
  //         return Colors.red;
  //       default:
  //         return gHintTextColor;
  //     }
  //   }
  //
  //   return SizedBox(
  //     width: responsive.isMobile ? 15.w : 5.w, // ⭐ MUST
  //     child: Container(
  //       margin: EdgeInsets.only(right: 0.w, top: 0.5.h, bottom: 0.5.h),
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(4),
  //         border: Border(
  //           bottom: BorderSide(
  //             color: getColor(),
  //             width: 6,
  //           ),
  //         ),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.black12,
  //             blurRadius: 4,
  //             offset: Offset(2, 0),
  //           )
  //         ],
  //         color: Colors.white,
  //       ),
  //       child: Column(
  //         children: [
  //           Expanded(
  //             flex: 2,
  //             child: Center(
  //               child: resultCode.toUpperCase() == "P"
  //                   ? Icon(
  //                       Icons.check_circle,
  //                       color: Colors.green,
  //                       size: 2.5.h,
  //                     )
  //                   : Text(
  //                       resultCode,
  //                       style: TextStyle(
  //                         fontSize: fontSize13,
  //                         fontFamily: fontMedium,
  //                         color: getColor(),
  //                       ),
  //                     ),
  //             ),
  //           ),
  //           Expanded(
  //             flex: 1,
  //             child: Container(
  //               width: double.infinity,
  //               decoration: BoxDecoration(
  //                 color: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
  //                 border: Border(
  //                   top: BorderSide(
  //                     color: gHintTextColor
  //                         .withAlpha(AlphaHelper.fromOpacity(0.1)),
  //                     width: 1,
  //                   ),
  //                 ),
  //               ),
  //               alignment: Alignment.center,
  //               child: Text(
  //                 fenceNo,
  //                 style: TextStyle(
  //                   fontSize: fontSize12,
  //                   fontFamily: fontMedium,
  //                   color: gHintTextColor,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  //
  // // Widget buildWebTableView() {
  // //   return Expanded(
  // //     child: SingleChildScrollView(
  // //       child: Row(
  // //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  // //         children: [
  // //           FixedColumnWidget(
  // //             rowList: filteredParticipants.map((p) {
  // //               return DataRow(
  // //                 onSelectChanged: (isSelected) {},
  // //                 cells: [
  // //                   DataCell(
  // //                     Column(
  // //                       crossAxisAlignment: CrossAxisAlignment.start,
  // //                       mainAxisAlignment: MainAxisAlignment.center,
  // //                       children: [
  // //                         Text("${p.riderName} | ${p.riderId}"),
  // //                         Text(p.clubName ?? ""),
  // //                         Text("${p.horseName} | ${p.horseId}"),
  // //                       ],
  // //                     ),
  // //                   ),
  // //                   DataCell(
  // //                     Text(
  // //                       StatusHelper.getStatus(p.status).label,
  // //                       style: TextStyle(
  // //                         fontFamily: fontBold,
  // //                         color: StatusHelper.getStatus(p.status, isNew: true)
  // //                             .color,
  // //                         fontSize: fontSize14,
  // //                       ),
  // //                     ),
  // //                   ),
  // //                 ],
  // //               );
  // //             }).toList(),
  // //             title: 'Rider/Club/Horse',
  // //             status: 'Status',
  // //           ),
  // //           ScrollableColumnWidget(
  // //             rowList: filteredParticipants.map((data) {
  // //               return DataRow(
  // //                 onSelectChanged: (isSelected) {},
  // //                 cells: [
  // //                   DataCell(
  // //                     Text(
  // //                       '',
  // //                     ),
  // //                   ),
  // //                 ],
  // //               );
  // //             }).toList(),
  // //             columnList: headingList.map((e) {
  // //               return DataColumn(
  // //                   label: Text(e,
  // //                       style: TextStyle(
  // //                         fontFamily: fontMedium,
  // //                         fontSize: fontSize13,
  // //                         color: gBlackColor,
  // //                       )));
  // //             }).toList(),
  // //           ),
  // //         ],
  // //       ),
  // //     ),
  // //   );
  // //   // return LayoutBuilder(
  // //   //   builder: (context, constraints) {
  // //   //     return SizedBox(
  // //   //       width: constraints.maxWidth,
  // //   //       height: MediaQuery.of(context).size.height *
  // //   //           0.70, // 👈 give height for vertical scroll
  // //   //       child: SingleChildScrollView(
  // //   //         scrollDirection: Axis.horizontal,
  // //   //         child: ConstrainedBox(
  // //   //           constraints: BoxConstraints(minWidth: constraints.maxWidth),
  // //   //           child: SingleChildScrollView(
  // //   //             // 👈 vertical scroll added
  // //   //             scrollDirection: Axis.vertical,
  // //   //             child: ClipRRect(
  // //   //               borderRadius: BorderRadius.circular(12),
  // //   //               child: DataTable(
  // //   //                 showCheckboxColumn: false,
  // //   //                 headingRowColor: WidgetStateProperty.all(
  // //   //                   Colors.blueGrey.shade50,
  // //   //                 ),
  // //   //                 headingTextStyle: TextStyle(
  // //   //                   color: gHintTextColor,
  // //   //                   fontFamily: fontMedium,
  // //   //                   fontSize: fontSize15,
  // //   //                 ),
  // //   //                 dataTextStyle: TextStyle(
  // //   //                   color: gBlackColor,
  // //   //                   fontFamily: fontMedium,
  // //   //                   fontSize: fontSize12,
  // //   //                 ),
  // //   //                 // dataRowMinHeight: 60,
  // //   //                 columnSpacing: 30,
  // //   //                 border: TableBorder.all(
  // //   //                   color: gHintTextColor.withAlpha(
  // //   //                     AlphaHelper.fromOpacity(0.3),
  // //   //                   ),
  // //   //                   width: 1,
  // //   //                   borderRadius: BorderRadius.circular(12),
  // //   //                 ),
  // //   //                 columns: const [
  // //   //                   DataColumn(label: Text("Rider")),
  // //   //                   DataColumn(label: Text("Club")),
  // //   //                   DataColumn(label: Text("Horse")),
  // //   //                   DataColumn(label: Text("Status")),
  // //   //                 ],
  // //   //                 rows: filteredParticipants.map((p) {
  // //   //                   return DataRow(
  // //   //                     onSelectChanged: (_) {
  // //   //                       if (p.status == "registered") {
  // //   //                         NavigationHelper.push(
  // //   //                           context,
  // //   //                           FenceScreen(
  // //   //                             event: widget.event,
  // //   //                             categories: widget.categories,
  // //   //                             ageGroups: widget.ageGroups,
  // //   //                             participants: p,
  // //   //                           ),
  // //   //                         );
  // //   //                       } else {
  // //   //                         NavigationHelper.push(
  // //   //                           context,
  // //   //                           ResultsScreen(
  // //   //                             event: widget.event,
  // //   //                             categories: widget.categories,
  // //   //                             ageGroups: widget.ageGroups,
  // //   //                             participants: p,
  // //   //                           ),
  // //   //                         );
  // //   //                       }
  // //   //                     },
  // //   //                     cells: [
  // //   //                       DataCell(Text("${p.riderName} | ${p.riderId}")),
  // //   //                       DataCell(Text(p.clubName ?? "")),
  // //   //                       DataCell(Text("${p.horseName} | ${p.horseId}")),
  // //   //                       DataCell(
  // //   //                         Text(
  // //   //                           StatusHelper.getStatus(p.status).label,
  // //   //                           style: TextStyle(
  // //   //                             fontFamily: fontBold,
  // //   //                             color: StatusHelper.getStatus(p.status,
  // //   //                                     isNew: true)
  // //   //                                 .color,
  // //   //                             fontSize: fontSize14,
  // //   //                           ),
  // //   //                         ),
  // //   //                       ),
  // //   //                     ],
  // //   //                   );
  // //   //                 }).toList(),
  // //   //               ),
  // //   //             ),
  // //   //           ),
  // //   //         ),
  // //   //       ),
  // //   //     );
  // //   //   },
  // //   // );
  // // }
  //
  // // -------------------------------
  // // MOBILE LIST VIEW
  // // -------------------------------
  Widget buildMobileListView() {
    return ListView.builder(
      itemCount: filteredParticipants.length,
      padding: EdgeInsets.symmetric(horizontal: 2.w),
      itemBuilder: (context, index) {
        final p = filteredParticipants[index];
        return GestureDetector(
          onTap: () {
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
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            margin: EdgeInsets.only(bottom: 2.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(
                  color: StatusHelper.getStatus(p.status).color,
                  width: 8,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                )
              ],
              color: gWhiteColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: 2.h,
                      color: Colors.green,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        "${p.riderName} | ${p.riderId}",
                        style: TextStyle(
                          fontSize: fontSize15,
                          fontFamily: fontMedium,
                          color: gBlackColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    Icon(
                      Icons.business,
                      size: 2.h,
                      color: Colors.blue,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        p.clubName!,
                        style: TextStyle(
                          fontSize: fontSize14,
                          fontFamily: fontBook,
                          color: gHintTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    Icon(
                      Icons.pets,
                      size: 2.h,
                      color: Colors.brown,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        "${p.horseName} | ${p.horseId}",
                        style: TextStyle(
                          fontSize: fontSize13,
                          fontFamily: fontBook,
                          color: gHintTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    Icon(
                      Icons.flag,
                      size: 2.h,
                      color: gPrimaryColor,
                    ),
                    SizedBox(width: 2.w),
                    // Text(
                    //   "Status : ",
                    //   style: TextStyle(
                    //     fontSize: fontSize13,
                    //     fontFamily: fontBook,
                    //     color: gHintTextColor,
                    //   ),
                    // ),
                    Text(
                      StatusHelper.getStatus(p.status).label,
                      style: TextStyle(
                        fontSize: fontSize14,
                        fontFamily: fontMedium,
                        color: gBlackColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showAddParticipantDialog(
      BuildContext context, ResponsiveHelper responsive) {
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Consumer<AddEventProvider>(
        builder: (context, provider, child) => StatefulBuilder(
          builder: (context, updateDialogState) => CommonFormDialog(
            title: 'Add Participant',
            formKey: formKey,
            isLoading: provider.isAddAgeGroupLoading,
            onSubmit: (context) => provider.submitAgeGroup(
              context: context,
              clubId: widget.userDetails?.clubId ?? 0,
            ),
            formFields: [
              Row(
                children: [
                  Expanded(
                    child: LabelWidget(
                      text: "Event Name",
                      isRequired: true,
                      child: CustomTextField(
                        controller: provider.ageGroupFromController,
                        hintText: "Event Name",
                        keyboardType: TextInputType.text,
                        readOnly: true,
                        borderType: TextFieldBorderType.full,
                      ),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: LabelWidget(
                      text: "Category Name",
                      isRequired: true,
                      child: CustomTextField(
                        controller: provider.ageGroupFromController,
                        hintText: "Category Name",
                        keyboardType: TextInputType.text,
                        readOnly: true,
                        borderType: TextFieldBorderType.full,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
