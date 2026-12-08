import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_models.dart';
import '../models/event_data.dart';
import '../utils/formatters.dart';

class AppRepository extends ChangeNotifier {
  AppRepository._() {
    _seedInitialData();
  }

  static final AppRepository instance = AppRepository._();

  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  bool isInitialized = false;
  bool isPublicLoaded = false;
  bool isSyncing = false;
  bool usingFallbackData = false;
  String? lastSyncNote;

  UserRole? _demoRoleOverride;
  UserRole? get demoRoleOverride => _demoRoleOverride;

  AppUserProfile? currentUserProfile;
  PartnerProfile? currentPartnerProfile;

  final List<AppUserProfile> _users = [];
  final List<PartnerProfile> _partners = [];
  final List<EventData> _events = [];
  final List<OrderRecord> _orders = [];
  final List<DigitalTicket> _tickets = [];

  UserRole get activeRole =>
      _demoRoleOverride ?? currentUserProfile?.role ?? UserRole.buyer;

  List<AppUserProfile> get users => List.unmodifiable(_users);
  List<PartnerProfile> get partners => List.unmodifiable(_partners);
  List<EventData> get allEvents => List.unmodifiable(_events);
  List<EventData> get publishedEvents => _events
      .where((e) => e.status == EventPublishStatus.published)
      .toList(growable: false);
  List<OrderRecord> get allOrders => List.unmodifiable(_orders);
  List<DigitalTicket> get allTickets => List.unmodifiable(_tickets);

  PartnerProfile? get effectivePartner {
    if (currentPartnerProfile != null) return currentPartnerProfile;
    if (_demoRoleOverride == UserRole.partner && _partners.isNotEmpty) {
      return _partners.first;
    }
    return null;
  }

  List<EventData> get partnerEvents {
    final partner = effectivePartner;
    if (partner == null) return [];
    return _events.where((e) => e.partnerId == partner.id).toList();
  }

  List<OrderRecord> get partnerOrders {
    final myEventIds = partnerEvents.map((e) => e.id).toSet();
    return _orders.where((o) => myEventIds.contains(o.eventId)).toList();
  }

  List<DigitalTicket> get partnerTickets {
    final myEventIds = partnerEvents.map((e) => e.id).toSet();
    return _tickets.where((t) => myEventIds.contains(t.eventId)).toList();
  }

  List<OrderRecord> get buyerOrders {
    if (_demoRoleOverride == UserRole.buyer) {
      return List.unmodifiable(_orders);
    }
    final uid = _client?.auth.currentUser?.id;
    if (uid == null) return [];
    return _orders.where((o) => o.buyerId == uid).toList();
  }

  List<DigitalTicket> get buyerTickets {
    if (_demoRoleOverride == UserRole.buyer) {
      return List.unmodifiable(_tickets);
    }
    final uid = _client?.auth.currentUser?.id;
    if (uid == null) return [];
    return _tickets.where((t) => t.buyerId == uid).toList();
  }

  void setDemoRole(UserRole? role) {
    _demoRoleOverride = role;
    if (role == null) {
      if (_client?.auth.currentSession == null) {
        currentUserProfile = null;
        currentPartnerProfile = null;
      }
    } else {
      currentUserProfile = _users.firstWhere(
        (u) => u.role == role,
        orElse: () => AppUserProfile(
          id: 'demo-${role.value}',
          fullName: 'Akun Demo ${role.label}',
          email: '${role.value}.demo@atvent.id',
          phone: '081200000000',
          role: role,
          isActive: true,
          createdAt: DateTime.now(),
        ),
      );
      if (role == UserRole.partner &&
          currentPartnerProfile == null &&
          _partners.isNotEmpty) {
        currentPartnerProfile = _partners.first;
      }
    }
    notifyListeners();
  }

  void _seedInitialData() {
    if (_events.isNotEmpty) return;

    _users.addAll([
      AppUserProfile(
        id: 'usr-admin-1',
        fullName: 'Raka Pratama',
        email: 'admin@atvent.id',
        phone: '08111000222',
        role: UserRole.admin,
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
      ),
      AppUserProfile(
        id: 'usr-partner-1',
        fullName: 'Nadia Kusuma',
        email: 'nadia@nusantaralive.id',
        phone: '081234567890',
        role: UserRole.partner,
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 40)),
      ),
      AppUserProfile(
        id: 'usr-buyer-1',
        fullName: 'Salman Alfarisi',
        email: 'salman@email.com',
        phone: '081299887766',
        role: UserRole.buyer,
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ]);

    _partners.addAll([
      PartnerProfile(
        id: 'prt-1',
        userId: 'usr-partner-1',
        organizationName: 'Nusantara Live',
        description: 'Promotor konser dan konferensi skala nasional di Jakarta.',
        contactEmail: 'nadia@nusantaralive.id',
        contactPhone: '081234567890',
        status: PartnerStatus.approved,
        createdAt: DateTime.now().subtract(const Duration(days: 38)),
      ),
    ]);

    _events.addAll(events);

    _orders.addAll([
      OrderRecord(
        id: 'ord-1',
        orderCode: 'EVT-20261101',
        buyerId: 'usr-buyer-1',
        eventId: 'evt-2',
        ticketTypeId: 'tt-2a',
        eventTitle: 'The Sound of Jakarta',
        ticketTypeName: 'Festival Standing',
        buyerName: 'Salman Alfarisi',
        buyerEmail: 'salman@email.com',
        buyerPhone: '081299887766',
        quantity: 2,
        unitPrice: 250000,
        totalAmount: 500000,
        paymentProofName: 'bukti_transfer_mandiri.jpg',
        status: OrderStatus.paid,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
    ]);

    _tickets.addAll([
      DigitalTicket(
        id: 'tkt-1',
        ticketCode: 'ATV-SOJ-0001',
        orderId: 'ord-1',
        orderCode: 'EVT-20261101',
        eventId: 'evt-2',
        buyerId: 'usr-buyer-1',
        eventTitle: 'The Sound of Jakarta',
        eventDate: '22 Nov 2026',
        eventLocation: 'Jakarta International Stadium',
        ticketTypeName: 'Festival Standing',
        holderName: 'Salman Alfarisi',
        holderEmail: 'salman@email.com',
        qrPayload:
            'ATVENT|ATV-SOJ-0001|EVT-20261101|The Sound of Jakarta|Salman Alfarisi',
        isCheckedIn: false,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
    ]);
  }

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDateLabel(DateTime? dt) {
    if (dt == null) return 'Segera Hadir';
    final local = dt.toLocal();
    return '${local.day} ${_months[local.month - 1]} ${local.year}';
  }

  DateTime _parseDateInput(String raw) {
    final trimmed = raw.trim();
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso.toUtc();

    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 3) {
      final day = int.tryParse(parts[0]);
      final monthIdx = _months.indexWhere(
        (m) => m.toLowerCase() == parts[1].toLowerCase(),
      );
      final year = int.tryParse(parts[2]);
      if (day != null && monthIdx != -1 && year != null) {
        return DateTime(year, monthIdx + 1, day, 10, 0).toUtc();
      }
    }
    return DateTime.now().add(const Duration(days: 30)).toUtc();
  }

  Future<void> initializePublicCatalog({bool forceRefresh = false}) async {
    if (isPublicLoaded && !forceRefresh) return;
    final client = _client;
    if (client == null) return;

    try {
      await _loadEventsAndTicketTypes(client);
      isPublicLoaded = true;
      usingFallbackData = false;
      lastSyncNote = null;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Public catalog sync error: $e');
      }
    }
  }

  Future<void> _loadEventsAndTicketTypes(SupabaseClient client) async {
    final eventRows = await client
        .from('events')
        .select()
        .order('start_date', ascending: true);
    final ticketTypeRows = await client.from('ticket_types').select();

    if (eventRows.isEmpty) return;

    final ttList = List<Map<String, dynamic>>.from(ticketTypeRows)
        .map(TicketType.fromMap)
        .toList();

    final partnerMap = {for (final p in _partners) p.id: p.organizationName};

    _events
      ..clear()
      ..addAll(
        List<Map<String, dynamic>>.from(eventRows).map((row) {
          final eid = row['id']?.toString() ?? '';
          final pid = row['partner_id']?.toString() ?? '';
          final cat = row['category']?.toString() ?? 'Festival';
          final interest = row['interest']?.toString() ?? '';
          final matchingTypes = ttList.where((t) => t.eventId == eid).toList();
          final minPrice = matchingTypes.isNotEmpty
              ? matchingTypes
                  .map((t) => t.price)
                  .reduce((a, b) => a < b ? a : b)
              : ((row['price'] as num?)?.toInt() ?? 100000);

          final thumb = row['thumbnail_url']?.toString() ??
              row['image_url']?.toString() ??
              '';
          final startDt =
              DateTime.tryParse(row['start_date']?.toString() ?? '');
          final endDt = DateTime.tryParse(row['end_date']?.toString() ?? '');
          final formattedDate = startDt != null
              ? _formatDateLabel(startDt)
              : (row['event_date']?.toString() ?? 'Segera Hadir');

          return EventData(
            id: eid,
            partnerId: pid,
            partnerName: partnerMap[pid] ?? 'Mitra ATVENT',
            title: row['title']?.toString() ?? 'Event ATVENT',
            category: cat,
            interest: interest,
            date: formattedDate,
            location: row['location']?.toString() ?? 'Jakarta',
            address: row['address']?.toString() ?? '',
            price: formatRupiah(minPrice),
            description: row['description']?.toString() ?? '',
            imageUrl: thumb.isNotEmpty
                ? thumb
                : EventData.defaultPosterForCategory(cat),
            icon: EventData.iconForCategory(cat),
            colors: EventData.colorsForCategory(cat),
            status: EventPublishStatus.fromString(row['status']?.toString()),
            ticketTypes: matchingTypes,
            startDate: startDt,
            endDate: endDt,
          );
        }),
      );
  }

  Future<void> initializeForSession({bool forceRefresh = false}) async {
    if (isInitialized && !forceRefresh) return;

    isSyncing = true;
    notifyListeners();

    final client = _client;
    final authUser = client?.auth.currentUser;

    if (client == null || authUser == null) {
      await initializePublicCatalog(forceRefresh: forceRefresh);
      isInitialized = true;
      isSyncing = false;
      notifyListeners();
      return;
    }

    try {
      // 1. Load current profile
      final profileMap = await client
          .from('profiles')
          .select()
          .eq('id', authUser.id)
          .maybeSingle();

      if (profileMap != null) {
        currentUserProfile = AppUserProfile.fromMap(profileMap);
      } else {
        final roleMeta = authUser.userMetadata?['role']?.toString();
        currentUserProfile = AppUserProfile(
          id: authUser.id,
          fullName: authUser.userMetadata?['full_name']?.toString() ??
              authUser.email?.split('@').first ??
              'Pengguna ATVENT',
          email: authUser.email ?? '',
          phone: authUser.userMetadata?['phone']?.toString() ?? '',
          role: UserRole.fromString(roleMeta),
          isActive: true,
          createdAt: DateTime.now(),
        );
      }

      // 2. Sync live Supabase data
      await _syncFromSupabase(client, authUser);
      isPublicLoaded = true;
      usingFallbackData = false;
      lastSyncNote = null;
    } catch (e) {
      usingFallbackData = true;
      lastSyncNote = 'Gagal sinkronisasi penuh dengan Supabase: $e';
      if (kDebugMode) {
        debugPrint('AppRepository sync warning: $e');
      }
    } finally {
      isInitialized = true;
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncFromSupabase(SupabaseClient client, User authUser) async {
    final role = currentUserProfile?.role ?? UserRole.buyer;

    // Load partner(s)
    if (role == UserRole.admin) {
      final partnersRows = await client
          .from('partners')
          .select()
          .order('created_at', ascending: false);
      _partners
        ..clear()
        ..addAll(
          List<Map<String, dynamic>>.from(partnersRows)
              .map(PartnerProfile.fromMap),
        );

      final profileRows = await client
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      _users
        ..clear()
        ..addAll(
          List<Map<String, dynamic>>.from(profileRows)
              .map(AppUserProfile.fromMap),
        );
    } else {
      final ownPartner = await client
          .from('partners')
          .select()
          .eq('owner_id', authUser.id)
          .maybeSingle();
      if (ownPartner != null) {
        currentPartnerProfile = PartnerProfile.fromMap(ownPartner);
        _partners
          ..removeWhere((p) => p.id == currentPartnerProfile!.id)
          ..insert(0, currentPartnerProfile!);
      }
    }

    // Load events & ticket types
    await _loadEventsAndTicketTypes(client);

    // Build lookup maps for enriching orders
    final ttToEvent = <String, EventData>{};
    for (final ev in _events) {
      for (final tt in ev.ticketTypes) {
        ttToEvent[tt.id] = ev;
      }
    }
    final userMap = {for (final u in _users) u.id: u};

    // Load orders with order_items & payments
    final orderRows = await client
        .from('orders')
        .select('*, order_items(*), payments(*)')
        .order('created_at', ascending: false);

    _orders
      ..clear()
      ..addAll(
        List<Map<String, dynamic>>.from(orderRows).map((row) {
          final parsed = OrderRecord.fromMap(row);
          final matchedEvent = ttToEvent[parsed.ticketTypeId];
          final matchedUser = userMap[parsed.buyerId] ??
              (parsed.buyerId == currentUserProfile?.id
                  ? currentUserProfile
                  : null);

          return OrderRecord(
            id: parsed.id,
            orderCode: parsed.orderCode,
            buyerId: parsed.buyerId,
            eventId: matchedEvent?.id ?? parsed.eventId,
            ticketTypeId: parsed.ticketTypeId,
            paymentId: parsed.paymentId,
            eventTitle: matchedEvent?.title ?? parsed.eventTitle,
            ticketTypeName: parsed.ticketTypeName,
            buyerName: matchedUser?.fullName.isNotEmpty == true
                ? matchedUser!.fullName
                : parsed.buyerName,
            buyerEmail: matchedUser?.email ?? parsed.buyerEmail,
            buyerPhone: matchedUser?.phone ?? parsed.buyerPhone,
            quantity: parsed.quantity,
            unitPrice: parsed.unitPrice,
            totalAmount: parsed.totalAmount,
            paymentProofName: parsed.paymentProofName,
            paymentProofUrl: parsed.paymentProofUrl,
            status: parsed.status,
            createdAt: parsed.createdAt,
          );
        }),
      );

    // Load tickets
    final ticketRows = await client
        .from('tickets')
        .select()
        .order('created_at', ascending: false);
    _tickets
      ..clear()
      ..addAll(
        List<Map<String, dynamic>>.from(ticketRows).map(DigitalTicket.fromMap),
      );
  }

  void resetSession() {
    _demoRoleOverride = null;
    currentUserProfile = null;
    currentPartnerProfile = null;
    isInitialized = false;
    notifyListeners();
  }

  // ==================== ADMIN ACTIONS ====================

  Future<void> updateUserRole(String userId, UserRole newRole) async {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      _users[idx] = _users[idx].copyWith(role: newRole);
    }
    notifyListeners();

    try {
      await _client
          ?.from('profiles')
          .update({'role': newRole.value})
          .eq('id', userId);
    } catch (_) {}
  }

  Future<void> toggleUserActive(String userId) async {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final nextVal = !_users[idx].isActive;
    _users[idx] = _users[idx].copyWith(isActive: nextVal);
    notifyListeners();
  }

  Future<void> reviewPartner(String partnerId, PartnerStatus decision) async {
    final idx = _partners.indexWhere((p) => p.id == partnerId);
    if (idx != -1) {
      _partners[idx] = _partners[idx].copyWith(status: decision);
      if (currentPartnerProfile?.id == partnerId) {
        currentPartnerProfile = _partners[idx];
      }
    }
    notifyListeners();

    final client = _client;
    if (client == null || client.auth.currentSession == null) return;

    try {
      await client.rpc(
        'admin_review_partner',
        params: {
          'p_partner_id': partnerId,
          'p_decision': decision.value,
        },
      );
      await initializeForSession(forceRefresh: true);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('admin_review_partner error: $e');
      }
    }
  }

  Future<void> updateEventStatus(
    String eventId,
    EventPublishStatus status,
  ) async {
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx != -1) {
      _events[idx] = _events[idx].copyWith(status: status);
    }
    notifyListeners();

    try {
      await _client
          ?.from('events')
          .update({'status': status.value})
          .eq('id', eventId);
    } catch (_) {}
  }

  Future<void> deleteEvent(String eventId) async {
    _events.removeWhere((e) => e.id == eventId);
    notifyListeners();

    try {
      await _client?.from('events').delete().eq('id', eventId);
    } catch (_) {}
  }

  Future<void> verifyOrderPayment(
    String orderId, {
    required bool approve,
  }) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;

    final order = _orders[idx];
    final client = _client;

    if (client != null &&
        client.auth.currentSession != null &&
        _demoRoleOverride == null &&
        order.paymentId != null) {
      await client.rpc(
        'admin_review_payment',
        params: {
          'p_payment_id': order.paymentId,
          'p_decision': approve ? 'verified' : 'rejected',
        },
      );
      await initializeForSession(forceRefresh: true);
      return;
    }

    // Fallback / Demo Mode
    final newStatus = approve ? OrderStatus.paid : OrderStatus.rejected;
    _orders[idx] = order.copyWith(status: newStatus);

    if (approve) {
      final eIdx = _events.indexWhere((e) => e.id == order.eventId);
      final event = eIdx != -1 ? _events[eIdx] : null;
      if (eIdx != -1 && event != null) {
        final updatedTypes = event.ticketTypes.map((tt) {
          if (tt.id == order.ticketTypeId) {
            return tt.copyWith(soldCount: tt.soldCount + order.quantity);
          }
          return tt;
        }).toList();
        _events[eIdx] = event.copyWith(ticketTypes: updatedTypes);
      }

      final alreadyIssued = _tickets.any((t) => t.orderId == order.id);
      if (!alreadyIssued) {
        final newTickets = List<DigitalTicket>.generate(order.quantity, (i) {
          final seq = (i + 1).toString().padLeft(2, '0');
          final code =
              'ATV-${order.orderCode.replaceAll('EVT-', '').replaceAll('ATV-', '')}-$seq';
          return DigitalTicket(
            id: 'tkt-${DateTime.now().microsecondsSinceEpoch}-$i',
            ticketCode: code,
            orderId: order.id,
            orderCode: order.orderCode,
            eventId: order.eventId,
            buyerId: order.buyerId,
            eventTitle: order.eventTitle,
            eventDate: event?.date ?? 'Segera Hadir',
            eventLocation: event?.location ?? 'Jakarta',
            ticketTypeName: order.ticketTypeName,
            holderName: order.buyerName,
            holderEmail: order.buyerEmail,
            qrPayload:
                'ATVENT|$code|${order.orderCode}|${order.eventTitle}|${order.buyerName}',
            createdAt: DateTime.now(),
          );
        });
        _tickets.insertAll(0, newTickets);
      }
    }

    notifyListeners();
  }

  // ==================== PARTNER ACTIONS ====================

  Future<void> savePartnerProfile({
    required String organizationName,
    required String description,
    required String contactPhone,
    required String bankName,
    required String bankAccountNumber,
    required String bankAccountHolder,
  }) async {
    final existing = effectivePartner;
    final uid = _client?.auth.currentUser?.id ?? 'usr-partner-new';
    final email =
        currentUserProfile?.email ?? _client?.auth.currentUser?.email ?? '';

    if (existing != null) {
      final updated = existing.copyWith(
        organizationName: organizationName,
        description: description,
        contactPhone: contactPhone,
        bankName: bankName,
        bankAccountNumber: bankAccountNumber,
        bankAccountHolder: bankAccountHolder,
      );
      currentPartnerProfile = updated;
      final idx = _partners.indexWhere((p) => p.id == existing.id);
      if (idx != -1) _partners[idx] = updated;
      notifyListeners();

      try {
        await _client?.from('partners').update({
          'company_name': organizationName,
          'description': description,
          'contact_phone': contactPhone,
          'contact_email': email,
        }).eq('id', existing.id);
      } catch (_) {}
    } else {
      final created = PartnerProfile(
        id: 'prt-${DateTime.now().millisecondsSinceEpoch}',
        userId: uid,
        organizationName: organizationName,
        description: description,
        contactEmail: email,
        contactPhone: contactPhone,
        bankName: bankName,
        bankAccountNumber: bankAccountNumber,
        bankAccountHolder: bankAccountHolder,
        status: PartnerStatus.pending,
        createdAt: DateTime.now(),
      );
      currentPartnerProfile = created;
      _partners.insert(0, created);
      notifyListeners();

      try {
        final inserted = await _client
            ?.from('partners')
            .insert({
              'owner_id': uid,
              'company_name': organizationName,
              'description': description,
              'contact_email': email,
              'contact_phone': contactPhone,
              'status': 'pending',
            })
            .select()
            .single();
        if (inserted != null) {
          currentPartnerProfile = PartnerProfile.fromMap(inserted);
          notifyListeners();
        }
      } catch (_) {}
    }
  }

  Future<EventData> saveEvent({
    String? eventId,
    required String title,
    required String category,
    String interest = '',
    required String date,
    required String location,
    String address = '',
    required String description,
    String imageUrl = '',
    Uint8List? posterBytes,
    required EventPublishStatus status,
    int defaultTicketPrice = 100000,
    int defaultTicketQuota = 100,
    List<TicketType>? initialTicketTypes,
  }) async {
    final partner = effectivePartner;
    final partnerId = partner?.id ?? 'prt-1';
    final partnerName = partner?.organizationName ?? 'Mitra ATVENT';
    final effectiveImage = imageUrl.trim().isNotEmpty
        ? imageUrl.trim()
        : EventData.defaultPosterForCategory(category);
    final startUtc = _parseDateInput(date);
    final endUtc = startUtc.add(const Duration(hours: 4));

    if (eventId != null) {
      final idx = _events.indexWhere((e) => e.id == eventId);
      if (idx != -1) {
        final updated = _events[idx].copyWith(
          title: title,
          category: category,
          interest: interest,
          date: date,
          location: location,
          address: address,
          description: description,
          imageUrl: effectiveImage,
          posterBytes: posterBytes,
          status: status,
          icon: EventData.iconForCategory(category),
          colors: EventData.colorsForCategory(category),
          startDate: startUtc,
          endDate: endUtc,
        );
        _events[idx] = updated;
        notifyListeners();

        final payload = {
          'title': title,
          'category': category,
          'location': location,
          'address': address,
          'description': description,
          'thumbnail_url': effectiveImage,
          'start_date': startUtc.toIso8601String(),
          'end_date': endUtc.toIso8601String(),
          'status': status.value,
        };
        try {
          await _client?.from('events').update({
            ...payload,
            if (interest.isNotEmpty) 'interest': interest,
          }).eq('id', eventId);
        } catch (_) {
          try {
            await _client?.from('events').update(payload).eq('id', eventId);
          } catch (_) {}
        }

        return updated;
      }
    }

    final newId = 'evt-${DateTime.now().millisecondsSinceEpoch}';
    final ticketList = (initialTicketTypes != null &&
            initialTicketTypes.isNotEmpty)
        ? initialTicketTypes
            .asMap()
            .entries
            .map(
              (entry) => TicketType(
                id: 'tt-${DateTime.now().millisecondsSinceEpoch}-${entry.key}',
                eventId: newId,
                name: entry.value.name,
                description: entry.value.description,
                price: entry.value.price,
                quota: entry.value.quota,
              ),
            )
            .toList()
        : [
            TicketType(
              id: 'tt-${DateTime.now().millisecondsSinceEpoch}',
              eventId: newId,
              name: 'General Admission',
              description: 'Tiket masuk reguler.',
              price: defaultTicketPrice,
              quota: defaultTicketQuota,
            ),
          ];

    final minPrice = ticketList
        .map((t) => t.price)
        .reduce((a, b) => a < b ? a : b);

    final created = EventData(
      id: newId,
      partnerId: partnerId,
      partnerName: partnerName,
      title: title,
      category: category,
      interest: interest,
      date: date,
      location: location,
      address: address,
      price: formatRupiah(minPrice),
      description: description,
      imageUrl: effectiveImage,
      posterBytes: posterBytes,
      icon: EventData.iconForCategory(category),
      colors: EventData.colorsForCategory(category),
      status: status,
      ticketTypes: ticketList,
      startDate: startUtc,
      endDate: endUtc,
    );

    _events.insert(0, created);
    notifyListeners();

    final insertPayload = {
      'partner_id': partnerId,
      'title': title,
      'category': category,
      'location': location,
      'address': address,
      'description': description,
      'thumbnail_url': effectiveImage,
      'start_date': startUtc.toIso8601String(),
      'end_date': endUtc.toIso8601String(),
      'status': status.value,
    };

    try {
      Map<String, dynamic>? insertedEvent;
      try {
        insertedEvent = await _client
            ?.from('events')
            .insert({
              ...insertPayload,
              if (interest.isNotEmpty) 'interest': interest,
            })
            .select()
            .single();
      } catch (_) {
        insertedEvent = await _client
            ?.from('events')
            .insert(insertPayload)
            .select()
            .single();
      }

      if (insertedEvent != null) {
        final dbEventId = insertedEvent['id'].toString();
        await _client?.from('ticket_types').insert(
              ticketList
                  .map(
                    (t) => {
                      'event_id': dbEventId,
                      'name': t.name,
                      'description': t.description,
                      'price': t.price,
                      'quota': t.quota,
                    },
                  )
                  .toList(),
            );
        await initializeForSession(forceRefresh: true);
      }
    } catch (_) {}

    return created;
  }

  Future<void> saveTicketType({
    required String eventId,
    String? ticketTypeId,
    required String name,
    required String description,
    required int price,
    required int quota,
  }) async {
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return;

    final event = _events[idx];
    final updatedList = [...event.ticketTypes];

    if (ticketTypeId != null) {
      final tIdx = updatedList.indexWhere((t) => t.id == ticketTypeId);
      if (tIdx != -1) {
        updatedList[tIdx] = updatedList[tIdx].copyWith(
          name: name,
          description: description,
          price: price,
          quota: quota,
        );
      }
    } else {
      updatedList.add(
        TicketType(
          id: 'tt-${DateTime.now().millisecondsSinceEpoch}',
          eventId: eventId,
          name: name,
          description: description,
          price: price,
          quota: quota,
        ),
      );
    }

    final minPrice = updatedList.isNotEmpty
        ? updatedList.map((t) => t.price).reduce((a, b) => a < b ? a : b)
        : event.numericPrice;

    _events[idx] = event.copyWith(
      ticketTypes: updatedList,
      price: formatRupiah(minPrice),
    );
    notifyListeners();

    try {
      if (ticketTypeId != null) {
        await _client?.from('ticket_types').update({
          'name': name,
          'description': description,
          'price': price,
          'quota': quota,
        }).eq('id', ticketTypeId);
      } else {
        await _client?.from('ticket_types').insert({
          'event_id': eventId,
          'name': name,
          'description': description,
          'price': price,
          'quota': quota,
        });
        await initializeForSession(forceRefresh: true);
      }
    } catch (_) {}
  }

  Future<void> toggleTicketCheckIn(String ticketId) async {
    final idx = _tickets.indexWhere((t) => t.id == ticketId);
    if (idx == -1) return;
    final prevVal = _tickets[idx].isCheckedIn;
    final nextVal = !prevVal;
    _tickets[idx] = _tickets[idx].copyWith(isCheckedIn: nextVal);
    notifyListeners();

    final client = _client;
    if (client != null &&
        client.auth.currentSession != null &&
        _demoRoleOverride == null) {
      try {
        await client
            .from('tickets')
            .update({
              'is_checked_in': nextVal,
              'checked_in_at':
                  nextVal ? DateTime.now().toIso8601String() : null,
            })
            .eq('id', ticketId)
            .select()
            .single();
      } catch (e) {
        _tickets[idx] = _tickets[idx].copyWith(isCheckedIn: prevVal);
        notifyListeners();
        rethrow;
      }
    }
  }

  // ==================== STORAGE & BUYER ACTIONS ====================

  Future<String?> uploadFileToBucket({
    required String bucket,
    required Uint8List bytes,
    required String fileName,
    bool returnStoragePathOnly = false,
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final objectPath =
        '${user.id}/${DateTime.now().millisecondsSinceEpoch}_$safeName';

    try {
      await client.storage.from(bucket).uploadBinary(
            objectPath,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );
      if (returnStoragePathOnly) return objectPath;
      return client.storage.from(bucket).getPublicUrl(objectPath);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Storage upload failed ($bucket): $e');
      }
      return null;
    }
  }

  Future<OrderRecord> submitBuyerOrder({
    required String orderCode,
    required EventData event,
    required TicketType ticketType,
    required int quantity,
    Map<TicketType, int>? selectedItems,
    required String buyerName,
    required String buyerEmail,
    required String buyerPhone,
    required String proofFileName,
    Uint8List? proofBytes,
  }) async {
    final itemsMap = (selectedItems != null && selectedItems.isNotEmpty)
        ? selectedItems
        : {ticketType: quantity};
    final totalQty = itemsMap.values.fold<int>(0, (s, q) => s + q);
    final totalAmt = itemsMap.entries
        .fold<int>(0, (s, e) => s + (e.key.price * e.value));
    final summaryLabel = itemsMap.entries
        .map((e) => '${e.value}x ${e.key.name}')
        .join(', ');

    final client = _client;
    final user = client?.auth.currentUser;
    final isRealSupabase = client != null &&
        user != null &&
        _demoRoleOverride == null &&
        itemsMap.keys.every(
          (t) => !t.id.startsWith('tt-') && !t.id.startsWith('default-'),
        );

    if (isRealSupabase) {
      // 1. Reserve ticket & create order via RPC
      final rpcRes = await client.rpc(
        'create_ticket_order',
        params: {
          'p_items': itemsMap.entries
              .map(
                (e) => {
                  'ticket_type_id': e.key.id,
                  'quantity': e.value,
                },
              )
              .toList(),
        },
      );

      String? createdOrderId;
      String? createdOrderCode;
      int createdTotal = totalAmt;

      if (rpcRes is List && rpcRes.isNotEmpty) {
        final row = Map<String, dynamic>.from(rpcRes.first as Map);
        createdOrderId = row['created_order_id']?.toString();
        createdOrderCode = row['created_order_code']?.toString();
        createdTotal = (row['created_total_amount'] as num?)?.toInt() ??
            createdTotal;
      }

      if (createdOrderId != null) {
        // 2. Upload proof to private payment-proofs/<uid>/<file>
        final proofPath = proofBytes != null
            ? await uploadFileToBucket(
                bucket: 'payment-proofs',
                bytes: proofBytes,
                fileName: proofFileName,
                returnStoragePathOnly: true,
              )
            : '${user.id}/$proofFileName';

        if (proofPath != null) {
          await client.rpc(
            'submit_payment_proof',
            params: {
              'p_order_id': createdOrderId,
              'p_proof_url': proofPath,
            },
          );
        }

        await initializeForSession(forceRefresh: true);
        return _orders.firstWhere(
          (o) => o.id == createdOrderId,
          orElse: () => OrderRecord(
            id: createdOrderId!,
            orderCode: createdOrderCode ?? orderCode,
            buyerId: user.id,
            eventId: event.id,
            ticketTypeId: ticketType.id,
            eventTitle: event.title,
            ticketTypeName: summaryLabel,
            buyerName: buyerName,
            buyerEmail: buyerEmail,
            buyerPhone: buyerPhone,
            quantity: totalQty,
            unitPrice: ticketType.price,
            totalAmount: createdTotal,
            paymentProofName: proofFileName,
            paymentProofUrl: proofPath,
            status: OrderStatus.waitingVerification,
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    // Fallback / Demo Mode
    final buyerId = user?.id ?? 'usr-buyer-1';

    final record = OrderRecord(
      id: 'ord-${DateTime.now().millisecondsSinceEpoch}',
      orderCode: orderCode,
      buyerId: buyerId,
      eventId: event.id,
      ticketTypeId: ticketType.id,
      eventTitle: event.title,
      ticketTypeName: summaryLabel,
      buyerName: buyerName,
      buyerEmail: buyerEmail,
      buyerPhone: buyerPhone,
      quantity: totalQty,
      unitPrice: ticketType.price,
      totalAmount: totalAmt,
      paymentProofName: proofFileName,
      paymentProofBytes: proofBytes,
      status: OrderStatus.waitingVerification,
      createdAt: DateTime.now(),
    );

    _orders.insert(0, record);
    notifyListeners();
    return record;
  }
}
