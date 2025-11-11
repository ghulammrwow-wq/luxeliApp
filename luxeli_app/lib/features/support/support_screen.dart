import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pixel-focused stateless Support screen that matches the provided screenshot.
/// Class name must be `SupportScreen` as requested.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  // --- tweakable constants for pixel nudges ---
  static const double horizontalPadding = 22.0;
  static const double sheetRadius = 28.0;
  static const Color sheetBorder = Color(0xFFF0F1F3);
  static const Color iconBg = Color(0xFFF6F7F8);
  static const Color labelGray = Color(0xFF6B6F73);
  static const double cardHeight = 64.0;
  static const Color navyOverlay = Color.fromRGBO(
    6,
    51,
    106,
    0.25,
  ); // small tint over background
  // -------------------------------------------

  void _copyAndShow(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
      ),
    );
  }

  Widget _infoRow(BuildContext ctx, IconData icon, String text) {
    return SizedBox(
      height: cardHeight,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: const Color(0xFF4C5054)),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          TextButton(
            onPressed: () => _copyAndShow(ctx, text),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF9EA6B2),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: const Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Copy',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    return Scaffold(
      body: Stack(
        children: [
          // Background - using a solid color instead of an image since we don't have the specific asset
          Positioned.fill(
            child: Container(
              color:
                  Colors.blueGrey[900], // Using a dark blue-grey as background
            ),
          ),

          // Dim + navy tint overlay to match screenshot mood
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.28)),
          ),
          Positioned.fill(child: Container(color: navyOverlay)),

          // Blur everything under the modal
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.transparent),
            ),
          ),

          // Modal sheet centered near bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(
                left: horizontalPadding,
                right: horizontalPadding,
                bottom:
                    22 +
                    bottomPadding, // match screenshot spacing above home indicator
              ),
              child: Container(
                // approximate width and height from screenshot
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(sheetRadius),
                  border: Border.all(color: sheetBorder),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromARGB(25, 0, 0, 0),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title + close button row
                    Row(
                      children: [
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Support',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),

                        // Small circular close button on the right
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F7F8),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: Color(0xFF8A9096),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // First info card
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFF1F2F3)),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Builder(
                        builder: (ctx) =>
                            _infoRow(ctx, Icons.phone, '+212/56486234'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Second info card
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFF1F2F3)),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Builder(
                        builder: (ctx) => _infoRow(
                          ctx,
                          Icons.email_outlined,
                          'Hotel@gmail.com',
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),

          // Home indicator at the very bottom center
          Positioned(
            bottom: 8 + bottomPadding,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 140,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
