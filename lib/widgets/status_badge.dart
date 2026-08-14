import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../constants/app_theme.dart';
import '../models/delivery_order.dart';

Color statusColour(DeliveryStatus status) => switch (status) {
      DeliveryStatus.confirmed => AppTheme.pending,
      DeliveryStatus.outForDelivery => AppTheme.inTransit,
      DeliveryStatus.delivered => AppTheme.success,
    };

IconData statusIcon(DeliveryStatus status) => switch (status) {
      DeliveryStatus.confirmed => Icons.check_circle_outline,
      DeliveryStatus.outForDelivery => Icons.local_shipping_outlined,
      DeliveryStatus.delivered => Icons.done_all,
    };

String statusKey(DeliveryStatus status) => switch (status) {
      DeliveryStatus.confirmed => 'status_confirmed',
      DeliveryStatus.outForDelivery => 'status_out',
      DeliveryStatus.delivered => 'status_delivered',
    };

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, required this.strings});

  final DeliveryStatus status;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colour = statusColour(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colour.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colour.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: 14, color: colour),
          const SizedBox(width: 6),
          Text(
            strings(statusKey(status)),
            style: TextStyle(
              color: colour,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
