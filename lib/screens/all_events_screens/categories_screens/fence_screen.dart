import 'package:cavalink_web/screens/all_events_screens/categories_screens/widgets/common_participant_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/club_models/categories_model.dart';
import '../../../controllers/models/club_models/events_model.dart';
import '../../../controllers/models/club_models/paricipants_model.dart';
import '../../../controllers/providers/fence_providers.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_empty_state.dart';
import 'total_points_screen.dart';
import 'widgets/fence_box_widget.dart';

class FenceAnswers {
  int? id;
  String? name;
  String? resultCode;
  String? faultPenalty;
  String? notes;

  FenceAnswers({
    this.id,
    this.name,
    this.resultCode,
    this.faultPenalty,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "result_code": resultCode,
        "fault_penalty": faultPenalty,
        "notes": notes,
      };
}

class FenceScreen extends StatefulWidget {
  final Event event;
  final Category categories;
  final AgeGroups ageGroups;
  final Participants participants;
  final String backRoute;

  const FenceScreen({
    super.key,
    required this.ageGroups,
    required this.event,
    required this.categories,
    required this.participants,
    required this.backRoute,
  });

  @override
  State<FenceScreen> createState() => _FenceScreenState();
}

class _FenceScreenState extends State<FenceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FenceProvider>(context, listen: false)
          .loadFences(widget.participants.ageGroups?.fences ?? []);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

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
        body: Consumer<FenceProvider>(
          builder: (context, provider, _) {
            if (provider.totalFences == 0 ||
                provider.currentFence >= provider.totalFences) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final currentFenceData = provider.fences[provider.currentFence];
            final fenceName = currentFenceData.name ?? "Fence";

            return responsive.isMobile
                ? buildLeftSide(fenceName, provider, responsive)
                : Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: buildLeftSide(
                                  fenceName, provider, responsive),
                            ),
                            Container(
                              width: 1.5,
                              height: double.infinity,
                              color: kLineColor
                                  .withAlpha(AlphaHelper.fromOpacity(0.2)),
                            ),
                            Expanded(
                              flex: 2,
                              child: buildRightSide(
                                  fenceName, provider, responsive),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  buildLeftSide(
      String fenceName, FenceProvider provider, ScreenSizeHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 3.h),
      child: Column(
        children: [
          // Rider | Horse (dummy now)
          Center(
            child: Text(
              "Rider : ${widget.participants.riderName} | Horse : ${widget.participants.horseName}",
              style: TextStyle(
                fontSize: fontSize13,
                fontFamily: fontBold,
                color: cavaLinkPrimaryColor,
              ),
            ),
          ),
          SizedBox(height: 5.h),

          // Fence title
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: responsive.isMobile ? 2.w : 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      "FENCE : ",
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: gHintTextColor,
                      ),
                    ),
                    Text(
                      fenceName,
                      style: TextStyle(
                        fontSize: fontSize12,
                        fontFamily: fontMedium,
                        color: cavaLinkPrimaryColor,
                      ),
                    ),
                  ],
                ),
                ButtonWidget(
                  text: "Withdrawn",
                  onPressed: () => _showWithdrawnDialog(),
                  color: cavaLinkErrorColor,
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Options
          if (provider.selections.isNotEmpty &&
              provider.currentFence < provider.selections.length)
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                buildOption(provider, "PASS", responsive),
                buildOption(provider, "R1", responsive),
                buildOption(provider, "R2", responsive),
                buildOption(provider, "4", responsive),
              ],
            ),

          const Spacer(),

          if (provider.r1SelectedForFence[provider.currentFence])
            Text(
              "Second Attempt",
              style: TextStyle(
                color: cavaLinkErrorColor,
                fontSize: fontSize11,
                fontFamily: fontMedium,
              ),
            ),

          const Spacer(),

          // Navigation + Submit
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // BACK + Counter + NEXT
              Row(
                children: [
                  IconButton(
                    onPressed:
                        provider.currentFence > 0 ? provider.goBack : null,
                    icon: Icon(Icons.arrow_back_ios, size: 2.5.h),
                  ),
                  Text(
                    "${provider.currentFence + 1} / ${provider.totalFences}",
                    style: TextStyle(
                      fontSize: fontSize11,
                      fontFamily: fontMedium,
                      color: cavaLinkPrimaryColor,
                    ),
                  ),
                  IconButton(
                    onPressed:
                        provider.answers[provider.currentFence] != null &&
                                !provider.isLastFence()
                            ? provider.goNext
                            : null,
                    icon: Icon(Icons.arrow_forward_ios, size: 2.5.h),
                  ),
                ],
              ),

              // NEXT / SUBMIT BUTTON
              ButtonWidget(
                text: provider.isLastFence() ? "Submit" : "Next",
                onPressed: provider.isLastFence()
                    ? (provider.allAnswered
                        ? () => goToTotal(status: "active")
                        : null)
                    : (provider.canGoNext(provider.currentFence)
                        ? () => onNextClick(provider)
                        : null),
              ),
            ],
          ),

          const Spacer(),

          // Summary
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Text(
                    "Pass points : ",
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: fontBook,
                      color: gHintTextColor,
                    ),
                  ),
                  Text(
                    "${provider.passPoints}",
                    style: TextStyle(
                      fontSize: fontSize12,
                      fontFamily: fontMedium,
                      color: cavaLinkPrimaryColor,
                    ),
                  ),
                ],
              ),
              Text(
                "   |   ",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  Text(
                    "Penalty Points : ",
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: fontBook,
                      color: gHintTextColor,
                    ),
                  ),
                  Text(
                    "${provider.penaltyPoints}",
                    style: TextStyle(
                      fontSize: fontSize12,
                      fontFamily: fontMedium,
                      color: cavaLinkPrimaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Spacer(),
        ],
      ),
    );
  }

  buildRightSide(
      String fenceName, FenceProvider provider, ScreenSizeHelper responsive) {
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
          const SizedBox(height: 20),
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

  Widget buildOption(
      FenceProvider provider, String text, ScreenSizeHelper responsive) {
    final int index = provider.currentFence;

    if (provider.selections.isEmpty || index >= provider.selections.length) {
      return const SizedBox();
    }

    final selections = provider.selections[index];

    final bool isSelected = selections.contains(text);

    bool isDisabled = false;

    // 1️⃣ Only ONE fence can use R1
    if (text == "R1") {
      if (provider.r1Used && !provider.r1SelectedForFence[index]) {
        isDisabled = true;
      }
    }

    // 2️⃣ R2 allowed ONLY after R1 is used anywhere
    if (text == "R2") {
      if (!provider.r1Used && !provider.r1SelectedForFence[index]) {
        isDisabled = true;
      }
    }

    // ❌ DO NOT DISABLE ANYTHING ELSE
    // PASS always enabled
    // 4 always enabled

    // COLORS
    Color bgColor = Colors.white;
    Color textColor = mainColor;

    if (isSelected) {
      switch (text) {
        case "PASS":
          bgColor = Colors.green;
          textColor = gWhiteColor;
          break;
        case "R1":
          bgColor = Colors.orange;
          textColor = gWhiteColor;
          break;
        case "R2":
        case "4":
          bgColor = cavaLinkErrorColor;
          textColor = gWhiteColor;
          break;
      }
    } else if (isDisabled) {
      bgColor = Colors.grey.shade300;
      textColor = Colors.grey;
    }

    return GestureDetector(
      onTap: isDisabled ? null : () => provider.selectAnswer(text),
      child: Opacity(
        opacity: isDisabled ? 0.4 : 1,
        child: Container(
          width: responsive.isMobile ? 40.w : 13.w,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? Colors.transparent : borderColor,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: textColor,
              fontFamily: isSelected ? fontBold : fontMedium,
              fontSize: isSelected ? fontSize12 : fontSize10,
            ),
          ),
        ),
      ),
    );
  }

  void _showWithdrawnDialog() {
    final res = ScreenSizeHelper(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return CommonDialog(
          title: "Withdraw Rider?",
          width: res.isTablet || res.isMobile ? double.maxFinite : 35,
          centerTitle: true,
          isButtons: true,
          secondaryButtonText: "No",
          primaryButtonText: "Yes",

          content: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 1.w,
              vertical: 1.h,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red.withAlpha(20),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 36,
                    ),
                  ),

                  SizedBox(height: 2.h),

                  Text(
                    "This player will be withdrawn.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: fontMedium,
                      fontSize: fontSize13,
                      color: gBlackColor,
                    ),
                  ),

                  SizedBox(height: 0.8.h),

                  Text(
                    "Are you sure you want to withdraw this player?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: fontBook,
                      fontSize: fontSize10,
                      color: gHintTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          onSecondaryPressed: () {
            Navigator.pop(dialogContext);
          },

          onPrimaryPressed: () {
            Navigator.pop(dialogContext);
            goToTotal(status: "withdrawn");
          },
        );
      },
    );
  }

  void onNextClick(FenceProvider provider) {
    final int index = provider.currentFence;
    final selections = provider.selections[index];
    final res = ScreenSizeHelper(
        context); // ============================================================
    // R2 → ELIMINATION CONFIRMATION
    // ============================================================
    if (selections.contains("R2")) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return CommonDialog(
            title: "Are you sure?",
            width: res.isTablet || res.isMobile ? double.maxFinite : 35,
            centerTitle: true,
            isButtons: true,
            secondaryButtonText: "No",
            primaryButtonText: "Yes",

            content: Padding(
              padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red.withAlpha(20),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 36,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "This player will be eliminated.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: fontMedium,
                      fontSize: fontSize13,
                      color: gBlackColor,
                    ),
                  ),
                  SizedBox(height: 0.8.h),
                  Text(
                    "R2 has been selected for this fence. "
                    "Are you sure you want to continue?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: fontBook,
                      fontSize: fontSize10,
                      color: gHintTextColor,
                    ),
                  ),
                ],
              ),
            ),

            // No
            onSecondaryPressed: () {
              Navigator.pop(dialogContext);
            },

            // Yes
            onPrimaryPressed: () {
              Navigator.pop(dialogContext);

              goToTotal(
                status: "eliminated",
              );
            },
          );
        },
      );

      return;
    }

    // ============================================================
    // NORMAL NEXT
    // ============================================================
    provider.goNext();
  }

  void goToTotal({required String status}) {
    NavigationHelper.push(
      context,
      TotalPointsScreen(
        event: widget.event,
        categories: widget.categories,
        ageGroups: widget.ageGroups,
        participants: widget.participants,
        status: status,
        backRoute: widget.backRoute,
      ),
    );
  }
}
