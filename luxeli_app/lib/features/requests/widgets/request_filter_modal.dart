import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';
import '../providers/request_ui_provider.dart';
import 'request_filter_header.dart';
import 'request_filter_form.dart';

class RequestFilterModal extends StatelessWidget {
  const RequestFilterModal({super.key});

  static void show(BuildContext context) {
    final requestProvider = Provider.of<RequestProvider>(
      context,
      listen: false,
    );
    final uiProvider = Provider.of<RequestUIProvider>(context, listen: false);

    // Initialize UI state from current filter
    uiProvider.initialize(requestProvider.currentFilter);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<RequestProvider>().closeFilterModal();
      },
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: GestureDetector(
          onTap: () {},
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RequestFilterHeader(),
                  SizedBox(height: 20),
                  RequestFilterForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
