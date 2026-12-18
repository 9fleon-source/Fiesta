import 'package:flutter/material.dart';

import '../utils/instagram_launcher.dart';

/// Top-center @by4k.app brand header that opens Instagram when tapped.
class By4kHeader extends StatelessWidget {
  const By4kHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 500;
    final logoSize = compact ? 26.0 : 34.0;

    return SafeArea(
      bottom: false,
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(
            top: compact ? 6 : 10,
            bottom: compact ? 4 : 8,
          ),
          child: Material(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(28),
            child: InkWell(
              onTap: openBy4kInstagram,
              borderRadius: BorderRadius.circular(28),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 11 : 14,
                  vertical: compact ? 4 : 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(compact ? 8 : 10),
                      child: Image.asset(
                        'assets/images/by4k_logo.jpg',
                        width: logoSize,
                        height: logoSize,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(width: compact ? 8 : 10),
                    Text(
                      '@by4k.app',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 13 : 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
