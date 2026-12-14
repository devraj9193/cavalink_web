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

class AddAgeGroup extends StatefulWidget {
  final UserDetails? userDetails;

  const AddAgeGroup({super.key, this.userDetails});

  @override
  State<AddAgeGroup> createState() => _AddAgeGroupState();
}

class _AddAgeGroupState extends State<AddAgeGroup> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<AddEventProvider>(context);


    return CommonHeaderRow(
      title: "Age Groups",
      buttonText: "Add Age Group",
      onAddPressed: () => showAddAgeGroupDialog(context, provider, responsive),
      child: provider.clubAgeGroups!.isEmpty
          ? const Text("No age groups available")
          : Wrap(
              spacing: 0.5.w,
              runSpacing: 1.h,
              children: List.generate(
                provider.clubAgeGroups!.length,
                (index) {
                  final category = provider.clubAgeGroups![index];
                  return IconNameCard(
                    icon: Icons.cake_outlined,
                    title: category.ageGroupName ?? "",
                  );
                },
              ),
            ),
    );
  }

  void showAddAgeGroupDialog(BuildContext context, AddEventProvider provider,
      ResponsiveHelper responsive) {
    final formKey = GlobalKey<FormState>();

    showCommonFormDialog(
      context: context,
      title: 'Add Age Group',
      formKey: formKey,
      isLoading: provider.isAddAgeGroupLoading,
      onSubmit: (context) async {
        await provider.submitAgeGroup(
          context: context,
          clubId: widget.userDetails?.clubId ?? 0,
        );
      },
      formFields: [
        Row(
          children: [
            Expanded(
              child: LabelWidget(
                text: "Age From",
                isRequired: true,
                child: CustomTextField(
                  controller: provider.ageGroupFromController,
                  hintText: "From",
                  keyboardType: TextInputType.number,
                  borderType: TextFieldBorderType.full,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Age From is required';
                    }
                    int? age = int.tryParse(value);
                    if (age == null || age <= 0 || age > 99) {
                      return 'Enter valid age (1-99)';
                    }
                    return null;
                  },
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: LabelWidget(
                text: "Age To",
                isRequired: true,
                child: CustomTextField(
                  controller: provider.ageGroupToController,
                  hintText: "To",
                  keyboardType: TextInputType.number,
                  borderType: TextFieldBorderType.full,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Age To is Required';
                    int? age = int.tryParse(value);
                    if (age == null || age < 1 || age > 99) return '1-99';
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
