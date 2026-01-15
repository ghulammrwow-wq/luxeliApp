import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/features/get_started/providers/case2_ui_provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../shared_widgets/custom_text_form_field.dart';
import '../../../shared_widgets/custom_intl_phone_field.dart';
import '../../../shared_widgets/custom_success_dialog.dart';
import '../../../shared_widgets/custom_error_dailog.dart';
import '../../../shared_widgets/custom_flushbar.dart';
import '../../../shared_widgets/custom_button.dart';

class Case2 extends StatelessWidget {
  const Case2({super.key});

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<Case2UIProvider>(context, listen: false);
    final qrProvider = Provider.of<QRScannerProvider>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    _buildHeader(context),
                    const Divider(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleSection(),
                            const SizedBox(height: 40),
                            CustomTextFormField(
                              controller: uiProvider.nameController,
                              labelText: 'Full name',
                              hintText: 'Enter your full name',
                              textCapitalization: TextCapitalization.words,
                            ),
                            const SizedBox(height: 24),
                            CustomIntlPhoneField(
                              controller: uiProvider.phoneController,
                              labelText: 'Phone number',
                              hintText: 'Enter phone number',
                              initialCountryCode: 'MA',
                              onChanged: (phone) {},
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildSubmitButton(context, uiProvider, qrProvider),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Expanded(
            child: Center(
              child: Text(
                'Complete your details',
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 30,
              width: 30,
              decoration: BoxDecoration(
                color: const Color(0xffF6F3F2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: SvgPicture.asset(
                  'assets/appicons/crossIcon.svg',
                  colorFilter: const ColorFilter.mode(
                    Colors.black,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'We couldn\'t find your reservation',
          style: TextStyle(
            fontFamily: "Fustat",
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0xFF212121),
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Please fill in your information below so the hotel team can verify your booking and grant you access to the app.',
          style: TextStyle(
            fontFamily: "Fustat",
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(
    BuildContext context,
    Case2UIProvider uiProvider,
    QRScannerProvider qrProvider,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: SizedBox(
        width: double.infinity,
        child: CustomButton(
          text: 'Submit Request',
          isLoading: qrProvider.isLoading,
          onPressed: () => _handleSubmit(context, uiProvider, qrProvider),
        ),
      ),
    );
  }

  Future<void> _handleSubmit(
    BuildContext context,
    Case2UIProvider uiProvider,
    QRScannerProvider qrProvider,
  ) async {
    if (uiProvider.nameController.text.isEmpty ||
        uiProvider.phoneController.text.isEmpty) {
      CustomFlushbar.showError(
        context,
        title: 'Missing Info',
        message: 'Please fill in all fields before submitting.',
      );
      return;
    }

    try {
      await qrProvider.submitGuestRequest(
        uiProvider.nameController.text,
        uiProvider.phoneController.text,
      );
      if (context.mounted) {
        CustomSuccessDialog.show(
          context,
          onOkPressed: () {
            Navigator.pop(context); // Close dialog
            Navigator.pop(context); // Go back from Case2
          },
        );
      }
    } catch (e) {
      if (context.mounted) {
        _handleError(context, e);
      }
    }
  }

  void _handleError(BuildContext context, dynamic e) {
    final rawError = e.toString();
    final errorMsg = rawError.toLowerCase();
    String cleanedError = rawError
        .replaceAll('Exception: ', '')
        .replaceAll('Exception', '');

    bool isNetworkError =
        errorMsg.contains('network') ||
        errorMsg.contains('connection') ||
        errorMsg.contains('http') ||
        errorMsg.contains('socket');
    bool isAlreadySent =
        errorMsg.contains('already') ||
        errorMsg.contains('pending') ||
        errorMsg.contains('delivered') ||
        errorMsg.contains('exists') ||
        errorMsg.contains('submitted') ||
        errorMsg.contains('duplicate');

    String title = 'Request Failed';
    String displayMsg = cleanedError;

    if (isNetworkError) {
      displayMsg =
          'We couldn\'t process your request. Please check your internet connection and try again later.';
    } else if (isAlreadySent) {
      title = 'Request Status';
      displayMsg =
          'Your request has already been delivered! Our team is working on it and you\'ll be notified soon.';
    }

    CustomErrorDialog.show(context, title: title, message: displayMsg);
  }
}
