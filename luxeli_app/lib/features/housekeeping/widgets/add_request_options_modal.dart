import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_icons.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/features/delivery/views/delivery_screen.dart';
import 'package:luxeli_app/features/housekeeping/widgets/request_option_card.dart';
import 'package:luxeli_app/features/housekeeping/widgets/cleaning_request_modal.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';

class AddRequestOptionsModal extends StatelessWidget {
  const AddRequestOptionsModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      alignment: Alignment.bottomCenter,
      insetPadding: const EdgeInsets.all(20),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Make the column take minimum space
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Spacer(),
                const Text(
                  'Add new request',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: "Fustat",
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF333333),
                  ),
                ),
                const Spacer(),
                CustomSvgIcon(
                  assetPath: AppSvgIcons.close,
                  color: Color(0xFF757575),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Tell us what kind of request you want to make.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                fontFamily: "Fustat",
                color: Color(0xFF757575),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: RequestOptionCard(
                    assetPath: AppSvgIcons
                        .cleaningBucketBlack, // Or Icons.shopping_bag_outlined
                    title: 'Custom cleaning',
                    onTap: () {
                      // Close the options modal then open the detailed cleaning request modal (bottom sheet)
                      Navigator.of(
                        context,
                      ).pop(); // Close the AddRequestOptionsModal
                      showDialog(
                        context: context,
                        builder: (context) => const CleaningRequestModal(),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: RequestOptionCard(
                    assetPath: AppSvgIcons.menuElement,
                    title: 'Items needed',
                    onTap: () {
                      Navigator.of(context).pop(); // Close the modal
                      // Open the ItemsNeededSheet dialog
                      showDialog(
                        context: context,
                        builder: (context) => const ItemsNeededSheet(
                          serviceTitle: 'Housekeeping',
                        ),
                      );
                    },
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
