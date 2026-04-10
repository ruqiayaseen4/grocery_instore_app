import 'package:flutter/material.dart';

class ExpiryStatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final String subtitle;

  const ExpiryStatCard({
    super.key,
    required this.title,
    required this.count,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, color: color, size: 12),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            count.toString(),
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color),
          ),
          Text(subtitle, style: TextStyle(color: color.withOpacity(0.8), fontSize: 13)),
        ],
      ),
    );
  }
}