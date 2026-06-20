import 'package:flutter/material.dart';
import '../app_info.dart';
import '../theme.dart';

class Watermark extends StatelessWidget {
  const Watermark({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? kPrimary.withOpacity(0.55);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_rounded, size: 12, color: c),
          const SizedBox(width: 6),
          Text(
            kWatermark,
            style: TextStyle(
              fontSize: 12,
              color: c,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
