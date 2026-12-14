import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/providers/add_event_provider.dart';
import '../../utils/app_config.dart';
import '../../utils/constants.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/common_divider.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import 'widgets/multi_select_drop_down.dart';
import 'widgets/small_text_field.dart';
import 'widgets/text_field_heading.dart';

class AddEventScreen extends StatefulWidget {
  final UserDetails? userDetails;

  const AddEventScreen({super.key, this.userDetails});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController eventName = TextEditingController();
  final TextEditingController location = TextEditingController();

  DateTime? startDate;
  DateTime? endDate;

  List<String> categoriesList = [
    "Junior",
    "Sub Junior",
    "Senior",
  ];

  List<String> ageGroupList = ["Age 10-12yrs", "Age 12-14yrs", "Age 15-17yrs"];

  // Dynamic Category Blocks
  List<CategoryBlockModel> _blocks = [];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AddEventProvider>(context, listen: false);

      final clubId = widget.userDetails?.clubId ?? 0;

      provider.fetchClubCategories(context, clubId);
      provider.fetchClubAgeGroups(context, clubId);
      provider.fetchClubFences(context, clubId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<AddEventProvider>(context);
    return Container(
      color: gBgColor,
      child: SingleChildScrollView(
        child: Card(
          elevation: 7,
          margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          color: gWhiteColor,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
                  child: Text(
                    "Event Info",
                    style: TextStyle(
                      fontSize: fontSize14,
                      fontFamily: fontBold,
                      color: cavaLinkPrimaryColor,
                    ),
                  ),
                ),
                CommonDivider(verticalMargin: 0),

                /// ----------------- Event Info Card -----------------
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                  margin:
                      EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
                  color: gWhiteColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            top: 1.5.h, left: responsive.isMobile ? 2.w : 1.w),
                        child: Text(
                          "Event Details",
                          style: TextStyle(
                            fontSize: fontSize13,
                            fontFamily: fontBold,
                            color: cavaLinkPrimaryColor,
                          ),
                        ),
                      ),
                      Divider(),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 1.5.w, vertical: 2.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: LabelWidget(
                                    text: "Event Name",
                                    isRequired: true,
                                    child: CustomTextField(
                                      controller: eventName,
                                      hintText: "Event Name",
                                      keyboardType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                      borderType: TextFieldBorderType.full,
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter your Event Name';
                                        }
                                        if (value.trim().length < 3) {
                                          return 'Event Name must be at least 3 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: LabelWidget(
                                    text: "Start Date",
                                    isRequired: true,
                                    child: CustomTextField(
                                      controller: TextEditingController(
                                        text: startDate != null
                                            ? DateFormat('yyyy-MM-dd')
                                                .format(startDate!)
                                            : '',
                                      ),
                                      hintText: 'yyyy-MM-dd',
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return 'Please Select a Start Date';
                                        }
                                        return null;
                                      },
                                      onTap: () async {
                                        final DateTime? picked =
                                            await showDatePicker(
                                          context: context,
                                          initialDate:
                                              startDate ?? DateTime.now(),
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime(2100),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            startDate = picked;
                                          });
                                        }
                                      },
                                      suffixIcon: Icons.calendar_today,
                                      borderType: TextFieldBorderType.full,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 3.h),
                            Row(
                              children: [
                                Expanded(
                                  child: LabelWidget(
                                    text: "End Date",
                                    isRequired: true,
                                    child: CustomTextField(
                                      controller: TextEditingController(
                                        text: endDate != null
                                            ? DateFormat('yyyy-MM-dd')
                                                .format(endDate!)
                                            : '',
                                      ),
                                      hintText: 'yyyy-MM-dd',
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return 'Please Select a End Date';
                                        }
                                        return null;
                                      },
                                      onTap: () async {
                                        final DateTime? picked =
                                            await showDatePicker(
                                          context: context,
                                          initialDate:
                                              endDate ?? DateTime.now(),
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime(2100),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            endDate = picked;
                                          });
                                        }
                                      },
                                      suffixIcon: Icons.calendar_today,
                                      borderType: TextFieldBorderType.full,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: LabelWidget(
                                    text: "Location",
                                    isRequired: true,
                                    child: CustomTextField(
                                      controller: location,
                                      hintText: "Location",
                                      keyboardType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                      borderType: TextFieldBorderType.full,
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter your Location';
                                        }
                                        if (value.trim().length < 3) {
                                          return 'Location must be at least 3 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                /// ----------------- Categories Section -----------------
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                  margin:
                      EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
                  color: gWhiteColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            top: 1.5.h,
                            left: responsive.isMobile ? 2.w : 1.w,
                            right: 2.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Categories Details",
                              style: TextStyle(
                                fontSize: fontSize13,
                                fontFamily: fontBold,
                                color: cavaLinkPrimaryColor,
                              ),
                            ),
                            ButtonWidget(
                              text: "Add Category",
                              onPressed: () {
                                setState(() {
                                  _blocks.add(CategoryBlockModel());
                                });
                              },
                              color: cavaLinkAccentColor,
                            ),
                          ],
                        ),
                      ),
                      Divider(),
                      Column(
                        children: List.generate(
                            _blocks.length,
                            (i) =>
                                _buildCategoryBlock(i, provider, responsive)),
                      ),
                      SizedBox(height: 3.h),
                    ],
                  ),
                ),
                CommonDivider(verticalMargin: 3),
                Padding(
                  padding: EdgeInsets.only(right: 2.w, bottom: 3.h),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ButtonWidget(
                      text: "Save Submit",
                      onPressed: _isSubmitting ? null : () => _submit(provider),
                      isLoading: _isSubmitting,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBlock(
      int index, AddEventProvider provider, ResponsiveHelper responsive) {
    final block = _blocks[index];

    // category dropdown items (provider.clubCategories model expected to have id & categoryName)
    final categoryItems = (provider.clubCategories ?? []).map((c) {
      return DropdownMenuItem<String>(
        value: c.categoryId?.toString() ?? '',
        child: Text(c.categoryName ?? ''),
      );
    }).toList();

    final ageGroups = (provider.clubAgeGroups ?? []).map((c) {
      return DropdownMenuItem<String>(
        value: c.ageGroupId?.toString() ?? '',
        child: Text(c.ageGroupName ?? ''),
      );
    }).toList();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      margin: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
      color: gBgColor,
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
                top: 1.5.h,
                left: responsive.isMobile ? 2.w : 1.w,
                right: responsive.isMobile ? 2.w : 1.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Category #${index + 1}",
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontMedium,
                    color: cavaLinkPrimaryColor,
                  ),
                ),
                ButtonWidget(
                  onPressed: () {
                    setState(() {
                      block.dispose();
                      _blocks.removeAt(index);
                    });
                  },
                  text: "Remove",
                  color: cavaLinkErrorColor,
                )
              ],
            ),
          ),
          Divider(),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabelWidget(
                        text: "Select Category",
                        isRequired: true,
                        child: CommonDropdown(
                          label: "Select Category",
                          value: block.categoryId,
                          priority: categoryItems,
                          isFullBorder: true,
                          showCheckIcon: false,
                          onChanged: (v) {
                            setState(() {
                              block.categoryId = v; // ⬅ SAVE CATEGORY
                              block.selectedAgeGroupIds
                                  .clear(); // Reset old age groups
                              block.ageGroupData.clear(); // Reset details
                            });
                          },
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    if (block.categoryId != null &&
                        block.categoryId!.isNotEmpty)
                      Expanded(
                        child: LabelWidget(
                          text: "Select Age Groups",
                          isRequired: true,
                          child: MultiSelectDropdown(
                            hint: "Select Age Groups",
                            items: ageGroups,
                            selectedValues: block.selectedAgeGroupIds,
                            onChanged: (selectedIds) {
                              // Detect if user is adding or removing
                              final isAdding = selectedIds.length >
                                  block.selectedAgeGroupIds.length;

                              if (isAdding) {
                                // Validate previous selections before allowing new ones
                                bool allValid = true;
                                String? errorMsg;

                                for (var ag in block.ageGroupData) {
                                  if (ag.speedCtrl.text.trim().isEmpty ||
                                      ag.lengthCtrl.text.trim().isEmpty ||
                                      ag.timeAllowedCtrl.text.trim().isEmpty ||
                                      ag.timeLimitCtrl.text.trim().isEmpty ||
                                      ag.startTimeCtrl.text.trim().isEmpty ||
                                      ag.tableCtrl.text.trim().isEmpty ||
                                      ag.heightCtrl.text.trim().isEmpty ||
                                      ag.obstacleCtrl.text.trim().isEmpty ||
                                      ag.effortsCtrl.text.trim().isEmpty ||
                                      ag.courseWalkCtrl.text.trim().isEmpty ||
                                      ag.penaltyCtrl.text.trim().isEmpty) {
                                    allValid = false;
                                    errorMsg =
                                        "Please fill all fields for ${ag.ageGroupName}";
                                    break;
                                  }
                                  if (ag.fences.isEmpty) {
                                    allValid = false;
                                    errorMsg =
                                        "Please select at least one fence for ${ag.ageGroupName}";
                                    break;
                                  }
                                }

                                if (!allValid) {
                                  AppConfig().showSnackBar(
                                      context,
                                      errorMsg ??
                                          "Please complete previous age groups",
                                      isError: true);
                                  return; // Prevent adding new age group
                                }
                              }

                              // Update selection (both adding and removing allowed)
                              final oldAgeGroupData =
                                  List<AgeGroupDataModel>.from(
                                      block.ageGroupData);

                              setState(() {
                                block.selectedAgeGroupIds = selectedIds;

                                block.ageGroupData = selectedIds.map((id) {
                                  final matched =
                                      provider.clubAgeGroups?.firstWhere(
                                    (e) => e.ageGroupId.toString() == id,
                                  );

                                  return oldAgeGroupData.firstWhere(
                                    (x) => x.ageGroupId == id,
                                    orElse: () => AgeGroupDataModel(
                                      ageGroupId: id,
                                      ageGroupName: matched?.ageGroupName ?? '',
                                    ),
                                  );
                                }).toList();
                              });
                            },
                          ),
                        ),
                      )
                    else
                      Expanded(child: Container()),
                  ],
                ),
                SizedBox(height: 1.5.h),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: 15,
                      runSpacing: 15,
                      children: block.ageGroupData.map((agData) {
                        return SizedBox(
                          width: responsive.isMobile
                              ? constraints.maxWidth
                              : (constraints.maxWidth / 2) - 20,
                          child: _buildAgeGroupDetailCard(
                              agData, block, provider, responsive),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          // Category dropdown
        ],
      ),
    );
  }

  Widget _buildAgeGroupDetailCard(
      AgeGroupDataModel agData,
      CategoryBlockModel parentBlock,
      AddEventProvider provider,
      ResponsiveHelper responsive) {
    final fences = provider.clubFences ?? [];

    return Container(
      margin: EdgeInsets.only(bottom: 1.5.h),
      padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 2.w : 1.5.w, vertical: 1.5.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                agData.ageGroupName ?? agData.ageGroupId,
                style: TextStyle(
                  color: cavaLinkAccentColor,
                  fontFamily: fontMedium,
                  fontSize: fontSize11,
                ),
              ),
              Row(
                children: [
                  Transform.scale(
                    scale: 0.75, // reduce size
                    child:Checkbox(
                    activeColor: cavaLinkPrimaryColor,
                    value: fences.isNotEmpty &&
                        agData.fences.length == fences.length,
                    onChanged: fences.isEmpty
                        ? null
                        : (value) {
                            setState(() {
                              if (value == true) {
                                agData.fences =
                                    fences.map((f) => f.id.toString()).toList();
                              } else {
                                agData.fences.clear();
                              }
                            });
                          },
                  ),),
                  Text(
                    "Select All",
                    style: TextStyle(
                      color: gHintTextColor,
                      fontFamily: fontBook,
                      fontSize: fontSize10,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: SmallTextField(
                  label: "Speed (M/MIN)",
                  controller: agData.speedCtrl,
                  hint: "Speed (M/MIN)",
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: SmallTextField(
                  label: "Length (MTR)",
                  controller: agData.lengthCtrl,
                  hint: "Length (MTR)",
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: SmallTextField(
                  label: "Time Allowed (SEC)",
                  controller: agData.timeAllowedCtrl,
                  hint: "Time Allowed (SEC)",
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: SmallTextField(
                  label: "Time Limit (SEC)",
                  controller: agData.timeLimitCtrl,
                  hint: "Time Limit (SEC)",
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: SmallTextField(
                  label: "Start Time (HRS)",
                  controller: agData.startTimeCtrl,
                  hint: "Start Time (HRS)",
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: SmallTextField(
                  label: "Table",
                  controller: agData.tableCtrl,
                  hint: "Table",
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: SmallTextField(
                  label: "Height (CM)",
                  controller: agData.heightCtrl,
                  hint: "Height (CM)",
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: SmallTextField(
                  label: "Obstacle",
                  controller: agData.obstacleCtrl,
                  hint: "Obstacle",
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: SmallTextField(
                  label: "Efforts",
                  controller: agData.effortsCtrl,
                  hint: "Efforts",
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: SmallTextField(
                  label: "Course Walk (HRS)",
                  controller: agData.courseWalkCtrl,
                  hint: "Course Walk (HRS)",
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: SmallTextField(
                  label: "Penalty",
                  controller: agData.penaltyCtrl,
                  hint: "Penalty",
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(child: Container()),
            ],
          ),
          SizedBox(height: 3.h),
      LabelWidget(
        text: "Jumps",
        isRequired: true,
        child:
          fences.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Text("No fences available"),
                  ),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: fences.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: responsive.isMobile ? 2 : 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 25,
                    childAspectRatio: 3.2,
                  ),
                  itemBuilder: (context, i) {
                    final fence = fences[i];

                    final fenceId = fence.id.toString();
                    final fenceNumber = fence.fenceNumber ?? '';

                    final selected = agData.fences.contains(fenceId);

                    return Row(
                      children: [
                        Transform.scale(
                          scale: 0.75, // reduce size
                          child: Checkbox(
                            value: selected,
                            activeColor: cavaLinkPrimaryColor,
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  if (!agData.fences.contains(fenceId)) {
                                    agData.fences.add(fenceId);
                                  }
                                } else {
                                  agData.fences.remove(fenceId);
                                }
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: Text(
                            fenceNumber,
                            style: TextStyle(
                              color: gBlackColor,
                              fontFamily: fontMedium,
                              fontSize: fontSize10,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  },
                ),),
        ],
      ),
    );
  }

  // ---------------- VALIDATION ----------------
  bool _isSubmitting = false;

  Future<void> _submit(AddEventProvider provider) async {
    if (!formKey.currentState!.validate()) {
      AppConfig().showSnackBar(
        context,
        "Please fix form errors",
        isError: true,
      );
      return;
    }

    if (_blocks.isEmpty) {
      AppConfig().showSnackBar(
        context,
        "Add at least one category",
        isError: true,
      );
      return;
    }

    // Validate categories & age groups
    for (var b in _blocks) {
      if (b.categoryId == null || b.categoryId!.isEmpty) {
        AppConfig().showSnackBar(
          context,
          "Select category in all blocks",
          isError: true,
        );
        return;
      }

      if (b.selectedAgeGroupIds.isEmpty) {
        AppConfig().showSnackBar(
          context,
          "Select age groups in every category",
          isError: true,
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);

    try {
      final token = provider.pref?.getString('token') ?? '';

      final clubId =
          widget.userDetails?.clubId?.toString() ??
              provider.pref?.getInt('club_id')?.toString() ??
              '';

      final payload = {
        "_token": token,
        "name": eventName.text.trim(),
        "club_id": clubId,
        "event_start_date":
        DateFormat("yyyy-MM-dd").format(startDate!),
        "event_end_date":
        DateFormat("yyyy-MM-dd").format(endDate!),
        "location": location.text.trim(),

        "categories": _blocks.map((b) {
          return {
            "category_id": b.categoryId ?? '',
            "selected_age_groups": b.selectedAgeGroupIds,

            "age_group_data": b.ageGroupData.map((agd) {
              return {
                "age_group_id": agd.ageGroupId,
                "speed": agd.speedCtrl.text.trim(),
                "length": agd.lengthCtrl.text.trim(),
                "time_allowed": agd.timeAllowedCtrl.text.trim(),
                "time_limit": agd.timeLimitCtrl.text.trim(),
                "start_time": agd.startTimeCtrl.text.trim(),
                "table": agd.tableCtrl.text.trim(),
                "height": agd.heightCtrl.text.trim(),
                "obstacle": agd.obstacleCtrl.text.trim(),
                "efforts": agd.effortsCtrl.text.trim(),
                "course_walk": agd.courseWalkCtrl.text.trim(),
                "penalty": agd.penaltyCtrl.text.trim(),

                // Dynamic fence IDs
                "fences": agd.fences,
              };
            }).toList(),
          };
        }).toList(),
      };

      await provider.submitEvent(
        context: context,
        payload: payload,
      );

      // Navigate only after successful API response
      context.go("/my-events/ongoing");
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class CategoryBlockModel {
  String? categoryId; // category id as string
  List<String> selectedAgeGroupIds;
  List<AgeGroupDataModel> ageGroupData;

  // default constructor
  CategoryBlockModel({
    this.categoryId,
    List<String>? selectedAgeGroupIds,
    List<AgeGroupDataModel>? ageGroupData,
  })  : selectedAgeGroupIds = selectedAgeGroupIds ?? [],
        ageGroupData = ageGroupData ?? [];

  // named clone constructor (correct & null-safe)
  CategoryBlockModel.clone(CategoryBlockModel src)
      : categoryId = src.categoryId,
        selectedAgeGroupIds = List<String>.from(src.selectedAgeGroupIds),
        ageGroupData =
            src.ageGroupData.map((e) => AgeGroupDataModel.clone(e)).toList();

  void dispose() {
    for (var a in ageGroupData) {
      a.dispose();
    }
  }
}

class AgeGroupDataModel {
  final String ageGroupId;
  String? ageGroupName;

  final TextEditingController speedCtrl = TextEditingController();
  final TextEditingController lengthCtrl = TextEditingController();
  final TextEditingController timeAllowedCtrl = TextEditingController();
  final TextEditingController timeLimitCtrl = TextEditingController();
  final TextEditingController startTimeCtrl = TextEditingController();
  final TextEditingController tableCtrl = TextEditingController();
  final TextEditingController heightCtrl = TextEditingController();
  final TextEditingController obstacleCtrl = TextEditingController();
  final TextEditingController effortsCtrl = TextEditingController();
  final TextEditingController courseWalkCtrl = TextEditingController();
  final TextEditingController penaltyCtrl = TextEditingController();

  // fences store selected fence ids as string list e.g. ["1","2","3"]
  List<String> fences = [];

  AgeGroupDataModel({required this.ageGroupId, this.ageGroupName});

  AgeGroupDataModel.clone(AgeGroupDataModel src)
      : ageGroupId = src.ageGroupId,
        ageGroupName = src.ageGroupName {
    speedCtrl.text = src.speedCtrl.text;
    lengthCtrl.text = src.lengthCtrl.text;
    timeAllowedCtrl.text = src.timeAllowedCtrl.text;
    timeLimitCtrl.text = src.timeLimitCtrl.text;
    startTimeCtrl.text = src.startTimeCtrl.text;
    tableCtrl.text = src.tableCtrl.text;
    heightCtrl.text = src.heightCtrl.text;
    obstacleCtrl.text = src.obstacleCtrl.text;
    effortsCtrl.text = src.effortsCtrl.text;
    courseWalkCtrl.text = src.courseWalkCtrl.text;
    penaltyCtrl.text = src.penaltyCtrl.text;
    fences = List.from(src.fences);
  }

  void dispose() {
    speedCtrl.dispose();
    lengthCtrl.dispose();
    timeAllowedCtrl.dispose();
    timeLimitCtrl.dispose();
    startTimeCtrl.dispose();
    tableCtrl.dispose();
    heightCtrl.dispose();
    obstacleCtrl.dispose();
    effortsCtrl.dispose();
    courseWalkCtrl.dispose();
    penaltyCtrl.dispose();
  }
}
