import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/features/profile/data/profile_repository.dart';
import 'package:ecommerce_app_1/features/profile/data/models/order_model.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

final myOrdersProvider = FutureProvider<List<OrderModel>>((ref) {
  return ref.read(profileRepositoryProvider).fetchMyOrders();
});

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ordersAsync = ref.watch(myOrdersProvider);
    const primaryGreen = Color(0xFF2D7D46);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(l10n.myOrders, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: primaryGreen)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text(e.toString(), textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(myOrdersProvider),
                style: ElevatedButton.styleFrom(backgroundColor: primaryGreen),
                child: Text(l10n.retry, style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
        data: (orders) => orders.isEmpty
            ? _buildEmptyState(context, l10n)
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: orders.length,
                itemBuilder: (context, i) => _buildOrderCard(context, orders[i], l10n),
              ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2D7D46).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 80,
                color: const Color(0xFF2D7D46),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Orders Yet',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You haven\'t placed any orders yet. Start shopping to get fresh, organic produce delivered to your door.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey.shade600,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D7D46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text(
                  'CONTINUE SHOPPING',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.8,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order, AppLocalizations l10n) {
    const primaryGreen = Color(0xFF2D7D46);
    final statusColor = switch (order.orderStatus) {
      'delivered' => Colors.green,
      'active' => Colors.blue,
      'assigned' => Colors.orange,
      _ => Colors.grey,
    };

    final statusLabel = switch (order.orderStatus) {
      'delivered' => l10n.delivered,
      'active' => l10n.active,
      'assigned' => l10n.assigned,
      _ => l10n.pending,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${l10n.order} #${order.shortId}', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Text(statusLabel, style: GoogleFonts.plusJakartaSans(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ],
          ),
          Divider(height: 30, thickness: 1, color: Colors.grey.shade100),
          Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(color: const Color(0xFF2D7D46).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.agriculture_rounded, color: primaryGreen, size: 28),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${order.cart.length} ${l10n.items}', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text(order.formattedDate, style: GoogleFonts.plusJakartaSans(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${order.totalPrice.toStringAsFixed(0)} ETB', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, color: primaryGreen, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
