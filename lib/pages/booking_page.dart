import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/app_models.dart';
import '../models/event_data.dart';
import '../utils/formatters.dart';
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
  late TicketType selectedType;
  int quantity = 1;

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
    selectedType = availableTypes.first;
  }

  int get ticketPrice => selectedType.price;
  int get totalPrice => ticketPrice * quantity;
  int get maxSelectable => selectedType.available.clamp(1, 5);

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
          'Pilih Jenis Tiket',
          style: TextStyle(
            color: ivoryColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        ...availableTypes.map((tt) {
          final isSelected = tt.id == selectedType.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: tt.available <= 0
                  ? null
                  : () {
                      setState(() {
                        selectedType = tt;
                        if (quantity > maxSelectable) {
                          quantity = maxSelectable;
                        }
                      });
                    },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? goldColor : borderColor,
                    width: isSelected ? 1.4 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            tt.name,
                            style: const TextStyle(
                              color: ivoryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          tt.formattedPrice,
                          style: const TextStyle(
                            color: goldColor,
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
                    const SizedBox(height: 8),
                    Text(
                      tt.available > 0
                          ? 'Tersisa ${tt.available} dari ${tt.quota} tiket'
                          : 'Habis terjual',
                      style: TextStyle(
                        color: tt.available > 0 ? subtleTextColor : dangerColor,
                        fontSize: 12,
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(height: 14),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Jumlah tiket',
                            style: TextStyle(
                              color: ivoryColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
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
                                  onPressed: quantity > 1
                                      ? () => setState(() => quantity--)
                                      : null,
                                  icon: const Icon(Icons.remove, size: 18),
                                  color: ivoryColor,
                                  disabledColor: subtleTextColor,
                                ),
                                SizedBox(
                                  width: 32,
                                  child: Text(
                                    '$quantity',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: ivoryColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: quantity < maxSelectable
                                      ? () => setState(() => quantity++)
                                      : null,
                                  icon: const Icon(Icons.add, size: 18),
                                  color: goldColor,
                                  disabledColor: subtleTextColor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSummaryCard() {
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
          _summaryRow('Kategori tiket', selectedType.name),
          const SizedBox(height: 10),
          _summaryRow('Harga tiket', formatRupiah(ticketPrice)),
          const SizedBox(height: 10),
          _summaryRow('Jumlah', '$quantity tiket'),
          const SizedBox(height: 10),
          _summaryRow('Biaya layanan', 'Rp 0'),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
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
              onPressed: selectedType.available <= 0
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutPage(
                            event: widget.event,
                            ticketType: selectedType,
                            quantity: quantity,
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
        Text(
          label,
          style: const TextStyle(color: mutedTextColor, fontSize: 13.5),
        ),
        Text(
          value,
          style: const TextStyle(color: ivoryColor, fontSize: 13.5),
        ),
      ],
    );
  }
}
