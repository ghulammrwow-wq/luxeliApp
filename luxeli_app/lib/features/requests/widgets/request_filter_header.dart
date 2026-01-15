import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';

class RequestFilterHeader extends StatelessWidget {
  const RequestFilterHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Filter',
          style: TextStyle(
            fontFamily: 'Fustat',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        GestureDetector(
          onTap: () {
            context.read<RequestProvider>().closeFilterModal();
          },
          child: const Icon(Icons.close, size: 24, color: Colors.black),
        ),
      ],
    );
  }
}
