import 'package:flutter/material.dart';

class HotelImagesGrid extends StatelessWidget {
  const HotelImagesGrid({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 218,
      width: double.infinity,
      child: Stack(
        children: [
          // Left edge images
          _buildLeftEdgeImage(
            top: -2,
            asset: 'assets/images/onboarding/onboarding1.png',
          ),
          _buildLeftEdgeImage(
            top: 85,
            asset: 'assets/images/onboarding/onboarding2.png',
          ),
          _buildLeftEdgeImage(
            top: 172,
            asset: 'assets/images/onboarding/onboarding3.png',
          ),

          // Right edge images
          _buildRightEdgeImage(
            top: -2,
            asset: 'assets/images/onboarding/onboarding4.png',
          ),
          _buildRightEdgeImage(
            top: 85,
            asset: 'assets/images/onboarding/onboarding5.png',
          ),
          _buildRightEdgeImage(
            top: 172,
            asset: 'assets/images/onboarding/onboarding1.png',
          ),

          // Top row images
          _buildTopImage(
            left: 67,
            width: 80,
            height: 50,
            asset: 'assets/images/onboarding/onboarding2.png',
          ),
          _buildTopImage(
            left: 156,
            width: 80,
            height: 87,
            asset: 'assets/images/onboarding/onboarding3.png',
          ),
          _buildTopImage(
            left: 245,
            width: 80,
            height: 50,
            asset: 'assets/images/onboarding/onboarding4.png',
          ),

          // Middle row images
          _buildMiddleImage(
            left: 67,
            top: 50,
            asset: 'assets/images/onboarding/onboarding5.png',
          ),
          _buildMiddleImage(
            left: 156,
            top: 87,
            asset: 'assets/images/onboarding/onboarding1.png',
          ),
          _buildMiddleImage(
            left: 245,
            top: 50,
            asset: 'assets/images/onboarding/onboarding2.png',
          ),

          // Bottom row images
          _buildMiddleImage(
            left: 67,
            top: 138,
            asset: 'assets/images/onboarding/onboarding3.png',
          ),
          _buildMiddleImage(
            left: 245,
            top: 138,
            asset: 'assets/images/onboarding/onboarding4.png',
          ),
        ],
      ),
    );
  }

  Widget _buildLeftEdgeImage({required double top, required String asset}) {
    return Positioned(
      left: -6,
      top: top,
      child: Container(
        width: 64,
        height: 79,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(8),
            bottomRight: Radius.circular(8),
          ),
          image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildRightEdgeImage({required double top, required String asset}) {
    return Positioned(
      right: 2,
      top: top,
      child: Container(
        width: 64,
        height: 79,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(8),
            bottomLeft: Radius.circular(8),
          ),
          image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildTopImage({
    required double left,
    required double width,
    required double height,
    required String asset,
  }) {
    return Positioned(
      left: left,
      top: -8,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(8),
            bottomRight: Radius.circular(8),
          ),
          image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildMiddleImage({
    required double left,
    required double top,
    required String asset,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
        ),
      ),
    );
  }
}
