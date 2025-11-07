import 'package:flutter/material.dart';

class ServiceCard extends StatelessWidget {
  final String title;
  final String? description;
  final VoidCallback? onTap;

  const ServiceCard({
    super.key,
    required this.title,
    this.description,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: ListTile(
          title: Text(title),
          subtitle: description != null ? Text(description!) : null,
        ),
      ),
    );
  }
}

