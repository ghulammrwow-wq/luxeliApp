import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/app_state_model.dart';
import '../widgets/scanner_frame.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({Key? key}) : super(key: key);

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _hasStartedScanning = false;

  @override
  Widget build(BuildContext context) {
    // Start scanning when the screen is first displayed
    if (!_hasStartedScanning) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<AppProvider>().startScanning();
      });
      _hasStartedScanning = true;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer<AppProvider>(
          builder: (context, appProvider, child) {
            // Check if we should navigate to home directly after scanning
            if (appProvider.currentScreen == AppScreen.home) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.of(context).pushReplacementNamed('/home');
              });
            }
            // Check if we should navigate to confirmation (in case we want to keep that option)
            else if (appProvider.currentScreen == AppScreen.confirmation) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.of(context).pushReplacementNamed('/confirmation');
              });
            }

            return Stack(
              children: [
                // Camera view (mock)
                _buildCameraView(),

                // Top bar
                _buildTopBar(context),

                // Scanner frame with corners
                Center(child: ScannerFrame()),

                // Bottom section
                _buildBottomSection(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCameraView() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
      child: Center(
        child: Text(
          'Camera View',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: Color(0xFFE2E2E2), width: 1),
          ),
        ),
        child: Column(
          children: [
            // Notch indicator
            Container(
              height: 15,
              child: Center(
                child: Container(
                  width: 50,
                  height: 10.4,
                  decoration: BoxDecoration(
                    color: Color(0xFF545454),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10.4),
                      topRight: Radius.circular(10.4),
                    ),
                  ),
                ),
              ),
            ),

            // White rounded top
            Container(
              height: 14.56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
            ),

            // Header with title and close button
            Container(
              height: 45.76,
              padding: EdgeInsets.symmetric(horizontal: 24.96),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      'Scan',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 9.12,
                    child: GestureDetector(
                      onTap: () {
                        context.read<AppProvider>().closeModal();
                      },
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(0xFFFBFAFA),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Color(0xFFF6F3F2),
                            width: 0.636,
                          ),
                        ),
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE7E7E7), width: 1)),
        ),
        padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Please stand in a place with a clear light source.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Color(0xFF212121).withOpacity(0.6),
              ),
            ),
            SizedBox(height: 16),
            Container(
              width: 139.36,
              height: 5.2,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(104),
              ),
            ),
          ],
        ),
      ),
    );
  }
}