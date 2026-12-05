import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../constants/app_colors.dart';
import '../models/app_models.dart';
import '../services/app_repository.dart';
import '../services/ticket_pdf_service.dart';
import '../utils/formatters.dart';

class UserDashboardPage extends StatefulWidget {
  final int initialTab;

  const UserDashboardPage({super.key, this.initialTab = 0});

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.paid:
        return successColor;
      case OrderStatus.rejected:
      case OrderStatus.cancelled:
      case OrderStatus.expired:
        return dangerColor;
      default:
        return goldColor;
    }
  }

  String _statusDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingPayment:
        return 'Segera selesaikan transfer dan unggah bukti pembayaran.';
      case OrderStatus.waitingVerification:
        return 'Bukti transfer sedang diperiksa oleh Admin ATVENT.';
      case OrderStatus.paid:
        return 'Pembayaran terverifikasi. E-ticket QR tersedia di tab Tiket Saya.';
      case OrderStatus.rejected:
        return 'Pembayaran ditolak. Silakan hubungi admin atau buat pesanan ulang.';
      case OrderStatus.cancelled:
        return 'Pesanan dibatalkan.';
      case OrderStatus.expired:
        return 'Batas waktu pembayaran telah berakhir.';
    }
  }

  void _openQrTicketDialog(DigitalTicket ticket) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderColor),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ATVENT OFFICIAL E-TICKET',
                          style: TextStyle(
                            color: goldColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Tiket Masuk Resmi',
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      icon: const Icon(
                        Icons.close,
                        color: mutedTextColor,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  ticket.eventTitle,
                  style: const TextStyle(
                    color: ivoryColor,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${ticket.eventDate} • ${ticket.eventLocation}',
                  style: const TextStyle(
                    color: mutedTextColor,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ivoryColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: QrImageView(
                      data: ticket.qrPayload,
                      version: QrVersions.auto,
                      size: 180,
                      backgroundColor: ivoryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  ticket.ticketCode,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: goldColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'KETERANGAN PEMILIK & TIKET',
                        style: TextStyle(
                          color: goldColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ticketMetaRow('Pemilik Tiket', ticket.holderName),
                      const SizedBox(height: 6),
                      if (ticket.holderEmail.isNotEmpty) ...[
                        _ticketMetaRow('Email', ticket.holderEmail),
                        const SizedBox(height: 6),
                      ],
                      _ticketMetaRow('Jenis Tiket', ticket.ticketTypeName),
                      const SizedBox(height: 6),
                      _ticketMetaRow('Kode Unik', ticket.ticketCode),
                      const SizedBox(height: 6),
                      _ticketMetaRow(
                        'Status',
                        ticket.isCheckedIn
                            ? 'Sudah Check-In'
                            : 'Aktif / Siap Digunakan',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ATURAN TIKET',
                        style: TextStyle(
                          color: goldColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(
                        TicketPdfService.officialTicketRules.length,
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Text(
                            '${i + 1}. ${TicketPdfService.officialTicketRules[i]}',
                            style: const TextStyle(
                              color: mutedTextColor,
                              fontSize: 11.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            TicketPdfService.shareTicketPdf(ticket),
                        icon: const Icon(Icons.download_outlined, size: 17),
                        label: const Text('Unduh PDF'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => TicketPdfService.printTicket(ticket),
                        icon: const Icon(Icons.print_outlined, size: 17),
                        label: const Text('Cetak Tiket'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ticketMetaRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: mutedTextColor, fontSize: 12.5),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: ivoryColor,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(String title, int value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: goldColor, size: 20),
            const SizedBox(height: 12),
            Text(
              value.toString(),
              style: const TextStyle(
                color: ivoryColor,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(
                color: mutedTextColor,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String label, int index, int count) {
    final active = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? goldColor : surfaceColor,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: active ? goldColor : borderColor),
          ),
          child: Text(
            '$label ($count)',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? backgroundColor : mutedTextColor,
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _ticketCard(DigitalTicket ticket) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: goldColor.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ticket.ticketCode,
                style: const TextStyle(
                  color: goldColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: (ticket.isCheckedIn ? mutedTextColor : successColor)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  ticket.isCheckedIn ? 'Sudah Check-In' : 'Aktif',
                  style: TextStyle(
                    color: ticket.isCheckedIn ? mutedTextColor : successColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ticket.eventTitle,
            style: const TextStyle(
              color: ivoryColor,
              fontSize: 16.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${ticket.eventDate} • ${ticket.eventLocation}',
            style: const TextStyle(color: mutedTextColor, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${ticket.ticketTypeName} • Pemegang: ${ticket.holderName}',
            style: const TextStyle(color: subtleTextColor, fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openQrTicketDialog(ticket),
                  icon: const Icon(Icons.qr_code_2, size: 18),
                  label: const Text('Lihat E-Ticket & QR'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => TicketPdfService.printTicket(ticket),
                icon: const Icon(Icons.print_outlined, size: 17),
                label: const Text('Cetak PDF'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _orderCard(OrderRecord order) {
    final badgeColor = _statusColor(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.orderCode,
                  style: const TextStyle(
                    color: ivoryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.45)),
                ),
                child: Text(
                  order.status.label,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${order.eventTitle} — ${order.quantity}x ${order.ticketTypeName}',
            style: const TextStyle(
              color: ivoryColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatRupiah(order.totalAmount),
            style: const TextStyle(
              color: goldColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _statusDescription(order.status),
            style: const TextStyle(color: mutedTextColor, fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppRepository.instance;

    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final orders = repo.buyerOrders;
        final tickets = repo.buyerTickets;
        final pendingOrders = orders
            .where(
              (o) =>
                  o.status == OrderStatus.pendingPayment ||
                  o.status == OrderStatus.waitingVerification,
            )
            .length;

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            title: const Text('Dashboard Pembeli'),
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: () => repo.initializeForSession(forceRefresh: true),
                icon: const Icon(Icons.refresh),
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Aktivitas',
                      style: TextStyle(
                        color: ivoryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _summaryCard(
                          'Tiket Aktif',
                          tickets.length,
                          Icons.qr_code_2,
                        ),
                        const SizedBox(width: 12),
                        _summaryCard(
                          'Total Pesanan',
                          orders.length,
                          Icons.receipt_long_outlined,
                        ),
                        const SizedBox(width: 12),
                        _summaryCard(
                          'Menunggu',
                          pendingOrders,
                          Icons.schedule_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        _tabButton('Tiket Saya', 0, tickets.length),
                        const SizedBox(width: 10),
                        _tabButton('Riwayat & Status', 1, orders.length),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (_selectedTab == 0) ...[
                      if (tickets.isEmpty)
                        _emptyBox(
                          Icons.qr_code_2,
                          'Belum ada tiket digital.',
                          'E-ticket dengan QR Code muncul otomatis setelah pembayaran diverifikasi Admin.',
                        )
                      else
                        ...tickets.map(_ticketCard),
                    ] else ...[
                      if (orders.isEmpty)
                        _emptyBox(
                          Icons.receipt_long_outlined,
                          'Belum ada riwayat pesanan.',
                          'Pesanan tiket yang kamu buat akan tampil di sini.',
                        )
                      else
                        ...orders.map(_orderCard),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _emptyBox(IconData icon, String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(icon, color: mutedTextColor, size: 34),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: ivoryColor,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: mutedTextColor, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
