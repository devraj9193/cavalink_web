import 'package:cavalink_web/controllers/providers/add_event_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../utils/constants.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import 'widgets/card_item_view.dart';
import 'widgets/common_form_dialog.dart';
import 'widgets/common_header_row.dart';
import 'widgets/text_field_heading.dart';

class AddClubHorse extends StatefulWidget {
  final UserDetails? userDetails;

  const AddClubHorse({
    super.key,
    this.userDetails,
  });

  @override
  State<AddClubHorse> createState() => _AddClubHorseState();
}

class _AddClubHorseState extends State<AddClubHorse> {
  final List<String> genderList = [
    "Male",
    "Female",
    "Others",
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<AddEventProvider>(context);

    return CommonHeaderRow(
      title: "Horses",
      buttonText: "Add Horse",
      onAddPressed: () => showAddAgeGroupDialog(
        context,
        provider,
        responsive,
      ),
      child: provider.clubHorses!.isEmpty
          ? const Text("No Horses available")
          : Wrap(
              spacing: 0.5.w,
              runSpacing: 2.h,
              children: List.generate(
                provider.clubHorses!.length,
                (index) {
                  final category = provider.clubHorses![index];

                  return IconNameCard(
                    icon: Icons.pets_outlined,
                    title: category.name ?? "",
                    isRider: true,
                    dob: category.dateOfBirth,
                    efiId: category.efiId,
                    gender: category.gender,
                    color: category.color,
                  );
                },
              ),
            ),
    );
  }

  void showAddAgeGroupDialog(
    BuildContext context,
    AddEventProvider provider,
    ResponsiveHelper responsive,
  ) {
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, updateDialogState) {
          return CommonFormDialog(
            title: 'Add Horse',
            formKey: formKey,
            isLoading: provider.isAddHorsesLoading,
            onSubmit: (context) => provider.submitHorse(
              context: context,
              clubId: widget.userDetails?.clubId ?? 0,
            ),
            formFields: [
              // ====================================================
              // HORSE NAME
              // ====================================================

              LabelWidget(
                text: "Horse Name",
                isRequired: true,
                child: CustomTextField(
                  controller: provider.horseNameController,
                  hintText: "Horse Name",
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  borderType: TextFieldBorderType.full,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your Horse Name';
                    }

                    if (value.trim().length < 2) {
                      return 'Horse Name must be at least 2 characters';
                    }

                    return null;
                  },
                ),
              ),

              SizedBox(height: 2.h),

              // ====================================================
              // HORSE EFI ID
              // ====================================================

              LabelWidget(
                text: "Horse EFI ID",
                isRequired: true,
                child: CustomTextField(
                  controller: provider.horseEfiIdController,
                  hintText: "Horse EFI ID",
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  borderType: TextFieldBorderType.full,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your Horse EFI ID';
                    }

                    if (value.trim().length < 2) {
                      return 'Horse EFI ID must be at least 2 characters';
                    }

                    return null;
                  },
                ),
              ),

              SizedBox(height: 2.h),

              // ====================================================
              // DATE OF BIRTH + GENDER
              // ====================================================

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ------------------------------------------------
                  // DATE OF BIRTH
                  // ------------------------------------------------

                  Expanded(
                    child: LabelWidget(
                      text: "Date of Birth",
                      isRequired: true,
                      child: CustomTextField(
                        controller: provider.horseDobController,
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
                            provider.horseDobController.text = DateFormat(
                              'yyyy-MM-dd',
                            ).format(picked);
                          }
                        },
                        suffixIcon: Icons.calendar_today,
                        borderType: TextFieldBorderType.full,
                      ),
                    ),
                  ),

                  SizedBox(width: 1.w),

                  // ------------------------------------------------
                  // GENDER
                  // ------------------------------------------------

                  Expanded(
                    child: LabelWidget(
                      text: "Gender",
                      isRequired: true,
                      child: CommonDropdown(
                        label: "Gender",
                        value: provider.selectedHorseGender,
                        priority: genderList,
                        isFullBorder: true,
                        showCheckIcon: false,
                        onChanged: (v) {
                          if (v == null) return;

                          provider.selectedHorseGender = v;
                        },
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              // ====================================================
              // HORSE COLOR
              // ====================================================

              LabelWidget(
                text: "Horse Color",
                isRequired: true,
                child: CustomTextField(
                  controller: provider.horseColorController,
                  hintText: "Horse Color",
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  borderType: TextFieldBorderType.full,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please select a color';
                    }

                    return null;
                  },
                ),
              ),

              SizedBox(height: 2.h),

              // ====================================================
              // IS NOMINEE
              // ====================================================
              LabelWidget(
                text: "Is Nominee",
                isRequired: true,
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        updateDialogState(() {
                          provider.selectedHorseNominee = "Yes";
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<String>(
                            value: "Yes",
                            groupValue: provider.selectedHorseNominee,
                            activeColor: gSecondaryColor,
                            onChanged: (value) {
                              updateDialogState(() {
                                provider.selectedHorseNominee = value;
                              });
                            },
                          ),
                          const Text("Yes"),
                          SizedBox(width: 1.w),
                        ],
                      ),
                    ),
                    SizedBox(width: 1.w),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        updateDialogState(() {
                          provider.selectedHorseNominee = "No";
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<String>(
                            value: "No",
                            groupValue: provider.selectedHorseNominee,
                            activeColor: gSecondaryColor,
                            onChanged: (value) {
                              updateDialogState(() {
                                provider.selectedHorseNominee = value;
                              });
                            },
                          ),
                          const Text("No"),
                          SizedBox(width: 1.w),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
