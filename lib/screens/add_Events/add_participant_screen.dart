import 'package:cavalink_web/widgets/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/providers/add_event_provider.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/common_divider.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../all_events_screens/categories_screens/widgets/common_participant_header.dart';
import 'widgets/text_field_heading.dart';
import '../../../controllers/models/club_models/categories_model.dart';
import '../../../controllers/models/club_models/events_model.dart';
import '../../../controllers/models/club_models/paricipants_model.dart';

class AddParticipantScreen extends StatefulWidget {
  final UserDetails? userDetails;
  final Event event;
  final Category categories;
  final AgeGroups ageGroups;

  const AddParticipantScreen({
    super.key,
    this.userDetails,
    required this.event,
    required this.categories,
    required this.ageGroups,
  });

  @override
  State<AddParticipantScreen> createState() => _AddParticipantScreenState();
}

class _AddParticipantScreenState extends State<AddParticipantScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AddEventProvider>(context, listen: false);

      provider.fetchClubRiders(context, widget.userDetails?.clubId ?? 0);
      provider.fetchClubHorses(context, widget.userDetails?.clubId ?? 0);

      provider.initParticipantRows();
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<AddEventProvider>(context);

    return Scaffold(
      backgroundColor: gBgColor,
      appBar: CommonParticipantHeader(
        eventName: widget.event.name ?? "Event",
        categoryName: widget.categories.categoryName ?? "Category",
        ageGroupName: widget.ageGroups.ageGroupName ?? "Age Group",
        onBack: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: provider.participantRows.length,
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
              itemBuilder: (context, index) {
                final row = provider.participantRows[index];

                return Padding(
                  padding: EdgeInsets.only(bottom: 2.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: LabelWidget(
                          text: "Add Rider",
                          isRequired: true,
                          child: CommonDropdown(
                            label: "Select Rider",
                            value: row.riderName?.isNotEmpty == true
                                ? row.riderName
                                : null,
                            priority: provider.getAvailableRidersForRow(index),
                            isFullBorder: true,
                            showCheckIcon: false,
                            onChanged: (v) =>
                                provider.updateParticipantRider(index, v),
                          ),
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: LabelWidget(
                          text: "Add Horse",
                          isRequired: true,
                          child: CommonDropdown(
                            label: "Select Horse",
                            value: row.horseName,
                            priority: provider.clubHorses
                                ?.map((e) => e.name ?? "")
                                .toList(),
                            isFullBorder: true,
                            showCheckIcon: false,
                            onChanged: (v) =>
                                provider.updateParticipantHorse(index, v),
                          ),
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Padding(
                        padding: EdgeInsets.only(top: 3.h),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.add_circle, size: 28),
                              color: row.isValid && provider.isLastRow(index)
                                  ? cavaLinkPrimaryColor
                                  : gHintTextColor,
                              onPressed:
                                  row.isValid && provider.isLastRow(index)
                                      ? () => provider.addParticipantRow(index)
                                      : null,
                            ),
                            if (provider.participantRows.length > 1)
                              IconButton(
                                icon: const Icon(Icons.remove_circle, size: 28),
                                color: cavaLinkErrorColor,
                                onPressed: () =>
                                    provider.removeParticipantRow(index),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          ButtonWidget(
            text: "Add",
            onPressed: provider.canSubmitParticipants
                ? () {
              debugPrint("========== PARTICIPANT SUBMIT ==========");
              debugPrint("CLUB ID     : ${widget.userDetails?.clubId}");
              debugPrint("EVENT ID    : ${widget.event.id}");
              debugPrint("CATEGORY ID : ${widget.categories.categoryId}");

              debugPrint(
                "PARTICIPANTS: ${provider.participantRows.map((e) => {
                  "rider_id": e.riderId,
                  "horse_efi": e.horseEfi,
                }).toList()}",
              );

              provider.submitParticipant(
                context: context,
                clubId: widget.userDetails?.clubId ?? 0,
                eventId: widget.event.id ?? 0,
                categoryId: widget.categories.categoryId ?? 0,
              );
            }
                : null,
            isLoading: provider.isAddParticipantsLoading,
          ),
          SizedBox(height: 3.h),
        ],
      ),
    );
  }
}
