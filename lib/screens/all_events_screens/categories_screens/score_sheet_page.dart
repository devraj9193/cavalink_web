import 'package:cavalink_web/screens/all_events_screens/categories_screens/widgets/common_participant_header.dart';
import 'package:cavalink_web/utils/constants.dart';
import 'package:cavalink_web/widgets/common_divider.dart';
import 'package:cavalink_web/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../controllers/models/club_models/categories_model.dart';
import '../../../controllers/models/club_models/events_model.dart';
import '../../../controllers/models/club_models/paricipants_model.dart';
import '../../../controllers/providers/fence_providers.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/pdf_download_helper.dart';

class ScoreSheetPage extends StatefulWidget {
  final Event event;
  final Category categories;
  final AgeGroups ageGroups;
  final String backRoute;

  const ScoreSheetPage({
    super.key,
    required this.ageGroups,
    required this.event,
    required this.categories,
    required this.backRoute,
  });

  @override
  State<ScoreSheetPage> createState() => _ScoreSheetPageState();
}

class _ScoreSheetPageState extends State<ScoreSheetPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<FenceProvider>().fetchParticipantScore(
          context, widget.event.id ?? 0, widget.categories.categoryId ?? 0);
    });
  }

  void _downloadPdf(FenceProvider provider) {
    final bytes = provider.participantScorePdfBytes;

    if (bytes == null || bytes.isEmpty) {
      return;
    }

    final categoryName = widget.categories.categoryName?.trim() ?? 'Category';

    final ageGroupName = widget.ageGroups.ageGroupName?.trim() ?? 'AgeGroup';

    final fileName = '${categoryName}_${ageGroupName}_ScoreSheet.pdf'
        .replaceAll(RegExp(r'[\\/:*?"<>| ]'), '_');

    PdfDownloadHelper.downloadPdf(bytes: bytes, fileName: fileName);
  }

  PreferredSizeWidget buildParticipantsHeader(
      ) {

    return CommonParticipantHeader(
      eventName: widget.event.name ?? "Event",
      categoryName: widget.categories.categoryName ?? "Category",
      ageGroupName: widget.ageGroups.ageGroupName ?? "Age Group",
      onBack: () => NavigationHelper.pop(context),
      actions: [
        GestureDetector(
          onTap: () {
            _downloadPdf(context.read<FenceProvider>());
          },
          child: Tooltip(
            message: 'Download PDF',
            child: Card(
              color: cavaLinkPrimaryColor,
              margin: EdgeInsets.only(right: 2.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(
                  color: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Icon(
                  Icons.download,
                  color: gWhiteColor,
                  size: 2.5.h,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gBgColor,
      appBar: buildParticipantsHeader(),
      body: Consumer<FenceProvider>(
        builder: (context, provider, child) {
          if (provider.isParticipantScore) {
            return const Center(child: LoadingIndicator());
          }

          if (provider.participantScoreError != null) {
            return Center(
              child: Text(
                provider.participantScoreError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: cavaLinkPrimaryButtonColor),
              ),
            );
          }

          final bytes = provider.participantScorePdfBytes;

          if (bytes == null || bytes.isEmpty) {
            return const Center(child: Text('PDF not available'));
          }

          debugPrint('PDF VIEWER RECEIVING: ${bytes.length} bytes');

          return Column(
            children: [
              Expanded(
                child: SizedBox.expand(
                  child: SfPdfViewer.memory(bytes),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
