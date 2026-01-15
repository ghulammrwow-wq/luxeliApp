import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import '../providers/profile_provider.dart';

class ProfileDivider extends StatelessWidget {
  const ProfileDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(
      indent: 24,
      endIndent: 24,
      height: 1,
      thickness: 0.5,
      color: Color(0xFFF0F0F0),
    );
  }
}

class ProfileListItem extends StatelessWidget {
  final String icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  const ProfileListItem({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 15.0),
        child: Row(
          children: [
            CustomSvgIcon(
              assetPath: icon,
              width: 20,
              height: 20,
              color: const Color(0xFF222222),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF222222),
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Fustat',
                ),
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF9EA3A8),
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Fustat',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ProfileLanguageItem extends StatelessWidget {
  final String icon;
  final String title;
  final String selectedValue;
  final ValueChanged<String?>? onChanged;

  const ProfileLanguageItem({
    super.key,
    required this.icon,
    required this.title,
    required this.selectedValue,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 6),
      child: Row(
        children: [
          CustomSvgIcon(
            assetPath: icon,
            width: 20,
            height: 20,
            color: const Color(0xFF222222),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF222222),
                fontWeight: FontWeight.w600,
                fontFamily: 'Fustat',
              ),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedValue,
              icon: const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF9EA3A8),
                  size: 20,
                ),
              ),
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF9EA3A8),
                fontWeight: FontWeight.w400,
                fontFamily: 'Fustat',
              ),
              onChanged: onChanged,
              items: <String>['English', 'Spanish', 'French', 'German']
                  .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  })
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileNotificationItem extends StatelessWidget {
  final String icon;
  final String title;

  const ProfileNotificationItem({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        children: [
          CustomSvgIcon(
            assetPath: icon,
            width: 20,
            height: 20,
            color: const Color(0xFF222222),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF222222),
                fontWeight: FontWeight.w600,
                fontFamily: 'Fustat',
              ),
            ),
          ),
          Builder(
            builder: (context) {
              final provider = Provider.of<ProfileProvider>(context);
              return Transform.scale(
                scale: 0.8,
                origin: const Offset(20, 0),
                child: Switch(
                  value: provider.notificationsEnabled,
                  onChanged: (newValue) {
                    provider.toggleNotifications(newValue);
                  },
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF66BB6A),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFFE0E0E0),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
