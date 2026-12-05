import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../constants/app_colors.dart';
import '../../models/app_models.dart';
import '../../models/event_data.dart';
import '../../services/app_repository.dart';
import '../../utils/formatters.dart';
import '../../widgets/dashboard_shell.dart';

class PartnerDashboardPage extends StatefulWidget {
  const PartnerDashboardPage({super.key});

  @override
  State<PartnerDashboardPage> createState() => _PartnerDashboardPageState();
}

class _PartnerDashboardPageState extends State<PartnerDashboardPage> {
  int _selectedTab = 0;
  String? _selectedEventIdForTickets;
  String _attendeeSearch = '';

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
        final partner = repo.effectivePartner;
        final partnerEvents = repo.partnerEvents;
        final partnerOrders = repo.partnerOrders;
        final pendingOrderCount = partnerOrders
            .where((o) => o.status == OrderStatus.waitingVerification)
            .length;

        final navItems = [
          const DashboardNavItem(
            label: 'Overview',
            icon: Icons.dashboard_outlined,
          ),
          const DashboardNavItem(
            label: 'Kelola Event',
            icon: Icons.event_note_outlined,
          ),
          const DashboardNavItem(
            label: 'Jenis Tiket',
            icon: Icons.confirmation_number_outlined,
          ),
          DashboardNavItem(
            label: 'Pesanan',
            icon: Icons.receipt_long_outlined,
            badgeCount: pendingOrderCount,
          ),
          const DashboardNavItem(
            label: 'Peserta',
            icon: Icons.badge_outlined,
          ),
          const DashboardNavItem(
            label: 'Analitik Penjualan',
            icon: Icons.insights_outlined,
          ),
          const DashboardNavItem(
            label: 'Laporan',
            icon: Icons.summarize_outlined,
          ),
          const DashboardNavItem(
            label: 'Profil Partner',
            icon: Icons.storefront_outlined,
          ),
        ];

        return DashboardShell(
          portalLabel: 'Partner',
          userName: partner?.organizationName ?? 'Partner ATVENT',
          userSubtitle: partner?.status.label ?? 'Belum terdaftar',
          items: navItems,
          selectedIndex: _selectedTab,
          onSelect: (i) => setState(() => _selectedTab = i),
          onLogout: _logout,
          body: IndexedStack(
            index: _selectedTab,
            children: [
              _buildOverview(repo, partner, partnerEvents, partnerOrders),
              _buildEventManagement(repo, partner, partnerEvents),
              _buildTicketManagement(repo, partnerEvents),
              _buildOrderManagement(partnerOrders),
              _buildAttendeeManagement(repo, repo.partnerTickets),
              _buildSalesAnalytics(partnerEvents, partnerOrders),
              _buildReports(partnerEvents, partnerOrders),
              _buildProfileSettings(repo, partner),
            ],
          ),
        );
      },
    );
  }

  Widget _approvalBanner(PartnerProfile? partner) {
    if (partner == null) {
      return _alertBox(
        title: 'Lengkapi Profil Penyelenggara',
        message:
            'Silakan isi data organisasi di menu Profil Partner untuk mengajukan persetujuan Admin.',
        color: goldColor,
      );
    }
    if (partner.status == PartnerStatus.pending) {
      return _alertBox(
        title: 'Menunggu Persetujuan Admin',
        message:
            'Akun partner kamu sedang ditinjau Admin. Kamu dapat menyiapkan draft event terlebih dahulu.',
        color: goldColor,
      );
    }
    if (partner.status == PartnerStatus.rejected) {
      return _alertBox(
        title: 'Pengajuan Partner Ditolak',
        message:
            'Silakan perbarui informasi organisasi di Profil Partner dan hubungi Admin.',
        color: dangerColor,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _alertBox({
    required String title,
    required String message,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: const TextStyle(color: ivoryColor, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 1. OVERVIEW
  Widget _buildOverview(
    AppRepository repo,
    PartnerProfile? partner,
    List<EventData> myEvents,
    List<OrderRecord> myOrders,
  ) {
    final paidOrders =
        myOrders.where((o) => o.status == OrderStatus.paid).toList();
    final revenue = paidOrders.fold<int>(0, (s, o) => s + o.totalAmount);
    final totalSold = myEvents.fold<int>(0, (s, e) => s + e.totalSold);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _approvalBanner(partner),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ringkasan Penyelenggara',
                          style: TextStyle(
                            color: ivoryColor,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Pantau performa event, tiket terjual, dan pesanan masuk.',
                          style: TextStyle(color: mutedTextColor, fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openEventForm(repo, partner),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Buat Event'),
                  ),
                ],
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
                        'Event Saya',
                        '${myEvents.length}',
                        Icons.event_note_outlined,
                        '${myEvents.where((e) => e.status == EventPublishStatus.published).length} aktif',
                      ),
                      _statCard(
                        'Tiket Terjual',
                        '$totalSold',
                        Icons.confirmation_number_outlined,
                        'Dari semua kategori',
                      ),
                      _statCard(
                        'Total Pesanan',
                        '${myOrders.length}',
                        Icons.receipt_long_outlined,
                        '${paidOrders.length} lunas',
                      ),
                      _statCard(
                        'Pendapatan',
                        formatRupiah(revenue),
                        Icons.payments_outlined,
                        'Terverifikasi Admin',
                        highlight: true,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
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
                      'Event Terbaru',
                      style: TextStyle(
                        color: ivoryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (myEvents.isEmpty)
                      const Text(
                        'Belum ada event. Klik "Buat Event" untuk mulai.',
                        style: TextStyle(color: mutedTextColor),
                      )
                    else
                      ...myEvents.take(4).map((e) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.title,
                                      style: const TextStyle(
                                        color: ivoryColor,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    Text(
                                      '${e.date} • ${e.location}',
                                      style: const TextStyle(
                                        color: mutedTextColor,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${e.totalSold}/${e.totalQuota} terjual',
                                style: const TextStyle(
                                  color: goldColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. EVENT MANAGEMENT
  Widget _buildEventManagement(
    AppRepository repo,
    PartnerProfile? partner,
    List<EventData> myEvents,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _approvalBanner(partner),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kelola Event',
                    style: TextStyle(
                      color: ivoryColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openEventForm(repo, partner),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Buat Event Baru'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (myEvents.isEmpty)
                const Text(
                  'Belum ada event yang dibuat.',
                  style: TextStyle(color: mutedTextColor),
                )
              else
                ...myEvents.map((e) {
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
                            _statusPill(e.category, goldColor),
                            const SizedBox(width: 8),
                            _statusPill(
                              e.status.label,
                              e.status == EventPublishStatus.published
                                  ? successColor
                                  : mutedTextColor,
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Edit Event',
                              onPressed: () =>
                                  _openEventForm(repo, partner, existing: e),
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: goldColor,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          e.title,
                          style: const TextStyle(
                            color: ivoryColor,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${e.date} • ${e.location}',
                          style: const TextStyle(
                            color: mutedTextColor,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _selectedEventIdForTickets = e.id;
                                  _selectedTab = 2;
                                });
                              },
                              icon: const Icon(
                                Icons.confirmation_number_outlined,
                                size: 16,
                              ),
                              label: Text(
                                'Atur Tiket (${e.ticketTypes.length})',
                              ),
                            ),
                            if (partner?.status == PartnerStatus.approved &&
                                e.status != EventPublishStatus.published)
                              ElevatedButton(
                                onPressed: () => repo.updateEventStatus(
                                  e.id,
                                  EventPublishStatus.published,
                                ),
                                child: const Text('Publikasikan'),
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

  Future<void> _openEventForm(
    AppRepository repo,
    PartnerProfile? partner, {
    EventData? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final dateCtrl =
        TextEditingController(text: existing?.date ?? '25 Dec 2026');
    final locationCtrl = TextEditingController(text: existing?.location ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final imageCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    final priceCtrl = TextEditingController(
      text: (existing?.numericPrice ?? 150000).toString(),
    );
    final quotaCtrl = TextEditingController(text: '100');

    var selectedCategory =
        existing?.category ?? categories.where((c) => c != 'Semua').first;
    final canPublish = partner?.status == PartnerStatus.approved;
    var selectedStatus = existing?.status ??
        (canPublish ? EventPublishStatus.published : EventPublishStatus.draft);
    var isUploadingPoster = false;
    String? uploadedFileName;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: borderColor),
          ),
          title: Text(
            existing == null ? 'Buat Event Baru' : 'Edit Event',
            style: const TextStyle(
              color: ivoryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(color: ivoryColor),
                    decoration: const InputDecoration(labelText: 'Judul Event'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    dropdownColor: surfaceElevatedColor,
                    style: const TextStyle(color: ivoryColor),
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: categories
                        .where((c) => c != 'Semua')
                        .map(
                          (c) => DropdownMenuItem(value: c, child: Text(c)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setDialogState(() => selectedCategory = v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: dateCtrl,
                    style: const TextStyle(color: ivoryColor),
                    decoration: const InputDecoration(
                      labelText: 'Tanggal (contoh: 25 Dec 2026)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: locationCtrl,
                    style: const TextStyle(color: ivoryColor),
                    decoration: const InputDecoration(labelText: 'Lokasi'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    style: const TextStyle(color: ivoryColor),
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: imageCtrl,
                    style: const TextStyle(color: ivoryColor),
                    decoration: const InputDecoration(
                      labelText: 'URL / Path Poster (opsional)',
                      hintText: 'https://... atau assets/images/nama.png',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: isUploadingPoster
                            ? null
                            : () async {
                                final picked =
                                    await FilePicker.platform.pickFiles(
                                  type: FileType.custom,
                                  allowedExtensions: ['jpg', 'jpeg', 'png'],
                                  withData: true,
                                );
                                if (picked == null ||
                                    picked.files.isEmpty ||
                                    picked.files.first.bytes == null) {
                                  return;
                                }
                                final file = picked.files.first;
                                setDialogState(() {
                                  isUploadingPoster = true;
                                  uploadedFileName = file.name;
                                });
                                final url = await repo.uploadFileToBucket(
                                  bucket: 'event-posters',
                                  bytes: file.bytes!,
                                  fileName: file.name,
                                );
                                setDialogState(() {
                                  isUploadingPoster = false;
                                  if (url != null) {
                                    imageCtrl.text = url;
                                  }
                                });
                                if (url == null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Upload ke Supabase Storage membutuhkan login Partner & bucket event-posters aktif.',
                                      ),
                                    ),
                                  );
                                }
                              },
                        icon: isUploadingPoster
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.upload_outlined, size: 16),
                        label: Text(
                          isUploadingPoster
                              ? 'Mengunggah...'
                              : 'Upload Poster ke Supabase',
                        ),
                      ),
                      if (uploadedFileName != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            uploadedFileName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: mutedTextColor,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (existing == null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: ivoryColor),
                            decoration: const InputDecoration(
                              labelText: 'Harga Tiket Awal (Rp)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: quotaCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: ivoryColor),
                            decoration: const InputDecoration(
                              labelText: 'Kuota Awal',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  DropdownButtonFormField<EventPublishStatus>(
                    initialValue: selectedStatus,
                    dropdownColor: surfaceElevatedColor,
                    style: const TextStyle(color: ivoryColor),
                    decoration:
                        const InputDecoration(labelText: 'Status Publikasi'),
                    items: EventPublishStatus.values
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            enabled: s != EventPublishStatus.published ||
                                canPublish,
                            child: Text(
                              s == EventPublishStatus.published && !canPublish
                                  ? '${s.label} (Perlu persetujuan Admin)'
                                  : s.label,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setDialogState(() => selectedStatus = v);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty ||
                    locationCtrl.text.trim().isEmpty) {
                  return;
                }
                await repo.saveEvent(
                  eventId: existing?.id,
                  title: titleCtrl.text.trim(),
                  category: selectedCategory,
                  date: dateCtrl.text.trim(),
                  location: locationCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  imageUrl: imageCtrl.text.trim(),
                  status: selectedStatus,
                  defaultTicketPrice:
                      int.tryParse(priceCtrl.text.trim()) ?? 100000,
                  defaultTicketQuota:
                      int.tryParse(quotaCtrl.text.trim()) ?? 100,
                );
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: const Text('Simpan Event'),
            ),
          ],
        ),
      ),
    );
  }

  // 3. TICKET MANAGEMENT
  Widget _buildTicketManagement(AppRepository repo, List<EventData> myEvents) {
    if (myEvents.isEmpty) {
      return const Center(
        child: Text(
          'Buat event terlebih dahulu untuk mengatur jenis tiket.',
          style: TextStyle(color: mutedTextColor),
        ),
      );
    }

    final selectedEvent = myEvents.firstWhere(
      (e) => e.id == _selectedEventIdForTickets,
      orElse: () => myEvents.first,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Manajemen Jenis Tiket',
                    style: TextStyle(
                      color: ivoryColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openTicketTypeForm(repo, selectedEvent.id),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Tambah Jenis Tiket'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedEvent.id,
                dropdownColor: surfaceElevatedColor,
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(labelText: 'Pilih Event'),
                items: myEvents
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text(e.title),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() => _selectedEventIdForTickets = v);
                },
              ),
              const SizedBox(height: 18),
              ...selectedEvent.ticketTypes.map((tt) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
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
                              tt.name,
                              style: const TextStyle(
                                color: ivoryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (tt.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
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
                              'Terjual: ${tt.soldCount} / ${tt.quota} (Tersisa ${tt.available})',
                              style: const TextStyle(
                                color: subtleTextColor,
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
                            tt.formattedPrice,
                            style: const TextStyle(
                              color: goldColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          OutlinedButton(
                            onPressed: () => _openTicketTypeForm(
                              repo,
                              selectedEvent.id,
                              existing: tt,
                            ),
                            child: const Text('Ubah'),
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

  Future<void> _openTicketTypeForm(
    AppRepository repo,
    String eventId, {
    TicketType? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final priceCtrl =
        TextEditingController(text: (existing?.price ?? 150000).toString());
    final quotaCtrl =
        TextEditingController(text: (existing?.quota ?? 100).toString());

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderColor),
        ),
        title: Text(
          existing == null ? 'Tambah Jenis Tiket' : 'Ubah Jenis Tiket',
          style: const TextStyle(color: ivoryColor, fontWeight: FontWeight.w600),
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(
                  labelText: 'Nama Tiket (contoh: VIP, Early Bird)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(labelText: 'Keterangan'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(labelText: 'Harga (Rp)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quotaCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(labelText: 'Kuota Tiket'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await repo.saveTicketType(
                eventId: eventId,
                ticketTypeId: existing?.id,
                name: nameCtrl.text.trim(),
                description: descCtrl.text.trim(),
                price: int.tryParse(priceCtrl.text.trim()) ?? 0,
                quota: int.tryParse(quotaCtrl.text.trim()) ?? 50,
              );
              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // 4. ORDER MANAGEMENT
  Widget _buildOrderManagement(List<OrderRecord> orders) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pesanan Masuk',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Daftar seluruh pemesanan tiket pada event kamu.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 18),
              if (orders.isEmpty)
                const Text(
                  'Belum ada pesanan tiket.',
                  style: TextStyle(color: mutedTextColor),
                )
              else
                ...orders.map((order) {
                  final color = order.status == OrderStatus.paid
                      ? successColor
                      : order.status == OrderStatus.rejected
                          ? dangerColor
                          : goldColor;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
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
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${order.buyerName} (${order.buyerPhone}) • ${order.quantity}x ${order.ticketTypeName}',
                                style: const TextStyle(
                                  color: mutedTextColor,
                                  fontSize: 13,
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
                            _statusPill(order.status.label, color),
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

  // 5. ATTENDEE MANAGEMENT
  Widget _buildAttendeeManagement(
    AppRepository repo,
    List<DigitalTicket> tickets,
  ) {
    final q = _attendeeSearch.trim().toLowerCase();
    final list = tickets.where((t) {
      if (q.isEmpty) return true;
      return t.holderName.toLowerCase().contains(q) ||
          t.ticketCode.toLowerCase().contains(q) ||
          t.eventTitle.toLowerCase().contains(q);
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
                'Daftar Peserta & Check-In',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Peserta otomatis terdaftar setelah pembayaran diverifikasi Admin.',
                style: TextStyle(color: mutedTextColor, fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => setState(() => _attendeeSearch = v),
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(
                  hintText: 'Cari nama peserta, kode tiket, atau nama event...',
                  prefixIcon: Icon(Icons.search, color: goldColor, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const Text(
                  'Belum ada peserta terdaftar.',
                  style: TextStyle(color: mutedTextColor),
                )
              else
                ...list.map((t) {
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
                                t.holderName,
                                style: const TextStyle(
                                  color: ivoryColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${t.ticketCode} • ${t.eventTitle} (${t.ticketTypeName})',
                                style: const TextStyle(
                                  color: mutedTextColor,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () => repo.toggleTicketCheckIn(t.id),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                t.isCheckedIn ? successColor : goldColor,
                            foregroundColor: backgroundColor,
                          ),
                          icon: Icon(
                            t.isCheckedIn
                                ? Icons.check_circle
                                : Icons.qr_code_scanner,
                            size: 16,
                          ),
                          label: Text(
                            t.isCheckedIn ? 'Sudah Hadir' : 'Check-in',
                          ),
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

  // 6. SALES ANALYTICS
  Widget _buildSalesAnalytics(
    List<EventData> myEvents,
    List<OrderRecord> myOrders,
  ) {
    final paidOrders =
        myOrders.where((o) => o.status == OrderStatus.paid).toList();
    final totalRevenue =
        paidOrders.fold<int>(0, (sum, o) => sum + o.totalAmount);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Analitik Penjualan',
                style: TextStyle(
                  color: ivoryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Total pendapatan terverifikasi: ${formatRupiah(totalRevenue)}',
                style: const TextStyle(color: goldColor, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 18),
              ...myEvents.map((e) {
                final ratio = e.totalQuota == 0
                    ? 0.0
                    : (e.totalSold / e.totalQuota).clamp(0.0, 1.0);
                final eventRevenue = paidOrders
                    .where((o) => o.eventId == e.id)
                    .fold<int>(0, (s, o) => s + o.totalAmount);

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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              e.title,
                              style: const TextStyle(
                                color: ivoryColor,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            formatRupiah(eventRevenue),
                            style: const TextStyle(
                              color: goldColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${e.totalSold} terjual dari ${e.totalQuota} kuota (${(ratio * 100).toStringAsFixed(0)}%)',
                        style: const TextStyle(
                          color: mutedTextColor,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 8),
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
              }),
            ],
          ),
        ),
      ),
    );
  }

  // 7. REPORTS
  Widget _buildReports(List<EventData> myEvents, List<OrderRecord> myOrders) {
    final paidOrders =
        myOrders.where((o) => o.status == OrderStatus.paid).toList();

    final reportLines = StringBuffer()
      ..writeln('LAPORAN PENJUALAN EVENT ATVENT')
      ..writeln('================================');
    for (final e in myEvents) {
      final rev = paidOrders
          .where((o) => o.eventId == e.id)
          .fold<int>(0, (s, o) => s + o.totalAmount);
      reportLines.writeln(
        '${e.title} (${e.date}) | Terjual: ${e.totalSold}/${e.totalQuota} | Pendapatan: ${formatRupiah(rev)}',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Laporan Penjualan Event',
                    style: TextStyle(
                      color: ivoryColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: reportLines.toString()),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ringkasan laporan disalin.'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Salin Laporan'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ...myEvents.map((e) {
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
                      Text(
                        e.title,
                        style: const TextStyle(
                          color: ivoryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...e.ticketTypes.map((tt) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${tt.name} (${tt.formattedPrice})',
                                style: const TextStyle(
                                  color: mutedTextColor,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${tt.soldCount}/${tt.quota} terjual • ${formatRupiah(tt.soldCount * tt.price)}',
                                style: const TextStyle(
                                  color: ivoryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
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

  // 8. PROFILE SETTINGS
  Widget _buildProfileSettings(AppRepository repo, PartnerProfile? partner) {
    return _PartnerProfileForm(
      partner: partner,
      onSave: ({
        required organizationName,
        required description,
        required contactPhone,
        required bankName,
        required bankAccountNumber,
        required bankAccountHolder,
      }) async {
        await repo.savePartnerProfile(
          organizationName: organizationName,
          description: description,
          contactPhone: contactPhone,
          bankName: bankName,
          bankAccountNumber: bankAccountNumber,
          bankAccountHolder: bankAccountHolder,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil partner berhasil disimpan.')),
        );
      },
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    String subtitle, {
    bool highlight = false,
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
              color: highlight ? goldColor : ivoryColor,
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
}

class _PartnerProfileForm extends StatefulWidget {
  final PartnerProfile? partner;
  final Future<void> Function({
    required String organizationName,
    required String description,
    required String contactPhone,
    required String bankName,
    required String bankAccountNumber,
    required String bankAccountHolder,
  }) onSave;

  const _PartnerProfileForm({
    required this.partner,
    required this.onSave,
  });

  @override
  State<_PartnerProfileForm> createState() => _PartnerProfileFormState();
}

class _PartnerProfileFormState extends State<_PartnerProfileForm> {
  late final TextEditingController _orgCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _bankNameCtrl;
  late final TextEditingController _bankAccCtrl;
  late final TextEditingController _bankHolderCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _orgCtrl =
        TextEditingController(text: widget.partner?.organizationName ?? '');
    _descCtrl = TextEditingController(text: widget.partner?.description ?? '');
    _phoneCtrl =
        TextEditingController(text: widget.partner?.contactPhone ?? '');
    _bankNameCtrl =
        TextEditingController(text: widget.partner?.bankName ?? '');
    _bankAccCtrl =
        TextEditingController(text: widget.partner?.bankAccountNumber ?? '');
    _bankHolderCtrl =
        TextEditingController(text: widget.partner?.bankAccountHolder ?? '');
  }

  @override
  void dispose() {
    _orgCtrl.dispose();
    _descCtrl.dispose();
    _phoneCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankAccCtrl.dispose();
    _bankHolderCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pengaturan Profil Partner',
                  style: TextStyle(
                    color: ivoryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _orgCtrl,
                  style: const TextStyle(color: ivoryColor),
                  decoration: const InputDecoration(
                    labelText: 'Nama Organisasi / Promotor',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _descCtrl,
                  maxLines: 3,
                  style: const TextStyle(color: ivoryColor),
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _phoneCtrl,
                  style: const TextStyle(color: ivoryColor),
                  decoration: const InputDecoration(labelText: 'Nomor Kontak'),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 16),
                const Text(
                  'Rekening Pencairan',
                  style: TextStyle(
                    color: ivoryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bankNameCtrl,
                  style: const TextStyle(color: ivoryColor),
                  decoration: const InputDecoration(labelText: 'Nama Bank'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bankAccCtrl,
                  style: const TextStyle(color: ivoryColor),
                  decoration: const InputDecoration(labelText: 'Nomor Rekening'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bankHolderCtrl,
                  style: const TextStyle(color: ivoryColor),
                  decoration: const InputDecoration(labelText: 'Atas Nama'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _saving
                        ? null
                        : () async {
                            setState(() => _saving = true);
                            await widget.onSave(
                              organizationName: _orgCtrl.text.trim(),
                              description: _descCtrl.text.trim(),
                              contactPhone: _phoneCtrl.text.trim(),
                              bankName: _bankNameCtrl.text.trim(),
                              bankAccountNumber: _bankAccCtrl.text.trim(),
                              bankAccountHolder: _bankHolderCtrl.text.trim(),
                            );
                            if (mounted) setState(() => _saving = false);
                          },
                    child: const Text('Simpan Profil Partner'),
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
