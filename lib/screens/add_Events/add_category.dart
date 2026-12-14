import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/providers/add_event_provider.dart';
import '../../utils/constants.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import 'widgets/card_item_view.dart';
import 'widgets/common_form_dialog.dart';
import 'widgets/common_header_row.dart';
import 'widgets/text_field_heading.dart';

class AddCategory extends StatefulWidget {
  final UserDetails? userDetails;

  const AddCategory({super.key, this.userDetails});

  @override
  State<AddCategory> createState() => _AddCategoryState();
}

class _AddCategoryState extends State<AddCategory> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = Provider.of<AddEventProvider>(context);

    return CommonHeaderRow(
      title: "Categories",
      buttonText: "Add Category",
      onAddPressed: () => showAddCategoryDialog(context, provider, responsive),
      child: provider.clubCategories == null || provider.clubCategories!.isEmpty
          ? const Text("No categories available")
          : Wrap(
              spacing: 0.5.w,
              runSpacing: 1.h,
              children: List.generate(
                provider.clubCategories!.length,
                (index) {
                  final category = provider.clubCategories![index];
                  return IconNameCard(
                    icon: Icons.flag_outlined,
                    title: category.categoryName ?? "",
                  );
                },
              ),
            ),
    );
  }

  void showAddCategoryDialog(BuildContext context, AddEventProvider provider,
      ResponsiveHelper responsive) {
    final formKey = GlobalKey<FormState>();

    showCommonFormDialog(
      context: context,
      title: 'Add Category',
      formKey: formKey,
      isLoading: provider.isAddCategoryLoading,
      onSubmit: (context) async {
        await provider.submitClubCategory(
          context: context,
          clubId: widget.userDetails?.clubId ?? 0,
        );
      },
      formFields: [
        LabelWidget(
          text: "Category Name",
          isRequired: true,
          child: CustomTextField(
            controller: provider.categoryNameController,
            hintText: "Category Name",
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            borderType: TextFieldBorderType.full,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your Category Name';
              }

              if (value.trim().length < 3) {
                return 'Category Name must be at least 3 characters';
              }

              return null;
            },
          ),
        ),
      ],
    );
  }
}
