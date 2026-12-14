import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/providers/add_event_provider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import 'widgets/card_item_view.dart';
import 'widgets/common_form_dialog.dart';
import 'widgets/common_header_row.dart';
import 'widgets/text_field_heading.dart';

class AddClubRider extends StatefulWidget {
  final UserDetails? userDetails;

  const AddClubRider({super.key, this.userDetails});

  @override
  State<AddClubRider> createState() => _AddClubRiderState();
}

class _AddClubRiderState extends State<AddClubRider> {
  List genderList = ["Male","Female","Others"];
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<AddEventProvider>(context);

    return CommonHeaderRow(
      title: "Riders",
      buttonText: "Add Rider",
      onAddPressed: () =>
          showAddAgeGroupDialog(context, provider, responsive),
      child: Wrap(
        spacing: 0.5.w,
        runSpacing: 2.h,
        children: List.generate(
          provider.clubRiders!.length,
              (index) {
            final category = provider.clubRiders![index];
            return IconNameCard(
              icon: Icons.person_outline,
              title: category.name ?? "",
              isRider: true,
              dob: category.dateOfBirth,
              efiId: category.efiId,
              gender: category.gender,
            );
          },
        ),
      ),
    );
  }

  void showAddAgeGroupDialog(BuildContext context, AddEventProvider provider,
      ResponsiveHelper responsive) {
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, updateDialogState) => CommonFormDialog(
          title: 'Add Rider',
          formKey: formKey,
          isLoading: provider.isAddRidersLoading,
          onSubmit: (context) => provider.submitClubRider(
            context: context,
            clubId: widget.userDetails?.clubId ?? 0,
          ),
          formFields: [
            LabelWidget(
              text: "Rider Name",
              isRequired: true,
              child: CustomTextField(
                controller: provider.riderNameController,
                hintText: "Rider Name",
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                borderType: TextFieldBorderType.full,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your Rider Name';
                  }
                  if (value.trim().length < 2) {
                    return 'Rider Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
            ),SizedBox(height: 2.h),
            LabelWidget(
              text: "Rider EFI ID",
              isRequired: true,
              child: CustomTextField(
                controller: provider.riderEfiIdController,
                hintText: "Rider EFI ID",
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                borderType: TextFieldBorderType.full,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your Rider EFI ID';
                  }
                  if (value.trim().length < 2) {
                    return 'Rider EFI ID must be at least 2 characters';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: LabelWidget(
                    text: "Date of Birth",
                    isRequired: true,
                    child:CustomTextField(
                      controller: provider.riderDobController,
                      hintText: 'yyyy-MM-dd',
                      readOnly: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please select Date of Birth';
                        }
                        return null;
                      },
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(1900),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          provider.riderDobController.text = DateFormat('yyyy-MM-dd').format(picked);
                        }
                      },
                      suffixIcon: Icons.calendar_today,  // 🔹 Works!
                      borderType: TextFieldBorderType.full,
                    ),
                  ),
                ),
                SizedBox(width:1.w),
                Expanded(
                  child: LabelWidget(
                    text: "Gender",
                    isRequired: true,
                    child: CommonDropdown(
                      label: "Gender",
                      value: provider.selectedRiderGender,
                      priority: genderList,
                      isFullBorder: true,
                      showCheckIcon: false,
                      onChanged: (v) {
                        provider.selectedRiderGender = v!;
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
