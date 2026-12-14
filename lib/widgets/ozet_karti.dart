
import 'package:flutter/material.dart';

class OzetKarti extends StatelessWidget {
  final String baslik;
  final String sayi;
  final IconData ikon;
  final Color renk;

  const OzetKarti({
    super.key,
    required this.baslik,
    required this.sayi,
    required this.ikon,
    required this.renk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 10,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,

        children: [
          Icon(
            ikon,
            color: renk,
            size: 23,
          ),

          const SizedBox(height: 4),

          Text(
            sayi,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: renk,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            baslik,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
