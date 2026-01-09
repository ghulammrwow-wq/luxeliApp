import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../shared_widgets/custom_text_form_field.dart';
import '../../../shared_widgets/custom_intl_phone_field.dart';
import '../../../shared_widgets/custom_success_dialog.dart';
import '../../../shared_widgets/custom_error_dailog.dart';
import '../../../shared_widgets/custom_flushbar.dart';
import '../../../shared_widgets/custom_button.dart';

class Case2 extends StatefulWidget {
  const Case2({Key? key}) : super(key: key);

  @override
  State<Case2> createState() => _Case2State();
}

class _Case2State extends State<Case2> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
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
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Center(
                                      child: const Text(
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
                                        color: Color(0xffF6F3F2),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(10.0),
                                        child: SvgPicture.asset(
                                          'assets/icons/crossIcon.svg',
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
                            ),
                            Divider(),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 8,
                              ),
                              child: Column(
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
                                  const SizedBox(height: 40),
                                  CustomTextFormField(
                                    controller: _nameController,
                                    labelText: 'Full name',
                                    hintText: 'Enter your full name',
                                    textCapitalization:
                                        TextCapitalization.words,
                                  ),
                                  const SizedBox(height: 24),
                                  CustomIntlPhoneField(
                                    controller: _phoneController,
                                    labelText: 'Phone number',
                                    hintText: 'Enter phone number',
                                    initialCountryCode: 'MA',
                                    onChanged: (phone) {},
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    // Submit Button Area (Pinned to Bottom with Padding)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: Consumer<QRScannerProvider>(
                          builder: (context, provider, child) {
                            return CustomButton(
                              text: 'Submit Request',
                              isLoading: provider.isLoading,
                              onPressed: () async {
                                if (_nameController.text.isEmpty ||
                                    _phoneController.text.isEmpty) {
                                  CustomFlushbar.showError(
                                    context,
                                    title: 'Missing Info',
                                    message:
                                        'Please fill in all fields before submitting.',
                                  );
                                  return;
                                }

                                try {
                                  await provider.submitGuestRequest(
                                    _nameController.text,
                                    _phoneController.text,
                                  );
                                  if (context.mounted) {
                                    CustomSuccessDialog.show(
                                      context,
                                      onOkPressed: () {
                                        Navigator.pop(context); // Close dialog
                                        Navigator.pop(
                                          context,
                                        ); // Go back from Case2
                                      },
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    final rawError = e.toString();
                                    final errorMsg = rawError.toLowerCase();

                                    // Clean the message for display if we show raw error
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

                                    CustomErrorDialog.show(
                                      context,
                                      title: title,
                                      message: displayMsg,
                                    );
                                  }
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
