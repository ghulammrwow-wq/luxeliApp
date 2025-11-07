import 'package:flutter/material.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';
import 'package:luxeli_app/features/requests/widgets/request_app_bar.dart';
import 'package:luxeli_app/features/requests/widgets/request_empty_state.dart';
import 'package:luxeli_app/features/requests/widgets/request_filter_modal.dart';
import 'package:luxeli_app/features/requests/widgets/request_list.dart';
import 'package:luxeli_app/features/requests/widgets/request_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';

class RequestScreen extends StatelessWidget {
  const RequestScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1F2A44),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // App Bar
                RequestAppBar(),
                
                // Main Content
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      child: Consumer<RequestProvider>(
                        builder: (context, provider, child) {
                          if (!provider.hasRequests) {
                            return RequestEmptyState();
                          }
                          return RequestList();
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom Navigation
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: RequestBottomNavBar(),
          ),
          
          // Filter Modal
          Consumer<RequestProvider>(
            builder: (context, provider, child) {
              if (provider.showFilterModal) {
                return RequestFilterModal();
              }
              return SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}