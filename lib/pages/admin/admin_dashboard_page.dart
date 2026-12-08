import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../constants/app_colors.dart';
import '../../models/app_models.dart';
import '../../models/event_data.dart';
import '../../services/app_repository.dart';
import '../../utils/formatters.dart';
import '../../widgets/dashboard_shell.dart';
import '../../widgets/event_poster_image.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedTab = 0;
  String _txFilter = 'all';
  String _userSearch = '';

  Future<void> _logout() async {
    final repo = AppRepository.instance;
    if (Supabase.instance.client.auth.currentSession != null) {
      await Supabase.instance.client.auth.signOut();
    }
    repo.resetSession();
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppRepository.instance;

    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        final pendingEvents = repo.allEvents
            .where((e) => e.status == EventPublishStatus.draft)
            .length;
        final pendingPartners = repo.partners
            .where((p) => p.status == PartnerStatus.pending)
            .length;
        final pendingPayments = repo.allOrders
            .where((o) => o.status == OrderStatus.waitingVerification)
            .length;

        final navItems = [
          const DashboardNavItem(
            label: 'Overview',
            icon: Icons.dashboard_outlined,
          ),
          const DashboardNavItem(
            label: 'Pengguna',
            icon: Icons.people_outline,
          ),
          DashboardNavItem(
            label: 'Partner',
            icon: Icons.storefront_outlined,
            badgeCount: pendingPartners,
          ),
          DashboardNavItem(
            label: 'Semua Event',
            icon: Icons.event_note_outlined,
            badgeCount: pendingEvents,
          ),
          DashboardNavItem(
            label: 'Verifikasi Bayar',
            icon: Icons.verified_outlined,
            badgeCount: pendingPayments,
          ),
          const DashboardNavItem(
            label: 'Transaksi',
            icon: Icons.receipt_long_outlined,
          ),
          const DashboardNavItem(
            label: 'Laporan & Analitik',
            icon: Icons.bar_chart_outlined,
          ),
        ];

        final user = repo.currentUserProfile;

        return DashboardShell(
          portalLabel: 'Admin',
          userName: user?.fullName.isNotEmpty == true
              ? user!.fullName
              : 'Administrator ATVENT',
          userSubtitle: user?.email ?? 'admin@atvent.id',
          items: navItems,
          selectedIndex: _selectedTab,
          onSelect: (index) => setState(() => _selectedTab = index),
          onLogout: _logout,
          body: IndexedStack(
            index: _selectedTab,
            children: [
              _buildOverview(repo),
              _buildUserManagement(repo),
              _buildPartnerManagement(repo),
              _buildEventManagement(repo),
              _buildPaymentVerification(repo),
              _buildTransactionManagement(repo),
              _buildReportsAnalytics(repo),
            ],
          ),
        );
      },
    );
  }

  // 1. DASHBOARD OVERVIEW
  Widget _buildOverview(AppRepository repo) {
    final paidOrders =
        repo.allOrders.where((o) => o.status == OrderStatus.paid).toList();
    final totalRevenue =
        paidOrders.fold<int>(0, (sum, o) => sum + o.totalAmount);
    final pendingPayments = repo.allOrders
        .where((o) => o.status == OrderStatus.waitingVerification)
        .length;
    final pendingPartners = repo.partners
        .where((p) => p.status == PartnerStatus.pending)
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ringkasan Platform',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pantau pengguna, persetujuan partner, event aktif, dan verifikasi pembayaran.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 820 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: cols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: constraints.maxWidth >= 820 ? 1.55 : 1.45,
                    children: [
                      _statCard(
                        'Total Pengguna',
                        '${repo.users.length}',
                        Icons.people_outline,
                        'Akun terdaftar',
                      ),
                      _statCard(
                        'Partner',
                        '${repo.partners.length}',
                        Icons.storefront_outlined,
                        '$pendingPartners menunggu persetujuan',
                      ),
                      _statCard(
                        'Total Event',
                        '${repo.allEvents.length}',
                        Icons.event_available_outlined,
                        '${repo.publishedEvents.length} dipublikasikan',
                      ),
                      _statCard(
                        'Total Transaksi',
                        formatRupiah(totalRevenue),
                        Icons.payments_outlined,
                        '$pendingPayments perlu verifikasi',
                        highlightValue: true,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              if (pendingPartners > 0 || pendingPayments > 0) ...[
                _sectionCard(
                  title: 'Perlu Tindakan Segera',
                  child: Column(
                    children: [
                      if (pendingPayments > 0)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.verified_outlined,
                            color: goldColor,
                          ),
                          title: Text(
                            '$pendingPayments pembayaran menunggu verifikasi',
                            style: const TextStyle(
                              color: ivoryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: const Text(
                            'Periksa bukti transfer agar e-ticket QR segera diterbitkan ke pembeli.',
                            style: TextStyle(
                              color: mutedTextColor,
                              fontSize: 12.5,
                            ),
                          ),
                          trailing: ElevatedButton(
                            onPressed: () => setState(() => _selectedTab = 4),
                            child: const Text('Verifikasi'),
                          ),
                        ),
                      if (pendingPayments > 0 && pendingPartners > 0)
                        const Divider(height: 20),
                      if (pendingPartners > 0)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.storefront_outlined,
                            color: goldColor,
                          ),
                          title: Text(
                            '$pendingPartners pengajuan partner baru',
                            style: const TextStyle(
                              color: ivoryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: const Text(
                            'Tinjau profil penyelenggara sebelum mereka dapat mempublikasikan event.',
                            style: TextStyle(
                              color: mutedTextColor,
                              fontSize: 12.5,
                            ),
                          ),
                          trailing: OutlinedButton(
                            onPressed: () => setState(() => _selectedTab = 2),
                            child: const Text('Tinjau'),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              _sectionCard(
                title: 'Aktivitas Transaksi Terbaru',
                child: repo.allOrders.isEmpty
                    ? const Text(
                        'Belum ada transaksi.',
                        style: TextStyle(color: mutedTextColor),
                      )
                    : Column(
                        children: repo.allOrders.take(5).map((order) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${order.orderCode} • ${order.eventTitle}',
                                        style: const TextStyle(
                                          color: ivoryColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${order.buyerName} (${order.quantity}x ${order.ticketTypeName})',
                                        style: const TextStyle(
                                          color: mutedTextColor,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      formatRupiah(order.totalAmount),
                                      style: const TextStyle(
                                        color: goldColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    _statusPill(
                                      order.status.label,
                                      _orderColor(order.status),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. USER MANAGEMENT
  Widget _buildUserManagement(AppRepository repo) {
    final q = _userSearch.trim().toLowerCase();
    final list = repo.users.where((u) {
      if (q.isEmpty) return true;
      return u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.role.label.toLowerCase().contains(q);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manajemen Pengguna',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Kelola hak akses role dan status keaktifan akun pengguna.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => setState(() => _userSearch = v),
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(
                  hintText: 'Cari nama, email, atau role pengguna...',
                  prefixIcon: Icon(Icons.search, color: goldColor, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              ...list.map((u) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  u.fullName.isEmpty ? 'Tanpa Nama' : u.fullName,
                                  style: const TextStyle(
                                    color: ivoryColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _statusPill(
                                  u.isActive ? 'Aktif' : 'Nonaktif',
                                  u.isActive ? successColor : dangerColor,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              u.email,
                              style: const TextStyle(
                                color: mutedTextColor,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DropdownButton<UserRole>(
                            value: u.role,
                            dropdownColor: surfaceElevatedColor,
                            underline: const SizedBox.shrink(),
                            style: const TextStyle(
                              color: goldColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                            items: UserRole.values
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r,
                                    child: Text(r.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (nextRole) {
                              if (nextRole != null) {
                                repo.updateUserRole(u.id, nextRole);
                              }
                            },
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () => repo.toggleUserActive(u.id),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  u.isActive ? dangerColor : successColor,
                              side: BorderSide(
                                color: (u.isActive ? dangerColor : successColor)
                                    .withValues(alpha: 0.45),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            child: Text(u.isActive ? 'Nonaktifkan' : 'Aktifkan'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // 3. PARTNER MANAGEMENT
  Widget _buildPartnerManagement(AppRepository repo) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Persetujuan & Daftar Partner',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Setujui atau tolak pendaftaran partner penyelenggara event.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 18),
              ...repo.partners.map((p) {
                final color = _partnerColor(p.status);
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
                              p.organizationName,
                              style: const TextStyle(
                                color: ivoryColor,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _statusPill(p.status.label, color),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.description.isEmpty
                            ? 'Belum ada deskripsi organisasi.'
                            : p.description,
                        style: const TextStyle(
                          color: mutedTextColor,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 18,
                        runSpacing: 6,
                        children: [
                          Text(
                            'Kontak: ${p.contactPhone.isEmpty ? "-" : p.contactPhone}',
                            style: const TextStyle(
                              color: subtleTextColor,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            'Rekening: ${p.bankName.isEmpty ? "-" : "${p.bankName} ${p.bankAccountNumber}"}',
                            style: const TextStyle(
                              color: subtleTextColor,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          if (p.status != PartnerStatus.approved)
                            ElevatedButton.icon(
                              onPressed: () {
                                repo.reviewPartner(
                                  p.id,
                                  PartnerStatus.approved,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${p.organizationName} disetujui sebagai Partner.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Setujui Partner'),
                            ),
                          if (p.status != PartnerStatus.rejected)
                            OutlinedButton.icon(
                              onPressed: () {
                                repo.reviewPartner(
                                  p.id,
                                  PartnerStatus.rejected,
                                );
                              },
                              icon: const Icon(
                                Icons.close,
                                size: 16,
                                color: dangerColor,
                              ),
                              label: const Text(
                                'Tolak',
                                style: TextStyle(color: dangerColor),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: dangerColor.withValues(alpha: 0.45),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // 4. EVENT MANAGEMENT
  Widget _buildEventManagement(AppRepository repo) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manajemen Seluruh Event',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Awasi status publikasi dan kuota tiket seluruh event dari para partner.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 18),
              ...repo.allEvents.map((event) {
                final statusColor = _eventStatusColor(event.status);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 480,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 92,
                                height: 70,
                                child: EventPosterImage(event: event),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _statusPill(event.category, goldColor),
                                      const SizedBox(width: 8),
                                      _statusPill(
                                        event.status.label,
                                        statusColor,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    event.title,
                                    style: const TextStyle(
                                      color: ivoryColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${event.partnerName} • ${event.date} • ${event.location}',
                                    style: const TextStyle(
                                      color: mutedTextColor,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Terjual: ${event.totalSold}/${event.totalQuota} tiket • Mulai ${event.displayPrice}',
                                    style: const TextStyle(
                                      color: subtleTextColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (event.status == EventPublishStatus.draft) ...[
                            ElevatedButton.icon(
                              onPressed: () => repo.updateEventStatus(
                                event.id,
                                EventPublishStatus.published,
                              ),
                              icon: const Icon(Icons.check, size: 15),
                              label: const Text('Setujui'),
                            ),
                            const SizedBox(width: 8),
                          ],
                          DropdownButton<EventPublishStatus>(
                            value: event.status,
                            dropdownColor: surfaceElevatedColor,
                            underline: const SizedBox.shrink(),
                            style: const TextStyle(
                              color: ivoryColor,
                              fontSize: 13,
                            ),
                            items: EventPublishStatus.values
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (next) {
                              if (next != null) {
                                repo.updateEventStatus(event.id, next);
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Hapus Event',
                            onPressed: () => repo.deleteEvent(event.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: dangerColor,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // 5. PAYMENT VERIFICATION
  Widget _buildPaymentVerification(AppRepository repo) {
    final queue = repo.allOrders
        .where((o) => o.status == OrderStatus.waitingVerification)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Verifikasi Pembayaran',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Periksa bukti transfer pembeli. Jika disetujui, e-ticket QR Code otomatis diterbitkan.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 18),
              if (queue.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: successColor,
                        size: 36,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Semua pembayaran sudah diverifikasi!',
                        style: TextStyle(
                          color: ivoryColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pesanan baru dengan bukti transfer akan muncul di sini.',
                        style: TextStyle(color: mutedTextColor, fontSize: 13),
                      ),
                    ],
                  ),
                )
              else
                ...queue.map((order) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: goldColor.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order.orderCode,
                              style: const TextStyle(
                                color: goldColor,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              formatRupiah(order.totalAmount),
                              style: const TextStyle(
                                color: ivoryColor,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${order.eventTitle} — ${order.ticketTypeName} (${order.quantity} tiket)',
                          style: const TextStyle(
                            color: ivoryColor,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pemesan: ${order.buyerName} (${order.buyerEmail} • ${order.buyerPhone})',
                          style: const TextStyle(
                            color: mutedTextColor,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _InlineProofPreview(
                          order: order,
                          onTapEnlarge: () => _openProofReviewDialog(order),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => _openProofReviewDialog(order),
                          icon: const Icon(
                            Icons.visibility_outlined,
                            size: 16,
                          ),
                          label: const Text('Perbesar Bukti & Identitas'),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () async {
                                try {
                                  await repo.verifyOrderPayment(
                                    order.id,
                                    approve: true,
                                  );
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Pembayaran ${order.orderCode} disetujui & e-ticket diterbitkan.',
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Verifikasi gagal: $e'),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Setujui & Terbitkan Tiket'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                try {
                                  await repo.verifyOrderPayment(
                                    order.id,
                                    approve: false,
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Gagal menolak: $e'),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(
                                Icons.close,
                                size: 16,
                                color: dangerColor,
                              ),
                              label: const Text(
                                'Tolak Pembayaran',
                                style: TextStyle(color: dangerColor),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: dangerColor.withValues(alpha: 0.45),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  // 6. TRANSACTION MANAGEMENT
  Widget _buildTransactionManagement(AppRepository repo) {
    final filtered = repo.allOrders.where((o) {
      if (_txFilter == 'all') return true;
      return o.status.value == _txFilter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manajemen Transaksi',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pantau seluruh riwayat transaksi di platform ATVENT.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('Semua', 'all'),
                    _filterChip('Menunggu Verifikasi', 'waiting_verification'),
                    _filterChip('Terverifikasi', 'paid'),
                    _filterChip('Ditolak', 'rejected'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...filtered.map((order) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${order.orderCode} • ${order.eventTitle}',
                              style: const TextStyle(
                                color: ivoryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${order.buyerName} • ${order.quantity}x ${order.ticketTypeName}',
                              style: const TextStyle(
                                color: mutedTextColor,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatRupiah(order.totalAmount),
                            style: const TextStyle(
                              color: goldColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _statusPill(
                            order.status.label,
                            _orderColor(order.status),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // 7. REPORTS & ANALYTICS
  Widget _buildReportsAnalytics(AppRepository repo) {
    final paidOrders =
        repo.allOrders.where((o) => o.status == OrderStatus.paid).toList();
    final totalRevenue =
        paidOrders.fold<int>(0, (sum, o) => sum + o.totalAmount);
    final totalTicketsIssued = repo.allTickets.length;

    final Map<String, int> categorySales = {};
    for (final e in repo.allEvents) {
      categorySales[e.category] =
          (categorySales[e.category] ?? 0) + e.totalSold;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Laporan & Analitik Platform',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ringkasan pendapatan kotor, distribusi penjualan per kategori, dan performa partner.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Pendapatan Terverifikasi',
                      formatRupiah(totalRevenue),
                      Icons.account_balance_wallet_outlined,
                      '${paidOrders.length} transaksi berhasil',
                      highlightValue: true,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _statCard(
                      'E-Ticket Diterbitkan',
                      '$totalTicketsIssued',
                      Icons.qr_code_2,
                      'Tiket aktif dengan QR',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _sectionCard(
                title: 'Tiket Terjual per Kategori',
                child: Column(
                  children: categorySales.entries.map((entry) {
                    final maxVal = categorySales.values.isEmpty
                        ? 1
                        : categorySales.values.reduce((a, b) => a > b ? a : b);
                    final ratio =
                        maxVal == 0 ? 0.0 : (entry.value / maxVal).clamp(0.0, 1.0);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  color: ivoryColor,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${entry.value} tiket',
                                style: const TextStyle(
                                  color: goldColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                              backgroundColor: backgroundColor,
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(goldColor),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _txFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _txFilter = value),
        selectedColor: goldColor,
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: selected ? goldColor : borderColor),
        ),
        labelStyle: TextStyle(
          color: selected ? backgroundColor : mutedTextColor,
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    String subtitle, {
    bool highlightValue = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(color: mutedTextColor, fontSize: 12.5),
              ),
              Icon(icon, color: goldColor, size: 18),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: highlightValue ? goldColor : ivoryColor,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: subtleTextColor, fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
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
          Text(
            title,
            style: const TextStyle(
              color: ivoryColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _statusPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _openProofReviewDialog(OrderRecord order) async {
    String? signedUrl;
    final path = order.paymentProofUrl;
    if (path != null && path.isNotEmpty && !path.startsWith('http')) {
      try {
        signedUrl = await Supabase.instance.client.storage
            .from('payment-proofs')
            .createSignedUrl(path, 300);
      } catch (_) {}
    } else if (path != null && path.startsWith('http')) {
      signedUrl = path;
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderColor),
        ),
        title: Text(
          'Review Transaksi ${order.orderCode}',
          style: const TextStyle(
            color: ivoryColor,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'IDENTITAS PESERTA',
                  style: TextStyle(
                    color: goldColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Nama: ${order.buyerName}',
                  style: const TextStyle(color: ivoryColor, fontSize: 13.5),
                ),
                Text(
                  'Email: ${order.buyerEmail}',
                  style: const TextStyle(color: mutedTextColor, fontSize: 13),
                ),
                Text(
                  'WhatsApp: ${order.buyerPhone}',
                  style: const TextStyle(color: mutedTextColor, fontSize: 13),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
                const Text(
                  'BUKTI TRANSAKSI',
                  style: TextStyle(
                    color: goldColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                if (order.paymentProofBytes != null &&
                    order.paymentProofBytes!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      order.paymentProofBytes!,
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Text(
                        'File: ${order.paymentProofName ?? "Lampiran"}',
                        style: const TextStyle(color: mutedTextColor),
                      ),
                    ),
                  )
                else if (signedUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      signedUrl,
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Text(
                        'File: ${order.paymentProofName ?? path}',
                        style: const TextStyle(color: mutedTextColor),
                      ),
                    ),
                  )
                else
                  Text(
                    'Lampiran: ${order.paymentProofName ?? "Tidak ada file"}',
                    style: const TextStyle(color: ivoryColor, fontSize: 13),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Color _orderColor(OrderStatus status) {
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

  Color _partnerColor(PartnerStatus status) {
    switch (status) {
      case PartnerStatus.approved:
        return successColor;
      case PartnerStatus.rejected:
        return dangerColor;
      case PartnerStatus.pending:
        return goldColor;
    }
  }

  
  Color _eventStatusColor(EventPublishStatus status) {
    switch (status) {
      case EventPublishStatus.published:
        return successColor;
      case EventPublishStatus.draft:
        return goldColor;
      case EventPublishStatus.cancelled:
        return dangerColor;
      case EventPublishStatus.completed:
        return mutedTextColor;
    }
  }

}

class _InlineProofPreview extends StatefulWidget {
  final OrderRecord order;
  final VoidCallback onTapEnlarge;

  const _InlineProofPreview({
    required this.order,
    required this.onTapEnlarge,
  });

  @override
  State<_InlineProofPreview> createState() => _InlineProofPreviewState();
}

class _InlineProofPreviewState extends State<_InlineProofPreview> {
  String? _imageUrl;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _resolveUrl();
  }

  Future<void> _resolveUrl() async {
    if (widget.order.paymentProofBytes != null &&
        widget.order.paymentProofBytes!.isNotEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final path = widget.order.paymentProofUrl;
    if (path == null || path.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      if (mounted) {
        setState(() {
          _imageUrl = path;
          _loading = false;
        });
      }
      return;
    }
    try {
      final signed = await Supabase.instance.client.storage
          .from('payment-proofs')
          .createSignedUrl(path, 300);
      if (mounted) {
        setState(() {
          _imageUrl = signed;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = widget.order.paymentProofBytes;

    return InkWell(
      onTap: widget.onTapEnlarge,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: _loading
            ? const SizedBox(
                height: 80,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: goldColor,
                  ),
                ),
              )
            : (bytes != null && bytes.isNotEmpty)
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      bytes,
                      height: 170,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => _fallbackLabel(),
                    ),
                  )
                : _imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _imageUrl!,
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => _fallbackLabel(),
                        ),
                      )
                    : _fallbackLabel(),
      ),
    );
  }

  Widget _fallbackLabel() {
    return Row(
      children: [
        const Icon(Icons.image_outlined, color: goldColor, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Bukti: ${widget.order.paymentProofName ?? "Lampiran transfer"}',
            style: const TextStyle(color: ivoryColor, fontSize: 12.5),
          ),
        ),
      ],
    );
  }
}
