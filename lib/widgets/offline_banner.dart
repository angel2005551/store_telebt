// lib/widgets/offline_banner.dart

import 'package:flutter/material.dart';
import '../utils/formatters.dart';

class OfflineBanner extends StatelessWidget {
  final bool isOffline;
  final bool isStale;
  final DateTime? lastUpdated;
  final VoidCallback? onRetry;

  const OfflineBanner({
    super.key,
    required this.isOffline,
    required this.isStale,
    this.lastUpdated,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (!isOffline && !isStale) return const SizedBox.shrink();

    final timeStr =
        lastUpdated != null ? AppFormatters.formatTime(lastUpdated!) : null;

    final message = isOffline
        ? 'لا يوجد اتصال بالإنترنت. يتم عرض آخر قائمة محفوظة وهي غير محدّثة${timeStr != null ? ' (آخر تحديث: $timeStr)' : ''}.'
        : 'تعذّر التحديث من الخادم. البيانات المعروضة قد لا تكون محدّثة${timeStr != null ? ' (الساعة $timeStr)' : ''}.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isOffline ? const Color(0xFFFFF3E0) : const Color(0xFFFFF8E1),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFFFE0B2)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
            size: 18,
            color: const Color(0xFFE65100),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF5D4037),
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFE65100),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'تحديث',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
