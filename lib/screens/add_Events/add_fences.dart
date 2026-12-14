import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/providers/add_event_provider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import 'widgets/card_item_view.dart';
import 'widgets/common_form_dialog.dart';
import 'widgets/common_header_row.dart';
import 'widgets/text_field_heading.dart';

class AddFences extends StatefulWidget {
  final UserDetails? userDetails;

  const AddFences({super.key, this.userDetails});

  @override
  State<AddFences> createState() => _AddFencesState();
}

class _AddFencesState extends State<AddFences> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<AddEventProvider>(context);

    return CommonHeaderRow(
      title: "Fences",
      buttonText: "Add Fence",
      onAddPressed: () => showAddFenceDialog(context, provider, responsive),
      child: provider.clubAgeGroups!.isEmpty
          ? const Text("No Fences available")
          : Wrap(
              spacing: 0.5.w,
              runSpacing: 1.h,
              children: List.generate(
                provider.clubFences!.length,
                (index) {
                  final fences = provider.clubFences![index];
                  return IconNameCard(
                    icon: Icons.fence_outlined,
                    title: fences.fenceNumber ?? "",
                  );
                },
              ),
            ),
    );
  }

  void showAddFenceDialog(BuildContext context, AddEventProvider provider,
      ResponsiveHelper responsive) {
    final formKey = GlobalKey<FormState>();

    showCommonFormDialog(
      context: context,
      title: 'Add Fences',
      formKey: formKey,
      isLoading: provider.isAddFenceLoading,
      onSubmit: (context) async {
        await provider.submitFence(
          context: context,
          clubId: widget.userDetails?.clubId ?? 0,
        );
      },
      formFields: [
        LabelWidget(
          text: "Fence",
          isRequired: true,
          child: CustomTextField(
            controller: provider.fenceController,
            hintText: "Fence",
            keyboardType: TextInputType.emailAddress,
            borderType: TextFieldBorderType.full,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Fence is required';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}
