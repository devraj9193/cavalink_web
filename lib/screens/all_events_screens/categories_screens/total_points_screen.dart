import 'package:cavalink_web/screens/all_events_screens/categories_screens/widgets/common_participant_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/club_models/categories_model.dart';
import '../../../controllers/models/club_models/events_model.dart';
import '../../../controllers/models/club_models/paricipants_model.dart';
import '../../../controllers/providers/fence_providers.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/common_empty_state.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../add_Events/widgets/text_field_heading.dart';
import 'widgets/fence_box_widget.dart';

class TotalPointsScreen extends StatefulWidget {
  final Event event;
  final Category categories;
  final AgeGroups ageGroups;
  final Participants participants;
  final String status;
  final String backRoute;

  const TotalPointsScreen(
      {super.key,
      required this.event,
      required this.categories,
      required this.ageGroups,
      required this.participants,
      required this.status,
      required this.backRoute});

  @override
  State<TotalPointsScreen> createState() => _TotalPointsScreenState();
}

class _TotalPointsScreenState extends State<TotalPointsScreen> {
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<FenceProvider>(context, listen: false);

      // Set timeAllowed from participant
      provider.setTimeAllowed(
          int.parse("${widget.participants.ageGroups?.timeAllowed}"));

      // Fill controllers
      provider.fillFinalControllers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        appBar: CommonParticipantHeader(
          eventName: widget.event.name ?? "Event",
          categoryName: widget.categories.categoryName ?? "Category",
          ageGroupName: widget.ageGroups.ageGroupName ?? "Age Group",
          onBack: () => Navigator.pop(context),
        ),
        body: Consumer<FenceProvider>(builder: (context, provider, child) {
          return responsive.isMobile
              ? buildLeftSide(provider, responsive)
              : Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                              flex: 1,
                              child: buildLeftSide(provider, responsive)),
                          Container(
                            width: 1.5,
                            height: double.infinity,
                            color: kLineColor
                                .withAlpha(AlphaHelper.fromOpacity(0.2)),
                          ),
                          Expanded(
                              flex: 2,
                              child: buildRightSide(provider, responsive)),
                        ],
                      ),
                    ),
                  ],
                );
        }),
      ),
    );
  }

  buildLeftSide(FenceProvider provider, ResponsiveHelper responsive) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              // Rider | Horse
              Center(
                child: Text(
                  "Rider : ${widget.participants.riderName} | ${widget.participants.riderId}",
                  style: TextStyle(
                    fontSize: fontSize13,
                    fontFamily: fontBold,
                    color: cavaLinkPrimaryColor,
                  ),
                ),
              ),
              SizedBox(height: 0.8.h),
              Center(
                child: Text(
                  "Horse : ${widget.participants.horseName} | ${widget.participants.horseId}",
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontMedium,
                    color: gHintTextColor,
                  ),
                ),
              ),
              SizedBox(height: 5.h),
              Row(
                children: [
                  Expanded(
                    child: buildFields("Total Fences Passed",
                        'Total Fences Passed', provider.totalPointsController,
                        readOnly: true),
                  ),
                  SizedBox(width: responsive.isMobile ? 3.w : 1.w),
                  Expanded(
                    child: buildFields("Fence Penalty", 'Fence Penalty',
                        provider.totalR1Controller,
                        readOnly: true),
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              buildFields("Time Taken", 'Time taken', provider.timeController),
              SizedBox(height: 3.h),
              Row(
                children: [
                  Expanded(
                    child: buildFields("Time Allowed", 'Time Allowed',
                        provider.timeAllowedController,
                        readOnly: true),
                  ),
                  SizedBox(width: responsive.isMobile ? 3.w : 1.w),
                  Expanded(
                    child: buildFields("Time Penalty", 'Time penalty',
                        provider.timePenaltyController,
                        readOnly: true),
                  )
                ],
              ),
              SizedBox(height: 3.h),
              SizedBox(
                width: responsive.isMobile ? 40.w : 15.w,
                child: buildFields("Total Penalty", 'Total penalty',
                    provider.totalPenaltyController,
                    readOnly: true, isLast: true),
              ),

              SizedBox(height: 6.h),
              Center(
                child: ButtonWidget(
                  text: "Submit",
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      String finalStatus = widget.status; // default status

                      if (provider.allAnswered) {
                        int totalPenalty = int.tryParse(
                                provider.totalPenaltyController.text) ??
                            0;
                        int maxPenalty = int.tryParse(
                                "${widget.participants.ageGroups?.maxPenalty}") ??
                            0;

                        if (totalPenalty > maxPenalty) {
                          finalStatus = "disqualified";
                        }
                        // else keep widget.status as is (e.g., "registered" or "active")
                      }

                      await provider.submitFinalScore(
                        context: context,
                        event: widget.event,
                        category: widget.categories,
                        ageGroup: widget.ageGroups,
                        participants: widget.participants,
                        status: finalStatus,
                        backRoute: widget.backRoute,
                      );
                    }
                  },
                  isLoading: provider.isSubmitParticipants,
                  radius: 8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  buildRightSide(FenceProvider provider, ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Fence Summary",
            style: TextStyle(
              fontSize: fontSize13,
              fontFamily: fontBold,
              color: cavaLinkPrimaryColor,
            ),
          ),
          SizedBox(height: 3.h),
          Expanded(
            child: Builder(
              builder: (_) {
                bool noFenceData = provider.totalFences == 0 ||
                    provider.answers.every((a) => a == null);

                if (noFenceData) {
                  return const CommonEmptyState(
                    icon: Icons.fence_outlined,
                    title: "No Fence Data",
                    subText:
                        "There are no fence results available for this participant.",
                  );
                }

                return GridView.builder(
                  itemCount: provider.totalFences,
                  shrinkWrap: true,
                  physics: BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 1.w),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    final ans = provider.answers[index];

                    if (ans == null) return const SizedBox();

                    String converted = ans
                        .split(",")
                        .map((a) => a.trim() == "PASS" ? "P" : a.trim())
                        .join(" / ");

                    String fenceName =
                        provider.fences[index].name ?? "Fence ${index + 1}";

                    return FenceBoxWidget(
                        resultCode: converted, fenceNo: fenceName);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFields(
    String title,
    String hintText,
    TextEditingController controller, {
    bool readOnly = false,
    bool isLast = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return LabelWidget(
      text: title,
      isRequired: !readOnly,
      child: CustomTextField(
        controller: controller,
        hintText: hintText,
        keyboardType: keyboardType,
        textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
        borderType: TextFieldBorderType.full,
        align: isLast ? TextAlign.center : TextAlign.start,
        readOnly: readOnly,
        validator: readOnly
            ? null
            : (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter $hintText';
                }
                return null;
              },
      ),
    );
  }
}
