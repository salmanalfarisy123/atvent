import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../models/app_models.dart';
import '../models/event_data.dart';
import '../services/app_repository.dart';
import '../utils/formatters.dart';
import 'auth_page.dart';
import 'user_dashboard_page.dart';

class PaymentPage extends StatefulWidget {
  final EventData event;
  final TicketType ticketType;
  final int quantity;
  final Map<TicketType, int>? selectedItems;
  final String buyerName;
  final String buyerEmail;
  final String buyerPhone;

  const PaymentPage({
    super.key,
    required this.event,
    required this.ticketType,
    required this.quantity,
    this.selectedItems,
    required this.buyerName,
    required this.buyerEmail,
    required this.buyerPhone,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  PlatformFile? selectedFile;
  late String orderCode;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    orderCode = 'EVT-${DateTime.now().millisecondsSinceEpoch}';
  }

  Map<TicketType, int> get itemsMap =>
      (widget.selectedItems != null && widget.selectedItems!.isNotEmpty)
          ? widget.selectedItems!
          : {widget.ticketType: widget.quantity};

  int get totalPrice => itemsMap.entries
      .fold<int>(0, (sum, e) => sum + (e.key.price * e.value));

  Future<void> pickPaymentProof() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      withData: true,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedFile = result.files.first;
      });
    }
  }

  void _copyOrderCode() {
    Clipboard.setData(ClipboardData(text: orderCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kode pesanan disalin.')),
    );
  }

  Future<void> submitPayment() async {
    final repo = AppRepository.instance;
    final hasAuth = Supabase.instance.client.auth.currentSession != null ||
        repo.demoRoleOverride != null;

    if (!hasAuth) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan masuk atau gunakan Mode Demo terlebih dahulu.'),
        ),
      );
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
      );
      return;
    }

    if (selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan upload bukti transfer terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    late OrderRecord submittedOrder;
    try {
      submittedOrder = await repo.submitBuyerOrder(
        orderCode: orderCode,
        event: widget.event,
        ticketType: widget.ticketType,
        quantity: widget.quantity,
        selectedItems: itemsMap,
        buyerName: widget.buyerName,
        buyerEmail: widget.buyerEmail,
        buyerPhone: widget.buyerPhone,
        proofFileName: selectedFile!.name,
        proofBytes: selectedFile!.bytes,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim pesanan: $e')),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      isSubmitting = false;
      orderCode = submittedOrder.orderCode;
    });

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderColor),
        ),
        title: const Text(
          'Bukti Pembayaran Terkirim',
          style: TextStyle(color: ivoryColor, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Pesanan ${submittedOrder.orderCode} berhasil dikirim dengan status Menunggu Verifikasi Admin. Setelah disetujui, e-ticket QR Code akan muncul di menu Tiket Saya.',
          style: const TextStyle(color: mutedTextColor, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Beranda'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const UserDashboardPage(initialTab: 1),
                ),
              );
            },
            child: const Text('Pantau Status'),
          ),
        ],
      ),
    );
  }

  Widget _stepIndicator() {
    return Row(
      children: [
        _stepItem('1', 'Tiket', false, completed: true),
        const Expanded(child: Divider()),
        _stepItem('2', 'Pemesan', false, completed: true),
        const Expanded(child: Divider()),
        _stepItem('3', 'Bayar', true),
      ],
    );
  }

  Widget _stepItem(
    String num,
    String label,
    bool active, {
    bool completed = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? goldColor
                : completed
                    ? goldColor.withValues(alpha: 0.2)
                    : surfaceColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: (active || completed) ? goldColor : borderColor,
            ),
          ),
          child: completed
              ? const Icon(Icons.check, size: 14, color: goldColor)
              : Text(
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

  Widget _infoRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: mutedTextColor, fontSize: 13.5),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: highlight ? goldColor : ivoryColor,
                fontSize: highlight ? 17 : 13.5,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 760;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Pembayaran'),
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
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _stepIndicator(),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: goldColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kode Pesanan',
                            style: TextStyle(
                              color: mutedTextColor,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            orderCode,
                            style: const TextStyle(
                              color: goldColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: _copyOrderCode,
                        icon: const Icon(Icons.copy, size: 15),
                        label: const Text('Salin'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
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
                        'Transfer Bank',
                        style: TextStyle(
                          color: ivoryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: borderColor),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'BANK MANDIRI (REKENING PLATFORM ATVENT)',
                              style: TextStyle(
                                color: goldColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              '1320-0099-8877-6',
                              style: TextStyle(
                                color: ivoryColor,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'a.n. PT ATVENT Tiket Indonesia',
                              style: TextStyle(
                                color: mutedTextColor,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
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
                        'Detail Pesanan',
                        style: TextStyle(
                          color: ivoryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _infoRow('Acara', widget.event.title),
                      _infoRow('Jenis tiket', widget.ticketType.name),
                      _infoRow('Pemesan', widget.buyerName),
                      _infoRow('Email', widget.buyerEmail),
                      _infoRow('WhatsApp', widget.buyerPhone),
                      _infoRow('Jumlah tiket', '${widget.quantity} tiket'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(),
                      ),
                      _infoRow(
                        'Total bayar',
                        formatRupiah(totalPrice),
                        highlight: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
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
                        'Bukti Transfer',
                        style: TextStyle(
                          color: ivoryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Unggah foto struk atau tangkapan layar transfer (JPG, PNG, PDF).',
                        style: TextStyle(color: mutedTextColor, fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: pickPaymentProof,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selectedFile != null
                                  ? goldColor
                                  : borderColor,
                            ),
                          ),
                          child: selectedFile == null
                              ? const Column(
                                  children: [
                                    Icon(
                                      Icons.upload_file_outlined,
                                      color: goldColor,
                                      size: 32,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Pilih file bukti pembayaran',
                                      style: TextStyle(
                                        color: ivoryColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Maksimal 1 file JPG, PNG, atau PDF',
                                      style: TextStyle(
                                        color: subtleTextColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    const Icon(
                                      Icons.insert_drive_file_outlined,
                                      color: goldColor,
                                      size: 28,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            selectedFile!.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: ivoryColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _formatFileSize(selectedFile!.size),
                                            style: const TextStyle(
                                              color: mutedTextColor,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Hapus file',
                                      onPressed: () {
                                        setState(() => selectedFile = null);
                                      },
                                      icon: const Icon(
                                        Icons.close,
                                        color: mutedTextColor,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : submitPayment,
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: backgroundColor,
                            ),
                          )
                        : const Text('Kirim Bukti Pembayaran'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
