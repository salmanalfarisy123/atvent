import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../models/app_models.dart';
import '../models/event_data.dart';
import '../services/app_repository.dart';
import '../utils/formatters.dart';
import 'auth_page.dart';
import 'checkout_page.dart';

class BookingPage extends StatefulWidget {
  final EventData event;

  const BookingPage({
    super.key,
    required this.event,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late List<TicketType> availableTypes;
  final Map<String, int> quantities = {};

  @override
  void initState() {
    super.initState();
    availableTypes = widget.event.ticketTypes.isNotEmpty
        ? widget.event.ticketTypes
        : [
            TicketType(
              id: 'default-${widget.event.id}',
              eventId: widget.event.id,
              name: 'General Admission',
              description: 'Tiket masuk reguler untuk ${widget.event.title}.',
              price: widget.event.numericPrice,
              quota: 100,
            ),
          ];
    for (final tt in availableTypes) {
      quantities[tt.id] = 0;
    }
  }

  int get totalTickets =>
      quantities.values.fold<int>(0, (sum, q) => sum + q);

  int get totalPrice {
    var sum = 0;
    for (final tt in availableTypes) {
      sum += tt.price * (quantities[tt.id] ?? 0);
    }
    return sum;
  }

  Map<TicketType, int> get selectedItems {
    final map = <TicketType, int>{};
    for (final tt in availableTypes) {
      final q = quantities[tt.id] ?? 0;
      if (q > 0) map[tt] = q;
    }
    return map;
  }

  Color _tierColor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('vip') || lower.contains('gold')) {
      return goldColor;
    }
    if (lower.contains('early')) {
      return successColor;
    }
    if (lower.contains('festival') || lower.contains('standing')) {
      return const Color(0xFF9FB2C9);
    }
    return ivoryColor;
  }

  Widget _stepIndicator() {
    return Row(
      children: [
        _stepItem('1', 'Tiket', true),
        const Expanded(child: Divider()),
        _stepItem('2', 'Pemesan', false),
        const Expanded(child: Divider()),
        _stepItem('3', 'Bayar', false),
      ],
    );
  }

  Widget _stepItem(String num, String label, bool active) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? goldColor : surfaceColor,
            shape: BoxShape.circle,
            border: Border.all(color: active ? goldColor : borderColor),
          ),
          child: Text(
            num,
            style: TextStyle(
              color: active ? backgroundColor : mutedTextColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            color: active ? ivoryColor : mutedTextColor,
            fontSize: 13,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 760;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Pilih Tiket'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 16 : 32,
          vertical: 24,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _stepIndicator(),
                const SizedBox(height: 24),
                if (isCompact) ...[
                  _buildLeftSection(),
                  const SizedBox(height: 16),
                  _buildSummaryCard(),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildLeftSection()),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: _buildSummaryCard()),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeftSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Text(
                      widget.event.dayNumber,
                      style: const TextStyle(
                        color: ivoryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      widget.event.monthShort,
                      style: const TextStyle(
                        color: goldColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.event.category,
                      style: const TextStyle(
                        color: goldColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.event.title,
                      style: const TextStyle(
                        color: ivoryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.event.location,
                      style: const TextStyle(
                        color: mutedTextColor,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Pilih Jenis & Jumlah Tiket',
          style: TextStyle(
            color: ivoryColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Kamu bisa memilih lebih dari satu jenis tiket sekaligus.',
          style: TextStyle(color: mutedTextColor, fontSize: 12.5),
        ),
        const SizedBox(height: 12),
        ...availableTypes.map((tt) {
          final qty = quantities[tt.id] ?? 0;
          final isSelected = qty > 0;
          final tierColor = _tierColor(tt.name);
          final isVip = tt.name.toLowerCase().contains('vip') ||
              tt.name.toLowerCase().contains('gold');
          final maxQty = tt.available.clamp(0, 5);

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isVip
                  ? goldColor.withValues(alpha: isSelected ? 0.16 : 0.08)
                  : surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? tierColor
                    : isVip
                        ? goldColor.withValues(alpha: 0.45)
                        : borderColor,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: tierColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              tt.name,
                              style: TextStyle(
                                color: isVip ? goldColor : ivoryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      tt.formattedPrice,
                      style: TextStyle(
                        color: tierColor,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                if (tt.description.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    tt.description,
                    style: const TextStyle(
                      color: mutedTextColor,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tt.available > 0
                          ? 'Tersisa ${tt.available} dari ${tt.quota} tiket'
                          : 'Habis terjual',
                      style: TextStyle(
                        color: tt.available > 0 ? subtleTextColor : dangerColor,
                        fontSize: 12,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: qty > 0
                                ? () => setState(() => quantities[tt.id] = qty - 1)
                                : null,
                            icon: const Icon(Icons.remove, size: 18),
                            color: ivoryColor,
                            disabledColor: subtleTextColor,
                          ),
                          SizedBox(
                            width: 30,
                            child: Text(
                              '$qty',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: qty > 0 ? tierColor : mutedTextColor,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: qty < maxQty
                                ? () => setState(() => quantities[tt.id] = qty + 1)
                                : null,
                            icon: const Icon(Icons.add, size: 18),
                            color: tierColor,
                            disabledColor: subtleTextColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSummaryCard() {
    final items = selectedItems;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Pesanan',
            style: TextStyle(
              color: ivoryColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Text(
              'Belum ada tiket dipilih (jumlah masih 0).',
              style: TextStyle(color: mutedTextColor, fontSize: 13),
            )
          else
            ...items.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _summaryRow(
                  '${entry.value}x ${entry.key.name}',
                  formatRupiah(entry.key.price * entry.value),
                ),
              ),
            ),
          const SizedBox(height: 6),
          _summaryRow('Biaya layanan', 'Rp 0'),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total ($totalTickets tiket)',
                style: const TextStyle(
                  color: ivoryColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                formatRupiah(totalPrice),
                style: const TextStyle(
                  color: goldColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: totalTickets <= 0
                  ? null
                  : () {
                      final isLoggedIn =
                          Supabase.instance.client.auth.currentSession !=
                              null ||
                          AppRepository.instance.demoRoleOverride != null;
                      if (!isLoggedIn) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Silakan masuk terlebih dahulu untuk membeli tiket.',
                            ),
                          ),
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AuthPage(),
                          ),
                        );
                        return;
                      }

                      final firstEntry = items.entries.first;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutPage(
                            event: widget.event,
                            ticketType: firstEntry.key,
                            quantity: firstEntry.value,
                            selectedItems: items,
                          ),
                        ),
                      );
                    },
              child: const Text('Lanjut ke Data Pemesan'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: mutedTextColor, fontSize: 13.5),
          ),
        ),
        Text(
          value,
          style: const TextStyle(color: ivoryColor, fontSize: 13.5),
        ),
      ],
    );
  }
}
