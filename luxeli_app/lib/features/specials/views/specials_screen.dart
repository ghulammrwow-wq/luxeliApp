import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/specials/providers/specials_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:luxeli_app/core/constants/app_images.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/features/specials/widgets/special_request_list.dart';
import 'package:luxeli_app/shared_widgets/service_header.dart';
import 'package:luxeli_app/shared_widgets/custom_flushbar.dart';
import 'package:luxeli_app/shared_widgets/custom_filter_dialog.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';

class SpecialsScreen extends StatelessWidget {
  const SpecialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final specialsProvider = Provider.of<SpecialsProvider>(context);

    // Fetch requests if not already initialized
    if (!specialsProvider.isInitialized && !specialsProvider.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        specialsProvider.fetchRequests();
      });
    }

    // Requests for special services
    final specialRequests = specialsProvider.specials;
    final hasRequests = specialRequests.isNotEmpty;

    const Color themeHeaderColor = Color(0xFFF6F7F8);

    return Scaffold(
      backgroundColor: themeHeaderColor,
      body: SafeArea(
        child: Column(
          children: [
            ServiceHeader(
              backTitle: "Specials",
              title: "Special service",
              description:
                  "Need something special during your stay? Tell us what you’d like.",
              imagePath: AppImages.specialHeader,
              onBack: () {
                specialsProvider.resetInitialization();
                Navigator.of(context).pop();
              },
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Requests',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: "Fustat",
                              color: Colors.black,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF6F7F8),
                              shape: BoxShape.circle,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                CustomFilterDialog.show(context);
                              },
                              child: const CustomSvgIcon(
                                assetPath: AppSvgIcons.filterVertical,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () =>
                            specialsProvider.fetchRequests(forceRefresh: true),
                        color: Colors.transparent,
                        backgroundColor: Colors.transparent,
                        notificationPredicate: (notification) => true,
                        child: specialsProvider.isLoading
                            ? const SizedBox.shrink()
                            : hasRequests
                            ? SpecialRequestList(requests: specialRequests)
                            : SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.5,
                                  child: _buildNoRequestsState(),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: CustomButton(
                onPressed: () => _showAddSpecialRequest(context),
                label: 'Add new request',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSpecialRequest(BuildContext context) {
    Provider.of<SpecialsProvider>(context, listen: false).clearForm();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.9,
        child: _AddSpecialRequestModal(),
      ),
    );
  }

  Widget _buildNoRequestsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2F4),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD9EEFB), width: 2),
            ),
            child: const CustomSvgIcon(
              assetPath: AppSvgIcons.blueSpecial,
              height: 22,
              width: 22,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No requests available',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontFamily: "Fustat",
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddSpecialRequestModal extends StatelessWidget {
  const _AddSpecialRequestModal();

  @override
  Widget build(BuildContext context) {
    final specialsProvider = Provider.of<SpecialsProvider>(context);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),

      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Spacer(),
                const Text(
                  'Customized request',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: "Poppins",
                    color: Colors.black,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            //  const SizedBox(height: 16),
            const Divider(height: 1, thickness: 0.5, color: Colors.black26),
            const SizedBox(height: 16),

            Text(
              'Tell us what you need, and our team will take care of it.',
              style: TextStyle(
                color: Colors.black54,
                fontFamily: "Fustat",
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(
                      label: 'Title',
                      hintText: 'What do you need?',
                      onChanged: (value) => specialsProvider.updateTitle(value),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Description',
                      hintText: 'Provide more details...',
                      maxLines: 4,
                      onChanged: (value) =>
                          specialsProvider.updateDescription(value),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              onPressed: () {
                final title = specialsProvider.title.trim();
                final desc = specialsProvider.description.trim();
                if (desc.isEmpty) return;

                specialsProvider
                    .submitRequest(title: title, description: desc)
                    .then((_) {
                      if (context.mounted) {
                        Navigator.pop(context);
                        CustomFlushbar.showSuccess(
                          context,
                          title: 'Sent!',
                          message:
                              'Your special request has been submitted successfully.',
                        );
                      }
                    })
                    .catchError((e) {
                      if (context.mounted) {
                        CustomFlushbar.showError(
                          context,
                          title: 'Error',
                          message: e.toString().replaceFirst('Exception: ', ''),
                        );
                      }
                    });
              },
              label: 'Send request',
              isLoading: specialsProvider.isLoading,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
