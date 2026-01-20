import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/laundry/providers/laundry_ui_provider.dart';

class LaundryUnitCounter extends StatelessWidget {
  const LaundryUnitCounter({super.key});

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<LaundryUIProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         const Divider(
      color: Colors.black12,
      thickness: 0.5,
    ),
    const SizedBox(height: 12),
        const Text(
          'Number of Units',
          style: TextStyle(
            fontWeight: FontWeight.w600,
             fontSize: 16,
             fontFamily: 'Fustat',
             color: Colors.black,
             ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF21212114)!.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEAEAEA)),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Text('Units', 
                style: TextStyle(
                  color: Colors.black,
                  fontFamily: 'Fustat',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                )),
              ),
              const Spacer(),
                GestureDetector(
                   onTap: () => uiProvider.decrementUnits(),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF21212114)!.withOpacity(0.08),
                  ),
                  child:  Icon(Icons.remove),
                ),
              ),
          SizedBox(width: 8),
              Text(
                uiProvider.units.toString().padLeft(2, '0'),
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: Color(0xFF000000),
                ),
              ),  
                        SizedBox(width: 8),

              GestureDetector(
                onTap: () => uiProvider.incrementUnits(),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:AppColors.darkBlue,
                  ),
                  child: Icon(Icons.add, size: 20, color: Colors.white),
                ),
              ),
            
                         SizedBox(width: 8),

              
            ],
          ),
        ),
      ],
    );
  }
}
