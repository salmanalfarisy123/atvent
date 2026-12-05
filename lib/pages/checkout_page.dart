import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../models/app_models.dart';
import '../models/event_data.dart';
import '../services/app_repository.dart';
import '../utils/formatters.dart';
import 'payment_page.dart';

class CheckoutPage extends StatefulWidget {
  final EventData event;
  final TicketType ticketType;
  final int quantity;

  const CheckoutPage({
    super.key,
    required this.event,
    required this.ticketType,
    required this.quantity,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    final repoProfile = AppRepository.instance.currentUserProfile;
    final user = Supabase.instance.client.auth.currentUser;
    final fullName = repoProfile?.fullName ??
        user?.userMetadata?['full_name']?.toString() ??
        '';
    final email = repoProfile?.email ?? user?.email ?? '';
    final phone = repoProfile?.phone ?? '';

    nameController = TextEditingController(text: fullName);
    emailController = TextEditingController(text: email);
    phoneController = TextEditingController(text: phone);
  }

  int get ticketPrice => widget.ticketType.price;
  int get totalPrice => ticketPrice * widget.quantity;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void submitCheckout() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentPage(
            event: widget.event,
            ticketType: widget.ticketType,
            quantity: widget.quantity,
            buyerName: nameController.text.trim(),
            buyerEmail: emailController.text.trim(),
            buyerPhone: phoneController.text.trim(),
          ),
        ),
      );
    }
  }

  Widget _stepIndicator() {
    return Row(
      children: [
        _stepItem('1', 'Tiket', false, completed: true),
        const Expanded(child: Divider()),
        _stepItem('2', 'Pemesan', true),
        const Expanded(child: Divider()),
        _stepItem('3', 'Bayar', false),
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

  Widget _buildInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: ivoryColor,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: ivoryColor),
          decoration: InputDecoration(
            hintText: hint,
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
        title: const Text('Data Pemesan'),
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
                  _buildFormCard(),
                  const SizedBox(height: 16),
                  _buildSummaryCard(),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildFormCard()),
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

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Pemesan',
              style: TextStyle(
                color: ivoryColor,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'E-tiket dan konfirmasi pesanan akan dikirim ke kontak ini.',
              style: TextStyle(color: mutedTextColor, fontSize: 13),
            ),
            const SizedBox(height: 20),
            _buildInput(
              label: 'Nama lengkap',
              hint: 'Masukkan nama sesuai identitas',
              controller: nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama lengkap wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildInput(
              label: 'Email',
              hint: 'nama@email.com',
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email wajib diisi';
                }
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(value.trim())) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildInput(
              label: 'Nomor WhatsApp',
              hint: '08xxxxxxxxxx',
              controller: phoneController,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nomor WhatsApp wajib diisi';
                }
                if (!RegExp(r'^[0-9+]{9,16}$').hasMatch(value.trim())) {
                  return 'Nomor WhatsApp tidak valid';
                }
                return null;
              },
            ),
          ],
        ),
      ),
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
          const SizedBox(height: 14),
          Text(
            widget.event.title,
            style: const TextStyle(
              color: ivoryColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.event.date} • ${widget.event.location}',
            style: const TextStyle(color: mutedTextColor, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Jenis tiket',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              Text(
                widget.ticketType.name,
                style: const TextStyle(color: ivoryColor, fontSize: 13.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Harga tiket',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              Text(
                formatRupiah(ticketPrice),
                style: const TextStyle(color: ivoryColor, fontSize: 13.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Jumlah tiket',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              Text(
                '${widget.quantity} tiket',
                style: const TextStyle(color: ivoryColor, fontSize: 13.5),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total pembayaran',
                style: TextStyle(
                  color: ivoryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                formatRupiah(totalPrice),
                style: const TextStyle(
                  color: goldColor,
                  fontSize: 19,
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
              onPressed: submitCheckout,
              child: const Text('Lanjut ke Pembayaran'),
            ),
          ),
        ],
      ),
    );
  }
}
