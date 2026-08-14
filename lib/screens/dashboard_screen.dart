import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_strings.dart';
import '../models/delivery_order.dart';
import '../state/app_state.dart';
import '../widgets/order_card.dart';
import 'order_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppStrings>();
    final state = context.watch<AppState>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(strings('my_deliveries')),
          actions: [
            IconButton(
              tooltip: strings.locale == 'en' ? 'हिन्दी' : 'English',
              onPressed: () => context.read<AppStrings>().toggle(),
              icon: const Icon(Icons.translate),
            ),
            IconButton(
              tooltip: strings('sign_out'),
              onPressed: () => context.read<AppState>().signOut(),
              icon: const Icon(Icons.logout),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: '${strings('pending')} (${state.pendingCount})'),
              Tab(text: '${strings('delivered')} (${state.deliveredCount})'),
            ],
          ),
        ),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _OrderList(
                    orders: state.pending,
                    strings: strings,
                    emptyTitle: strings('no_pending'),
                    emptySubtitle: strings('no_pending_sub'),
                  ),
                  _OrderList(
                    orders: state.delivered,
                    strings: strings,
                    emptyTitle: strings('no_delivered'),
                    emptySubtitle: strings('no_delivered_sub'),
                  ),
                ],
              ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({
    required this.orders,
    required this.strings,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  final List<DeliveryOrder> orders;
  final AppStrings strings;
  final String emptyTitle;
  final String emptySubtitle;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      final theme = Theme.of(context);
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 14),
              Text(emptyTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => OrderCard(
        order: orders[i],
        strings: strings,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(order: orders[i]),
          ),
        ),
      ),
    );
  }
}
