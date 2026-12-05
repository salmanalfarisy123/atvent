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
    if (uid == null) return List.unmodifiable(_orders);
    return _orders.where((o) => o.buyerId == uid).toList();
  }

  List<DigitalTicket> get buyerTickets {
    if (_demoRoleOverride == UserRole.buyer) {
      return List.unmodifiable(_tickets);
    }
    final uid = _client?.auth.currentUser?.id;
    if (uid == null) return List.unmodifiable(_tickets);
    return _tickets.where((t) => t.buyerId == uid).toList();
  }

  void setDemoRole(UserRole? role) {
    _demoRoleOverride = role;
    if (role == UserRole.partner &&
        currentPartnerProfile == null &&
        _partners.isNotEmpty) {
      currentPartnerProfile = _partners.first;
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
        contactPhone: '081234567890',
        status: PartnerStatus.approved,
        createdAt: DateTime.now().subtract(const Duration(days: 38)),
      ),
      PartnerProfile(
        id: 'prt-2',
        userId: 'usr-partner-2',
        organizationName: 'Ruang Kreasi Studio',
        description: 'Penyelenggara workshop desain dan talkshow kreatif.',
        contactPhone: '081398765432',
        status: PartnerStatus.approved,
        createdAt: DateTime.now().subtract(const Duration(days: 22)),
      ),
      PartnerProfile(
        id: 'prt-3',
        userId: 'usr-partner-3',
        organizationName: 'Senja Organizer',
        description: 'Komunitas penyelenggara festival musik dan pameran seni.',
        contactPhone: '085611223344',
        status: PartnerStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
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

  String _formatDateLabel(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return 'Segera Hadir';
    final dt = DateTime.tryParse(isoDate)?.toLocal();
    if (dt == null) return isoDate;
    const months = [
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  Future<void> initializeForSession({bool forceRefresh = false}) async {
    if (isInitialized && !forceRefresh) return;

    isSyncing = true;
    notifyListeners();

    final client = _client;
    final authUser = client?.auth.currentUser;

    try {
      if (client != null && authUser != null) {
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
      }

      if (client != null) {
        await _syncFromSupabase(client, authUser);
        usingFallbackData = false;
        lastSyncNote = null;
      }
    } catch (e) {
      usingFallbackData = true;
      lastSyncNote = 'Sinkronisasi sebagian menggunakan data lokal: $e';
      if (kDebugMode) {
        debugPrint('AppRepository sync note: $e');
      }
    } finally {
      isInitialized = true;
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncFromSupabase(SupabaseClient client, User? authUser) async {
    // 1. Load partner record if signed in
    if (authUser != null) {
      final ownPartner = await client
          .from('partners')
          .select()
          .eq('owner_id', authUser.id)
          .maybeSingle();
      if (ownPartner != null) {
        currentPartnerProfile = PartnerProfile.fromMap(ownPartner);
      }
    }

    // 2. Load partners (visible to admin or partner)
    try {
      final partnersRows = await client.from('partners').select();
      if (partnersRows.isNotEmpty) {
        _partners
          ..clear()
          ..addAll(
            List<Map<String, dynamic>>.from(partnersRows)
                .map(PartnerProfile.fromMap),
          );
      }
    } catch (_) {}

    // 3. Load profiles if admin
    if (currentUserProfile?.role == UserRole.admin) {
      try {
        final profileRows = await client.from('profiles').select();
        if (profileRows.isNotEmpty) {
          _users
            ..clear()
            ..addAll(
              List<Map<String, dynamic>>.from(profileRows)
                  .map(AppUserProfile.fromMap),
            );
        }
      } catch (_) {}
    }

    // 4. Load events & ticket_types (publicly readable for published events!)
    final eventRows = await client.from('events').select();
    final ticketTypeRows = await client.from('ticket_types').select();
    if (eventRows.isNotEmpty) {
      final ttList = List<Map<String, dynamic>>.from(ticketTypeRows)
          .map(TicketType.fromMap)
          .toList();
      final partnerMap = {for (final p in _partners) p.id: p.organizationName};

      final dbEvents = List<Map<String, dynamic>>.from(eventRows).map((row) {
        final eid = row['id']?.toString() ?? '';
        final pid = row['partner_id']?.toString() ?? '';
        final cat = row['category']?.toString() ?? 'Festival';
        final matchingTypes = ttList.where((t) => t.eventId == eid).toList();
        final minPrice = matchingTypes.isNotEmpty
            ? matchingTypes.map((t) => t.price).reduce((a, b) => a < b ? a : b)
            : 100000;
        final thumb = row['thumbnail_url']?.toString() ?? '';

        return EventData(
          id: eid,
          partnerId: pid,
          partnerName: partnerMap[pid] ?? 'Mitra ATVENT',
          title: row['title']?.toString() ?? 'Event ATVENT',
          category: cat,
          date: _formatDateLabel(row['start_date']?.toString()),
          location: row['location']?.toString() ?? 'Jakarta',
          price: formatRupiah(minPrice),
          description: row['description']?.toString() ?? '',
          imageUrl: thumb.isNotEmpty
              ? thumb
              : EventData.defaultPosterForCategory(cat),
          icon: EventData.iconForCategory(cat),
          colors: EventData.colorsForCategory(cat),
          status: EventPublishStatus.fromString(row['status']?.toString()),
          ticketTypes: matchingTypes,
        );
      }).toList();

      // Merge DB events first so live Supabase events appear alongside catalog
      final dbIds = dbEvents.map((e) => e.id).toSet();
      final remainingDefaults =
          events.where((e) => !dbIds.contains(e.id)).toList();
      _events
        ..clear()
        ..addAll(dbEvents)
        ..addAll(remainingDefaults);
    }

    if (authUser == null) return;

    // 5. Load orders + order_items + payments
    try {
      final orderRows = await client
          .from('orders')
          .select('*, order_items(*), payments(*)')
          .order('created_at', ascending: false);

      final userMap = {for (final u in _users) u.id: u};
      final ttMap = {
        for (final e in _events)
          for (final tt in e.ticketTypes) tt.id: e,
      };

      final parsedOrders = <OrderRecord>[];
      for (final row in List<Map<String, dynamic>>.from(orderRows)) {
        final items = List<Map<String, dynamic>>.from(
          row['order_items'] as List? ?? const [],
        );
        final firstItem = items.isNotEmpty ? items.first : null;
        final ttId = firstItem?['ticket_type_id']?.toString() ?? '';
        final matchedEvent = ttMap[ttId];

        final paymentsList = row['payments'] is List
            ? List<Map<String, dynamic>>.from(row['payments'] as List)
            : (row['payments'] is Map
                ? [Map<String, dynamic>.from(row['payments'] as Map)]
                : <Map<String, dynamic>>[]);
        final firstPayment = paymentsList.isNotEmpty ? paymentsList.first : null;

        final uid = row['user_id']?.toString() ?? '';
        final buyer = userMap[uid];

        parsedOrders.add(
          OrderRecord(
            id: row['id']?.toString() ?? '',
            paymentId: firstPayment?['id']?.toString(),
            orderCode: row['order_code']?.toString() ?? '-',
            buyerId: uid,
            eventId: matchedEvent?.id ?? '',
            ticketTypeId: ttId,
            eventTitle: matchedEvent?.title ?? 'Event ATVENT',
            ticketTypeName:
                firstItem?['ticket_name']?.toString() ?? 'Tiket Event',
            buyerName: buyer?.fullName ??
                (uid == authUser.id
                    ? (currentUserProfile?.fullName ?? 'Saya')
                    : 'Pembeli ATVENT'),
            buyerEmail: buyer?.email ??
                (uid == authUser.id ? (authUser.email ?? '-') : '-'),
            buyerPhone: buyer?.phone ?? '-',
            quantity: (firstItem?['quantity'] as num?)?.toInt() ?? 1,
            unitPrice: (firstItem?['price'] as num?)?.toInt() ?? 0,
            totalAmount: (row['total_amount'] as num?)?.round() ?? 0,
            paymentProofName: firstPayment?['proof_url']
                ?.toString()
                .split('/')
                .last,
            paymentProofUrl: firstPayment?['proof_url']?.toString(),
            status: OrderStatus.fromString(row['status']?.toString()),
            createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                DateTime.now(),
          ),
        );
      }

      _orders
        ..clear()
        ..addAll(parsedOrders);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Orders sync note: $e');
      }
    }

    // 6. Load digital tickets
    try {
      final ticketRows = await client
          .from('tickets')
          .select()
          .order('created_at', ascending: false);
      _tickets
        ..clear()
        ..addAll(
          List<Map<String, dynamic>>.from(ticketRows)
              .map(DigitalTicket.fromMap),
        );
    } catch (_) {}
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

    try {
      await _client?.rpc(
        'admin_review_partner',
        params: {'p_partner_id': partnerId, 'p_decision': decision.value},
      );
      await initializeForSession(forceRefresh: true);
    } catch (_) {}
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

    // If connected to Supabase and order has a paymentId, call official RPC!
    if (_client?.auth.currentSession != null && order.paymentId != null) {
      try {
        await _client!.rpc(
          'admin_review_payment',
          params: {
            'p_payment_id': order.paymentId,
            'p_decision': approve ? 'verified' : 'rejected',
          },
        );
        await initializeForSession(forceRefresh: true);
        return;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('RPC admin_review_payment error: $e');
        }
      }
    }

    // Fallback / Demo mode update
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
        }).eq('id', existing.id);
      } catch (_) {}
    } else {
      final uid = _client?.auth.currentUser?.id ?? 'usr-partner-new';
      final email = _client?.auth.currentUser?.email ?? '';
      final created = PartnerProfile(
        id: 'prt-${DateTime.now().millisecondsSinceEpoch}',
        userId: uid,
        organizationName: organizationName,
        description: description,
        contactEmail: email,
        contactPhone: contactPhone,
        status: PartnerStatus.pending,
        createdAt: DateTime.now(),
      );
      currentPartnerProfile = created;
      _partners.insert(0, created);
      notifyListeners();

      try {
        await _client?.from('partners').insert({
          'owner_id': uid,
          'company_name': organizationName,
          'description': description,
          'contact_email': email,
          'contact_phone': contactPhone,
          'status': 'pending',
        });
        await initializeForSession(forceRefresh: true);
      } catch (_) {}
    }
  }

  Future<EventData> saveEvent({
    String? eventId,
    required String title,
    required String category,
    required String date,
    required String location,
    required String description,
    String imageUrl = '',
    required EventPublishStatus status,
    int defaultTicketPrice = 100000,
    int defaultTicketQuota = 100,
  }) async {
    final partner = effectivePartner;
    final partnerId = partner?.id ?? 'prt-1';
    final partnerName = partner?.organizationName ?? 'Mitra ATVENT';
    final effectiveImage = imageUrl.trim().isNotEmpty
        ? imageUrl.trim()
        : EventData.defaultPosterForCategory(category);

    final parsedStart = DateTime.tryParse(date) ??
        DateTime.now().add(const Duration(days: 30));
    final parsedEnd = parsedStart.add(const Duration(hours: 6));

    if (eventId != null) {
      final idx = _events.indexWhere((e) => e.id == eventId);
      if (idx != -1) {
        final updated = _events[idx].copyWith(
          title: title,
          category: category,
          date: date,
          location: location,
          description: description,
          imageUrl: effectiveImage,
          status: status,
          icon: EventData.iconForCategory(category),
          colors: EventData.colorsForCategory(category),
        );
        _events[idx] = updated;
        notifyListeners();

        try {
          await _client?.from('events').update({
            'title': title,
            'category': category,
            'location': location,
            'description': description,
            'thumbnail_url': effectiveImage,
            'status': status.value,
          }).eq('id', eventId);
        } catch (_) {}

        return updated;
      }
    }

    final newId = 'evt-${DateTime.now().millisecondsSinceEpoch}';
    final initialTicket = TicketType(
      id: 'tt-${DateTime.now().millisecondsSinceEpoch}',
      eventId: newId,
      name: 'General Admission',
      description: 'Tiket masuk reguler.',
      price: defaultTicketPrice,
      quota: defaultTicketQuota,
    );

    final created = EventData(
      id: newId,
      partnerId: partnerId,
      partnerName: partnerName,
      title: title,
      category: category,
      date: date,
      location: location,
      price: formatRupiah(defaultTicketPrice),
      description: description,
      imageUrl: effectiveImage,
      icon: EventData.iconForCategory(category),
      colors: EventData.colorsForCategory(category),
      status: status,
      ticketTypes: [initialTicket],
    );

    _events.insert(0, created);
    notifyListeners();

    try {
      final insertedEvent = await _client
          ?.from('events')
          .insert({
            'partner_id': partnerId,
            'title': title,
            'category': category,
            'location': location,
            'address': '$location, Indonesia',
            'description': description,
            'thumbnail_url': effectiveImage,
            'start_date': parsedStart.toUtc().toIso8601String(),
            'end_date': parsedEnd.toUtc().toIso8601String(),
            'status': status.value,
          })
          .select()
          .single();

      if (insertedEvent != null) {
        final dbEventId = insertedEvent['id'].toString();
        await _client?.from('ticket_types').insert({
          'event_id': dbEventId,
          'name': initialTicket.name,
          'description': initialTicket.description,
          'price': initialTicket.price,
          'quota': initialTicket.quota,
        });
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
      }
      await initializeForSession(forceRefresh: true);
    } catch (_) {}
  }

  Future<void> toggleTicketCheckIn(String ticketId) async {
    final idx = _tickets.indexWhere((t) => t.id == ticketId);
    if (idx == -1) return;
    final nextVal = !_tickets[idx].isCheckedIn;
    _tickets[idx] = _tickets[idx].copyWith(isCheckedIn: nextVal);
    notifyListeners();

    try {
      await _client?.from('tickets').update({
        'is_checked_in': nextVal,
        'checked_in_at': nextVal ? DateTime.now().toIso8601String() : null,
      }).eq('id', ticketId);
    } catch (_) {}
  }

  // ==================== STORAGE & BUYER ACTIONS ====================

  Future<String?> uploadFileToBucket({
    required String bucket,
    required Uint8List bytes,
    required String fileName,
    bool userScopedPath = false,
    bool returnPublicUrl = true,
  }) async {
    final client = _client;
    final session = client?.auth.currentSession;
    if (client == null || session == null) return null;

    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final prefix = userScopedPath ? '${session.user.id}/' : '';
    final objectPath = '$prefix${DateTime.now().millisecondsSinceEpoch}_$safeName';

    try {
      await client.storage.from(bucket).uploadBinary(
            objectPath,
            bytes,
            fileOptions: const FileOptions(upsert: false),
          );
      return returnPublicUrl
          ? client.storage.from(bucket).getPublicUrl(objectPath)
          : objectPath;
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
    required String buyerName,
    required String buyerEmail,
    required String buyerPhone,
    required String proofFileName,
    Uint8List? proofBytes,
  }) async {
    final client = _client;
    final session = client?.auth.currentSession;
    final buyerId = session?.user.id ?? 'usr-buyer-1';
    final total = ticketType.price * quantity;

    // 1. If authenticated with Supabase & real UUID ticket_type_id, run live RPCs!
    if (client != null && session != null && ticketType.id.length > 10) {
      try {
        final orderRes = await client.rpc(
          'create_ticket_order',
          params: {
            'p_items': [
              {'ticket_type_id': ticketType.id, 'quantity': quantity},
            ],
          },
        );
        final createdList = List<Map<String, dynamic>>.from(orderRes as List);
        if (createdList.isNotEmpty) {
          final created = createdList.first;
          final dbOrderId = created['created_order_id'].toString();
          final dbOrderCode = created['created_order_code'].toString();

          String proofPath = '${session.user.id}/$dbOrderCode-$proofFileName';
          if (proofBytes != null) {
            final uploadedPath = await uploadFileToBucket(
              bucket: 'payment-proofs',
              bytes: proofBytes,
              fileName: '$dbOrderCode-$proofFileName',
              userScopedPath: true,
              returnPublicUrl: false,
            );
            if (uploadedPath != null) proofPath = uploadedPath;
          }

          await client.rpc(
            'submit_payment_proof',
            params: {'p_order_id': dbOrderId, 'p_proof_url': proofPath},
          );

          await initializeForSession(forceRefresh: true);
          return _orders.firstWhere(
            (o) => o.id == dbOrderId,
            orElse: () => OrderRecord(
              id: dbOrderId,
              orderCode: dbOrderCode,
              buyerId: buyerId,
              eventId: event.id,
              ticketTypeId: ticketType.id,
              eventTitle: event.title,
              ticketTypeName: ticketType.name,
              buyerName: buyerName,
              buyerEmail: buyerEmail,
              buyerPhone: buyerPhone,
              quantity: quantity,
              unitPrice: ticketType.price,
              totalAmount: total,
              paymentProofName: proofFileName,
              paymentProofUrl: proofPath,
              status: OrderStatus.waitingVerification,
              createdAt: DateTime.now(),
            ),
          );
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Supabase order RPC note: $e');
        }
      }
    }

    // 2. Local / Demo mode fallback
    final record = OrderRecord(
      id: 'ord-${DateTime.now().millisecondsSinceEpoch}',
      orderCode: orderCode,
      buyerId: buyerId,
      eventId: event.id,
      ticketTypeId: ticketType.id,
      eventTitle: event.title,
      ticketTypeName: ticketType.name,
      buyerName: buyerName,
      buyerEmail: buyerEmail,
      buyerPhone: buyerPhone,
      quantity: quantity,
      unitPrice: ticketType.price,
      totalAmount: total,
      paymentProofName: proofFileName,
      status: OrderStatus.waitingVerification,
      createdAt: DateTime.now(),
    );

    _orders.insert(0, record);
    notifyListeners();
    return record;
  }
}
