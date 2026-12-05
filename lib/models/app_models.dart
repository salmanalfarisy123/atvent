import '../utils/formatters.dart';

enum UserRole {
  admin('admin', 'Admin'),
  partner('partner', 'Partner'),
  buyer('user', 'Buyer');

  final String value;
  final String label;

  const UserRole(this.value, this.label);

  static UserRole fromString(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'admin':
        return UserRole.admin;
      case 'partner':
        return UserRole.partner;
      default:
        return UserRole.buyer;
    }
  }
}

enum PartnerStatus {
  pending('pending', 'Menunggu Persetujuan'),
  approved('approved', 'Disetujui'),
  rejected('rejected', 'Ditolak');

  final String value;
  final String label;

  const PartnerStatus(this.value, this.label);

  static PartnerStatus fromString(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'approved':
        return PartnerStatus.approved;
      case 'rejected':
        return PartnerStatus.rejected;
      default:
        return PartnerStatus.pending;
    }
  }
}

enum EventPublishStatus {
  draft('draft', 'Draft'),
  published('published', 'Dipublikasikan'),
  cancelled('cancelled', 'Dibatalkan'),
  completed('completed', 'Selesai');

  final String value;
  final String label;

  const EventPublishStatus(this.value, this.label);

  static EventPublishStatus fromString(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'draft':
        return EventPublishStatus.draft;
      case 'cancelled':
      case 'archived':
        return EventPublishStatus.cancelled;
      case 'completed':
        return EventPublishStatus.completed;
      default:
        return EventPublishStatus.published;
    }
  }
}

enum OrderStatus {
  pendingPayment('pending_payment', 'Menunggu Pembayaran'),
  waitingVerification('waiting_verification', 'Menunggu Verifikasi'),
  paid('paid', 'Terverifikasi'),
  rejected('rejected', 'Ditolak'),
  cancelled('cancelled', 'Dibatalkan'),
  expired('expired', 'Kedaluwarsa');

  final String value;
  final String label;

  const OrderStatus(this.value, this.label);

  static OrderStatus fromString(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'waiting_verification':
        return OrderStatus.waitingVerification;
      case 'paid':
        return OrderStatus.paid;
      case 'rejected':
        return OrderStatus.rejected;
      case 'cancelled':
        return OrderStatus.cancelled;
      case 'expired':
        return OrderStatus.expired;
      default:
        return OrderStatus.pendingPayment;
    }
  }
}

class AppUserProfile {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;

  const AppUserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  AppUserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    UserRole? role,
    bool? isActive,
  }) {
    return AppUserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }

  factory AppUserProfile.fromMap(Map<String, dynamic> map) {
    return AppUserProfile(
      id: map['id']?.toString() ?? '',
      fullName: map['full_name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      role: UserRole.fromString(map['role']?.toString()),
      isActive: map['is_active'] as bool? ?? true,
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class PartnerProfile {
  final String id;
  final String userId;
  final String organizationName;
  final String description;
  final String contactEmail;
  final String contactPhone;
  final String bankName;
  final String bankAccountNumber;
  final String bankAccountHolder;
  final PartnerStatus status;
  final DateTime createdAt;

  const PartnerProfile({
    required this.id,
    required this.userId,
    required this.organizationName,
    required this.description,
    this.contactEmail = '',
    required this.contactPhone,
    this.bankName = '',
    this.bankAccountNumber = '',
    this.bankAccountHolder = '',
    required this.status,
    required this.createdAt,
  });

  PartnerProfile copyWith({
    String? organizationName,
    String? description,
    String? contactEmail,
    String? contactPhone,
    String? bankName,
    String? bankAccountNumber,
    String? bankAccountHolder,
    PartnerStatus? status,
  }) {
    return PartnerProfile(
      id: id,
      userId: userId,
      organizationName: organizationName ?? this.organizationName,
      description: description ?? this.description,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankAccountHolder: bankAccountHolder ?? this.bankAccountHolder,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  factory PartnerProfile.fromMap(Map<String, dynamic> map) {
    return PartnerProfile(
      id: map['id']?.toString() ?? '',
      userId: map['owner_id']?.toString() ?? map['user_id']?.toString() ?? '',
      organizationName: map['company_name']?.toString() ??
          map['organization_name']?.toString() ??
          'Partner ATVENT',
      description: map['description']?.toString() ?? '',
      contactEmail: map['contact_email']?.toString() ?? '',
      contactPhone: map['contact_phone']?.toString() ?? '',
      bankName: map['bank_name']?.toString() ?? '',
      bankAccountNumber: map['bank_account_number']?.toString() ?? '',
      bankAccountHolder: map['bank_account_holder']?.toString() ?? '',
      status: PartnerStatus.fromString(map['status']?.toString()),
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class TicketType {
  final String id;
  final String eventId;
  final String name;
  final String description;
  final int price;
  final int quota;
  final int soldCount;
  final int reservedCount;

  const TicketType({
    required this.id,
    required this.eventId,
    required this.name,
    required this.description,
    required this.price,
    required this.quota,
    this.soldCount = 0,
    this.reservedCount = 0,
  });

  int get available => (quota - soldCount - reservedCount).clamp(0, quota);
  String get formattedPrice => formatRupiah(price);

  TicketType copyWith({
    String? name,
    String? description,
    int? price,
    int? quota,
    int? soldCount,
    int? reservedCount,
  }) {
    return TicketType(
      id: id,
      eventId: eventId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      quota: quota ?? this.quota,
      soldCount: soldCount ?? this.soldCount,
      reservedCount: reservedCount ?? this.reservedCount,
    );
  }

  factory TicketType.fromMap(Map<String, dynamic> map) {
    return TicketType(
      id: map['id']?.toString() ?? '',
      eventId: map['event_id']?.toString() ?? '',
      name: map['name']?.toString() ?? 'General Admission',
      description: map['description']?.toString() ?? '',
      price: (map['price'] as num?)?.toInt() ??
          (double.tryParse(map['price']?.toString() ?? '')?.round() ?? 0),
      quota: (map['quota'] as num?)?.toInt() ?? 100,
      soldCount:
          (map['sold'] as num?)?.toInt() ?? (map['sold_count'] as num?)?.toInt() ?? 0,
      reservedCount: (map['reserved'] as num?)?.toInt() ?? 0,
    );
  }
}

class OrderRecord {
  final String id;
  final String? paymentId;
  final String orderCode;
  final String buyerId;
  final String eventId;
  final String ticketTypeId;
  final String eventTitle;
  final String ticketTypeName;
  final String buyerName;
  final String buyerEmail;
  final String buyerPhone;
  final int quantity;
  final int unitPrice;
  final int totalAmount;
  final String? paymentProofName;
  final String? paymentProofUrl;
  final OrderStatus status;
  final DateTime createdAt;

  const OrderRecord({
    required this.id,
    this.paymentId,
    required this.orderCode,
    required this.buyerId,
    required this.eventId,
    required this.ticketTypeId,
    required this.eventTitle,
    required this.ticketTypeName,
    required this.buyerName,
    required this.buyerEmail,
    required this.buyerPhone,
    required this.quantity,
    required this.unitPrice,
    required this.totalAmount,
    this.paymentProofName,
    this.paymentProofUrl,
    required this.status,
    required this.createdAt,
  });

  OrderRecord copyWith({
    String? paymentId,
    OrderStatus? status,
    String? paymentProofName,
    String? paymentProofUrl,
  }) {
    return OrderRecord(
      id: id,
      paymentId: paymentId ?? this.paymentId,
      orderCode: orderCode,
      buyerId: buyerId,
      eventId: eventId,
      ticketTypeId: ticketTypeId,
      eventTitle: eventTitle,
      ticketTypeName: ticketTypeName,
      buyerName: buyerName,
      buyerEmail: buyerEmail,
      buyerPhone: buyerPhone,
      quantity: quantity,
      unitPrice: unitPrice,
      totalAmount: totalAmount,
      paymentProofName: paymentProofName ?? this.paymentProofName,
      paymentProofUrl: paymentProofUrl ?? this.paymentProofUrl,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  factory OrderRecord.fromMap(Map<String, dynamic> map) {
    return OrderRecord(
      id: map['id']?.toString() ?? '',
      paymentId: map['payment_id']?.toString(),
      orderCode: map['order_code']?.toString() ?? '-',
      buyerId: map['user_id']?.toString() ?? map['buyer_id']?.toString() ?? '',
      eventId: map['event_id']?.toString() ?? '',
      ticketTypeId: map['ticket_type_id']?.toString() ?? '',
      eventTitle: map['event_title']?.toString() ?? 'Event ATVENT',
      ticketTypeName:
          map['ticket_type_name']?.toString() ?? 'General Admission',
      buyerName: map['buyer_name']?.toString() ?? '-',
      buyerEmail: map['buyer_email']?.toString() ?? '-',
      buyerPhone: map['buyer_phone']?.toString() ?? '-',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (map['unit_price'] as num?)?.toInt() ?? 0,
      totalAmount: (map['total_amount'] as num?)?.toInt() ??
          (double.tryParse(map['total_amount']?.toString() ?? '')?.round() ?? 0),
      paymentProofName: map['payment_proof_name']?.toString(),
      paymentProofUrl: map['payment_proof_url']?.toString(),
      status: OrderStatus.fromString(map['status']?.toString()),
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class DigitalTicket {
  final String id;
  final String ticketCode;
  final String orderId;
  final String orderCode;
  final String eventId;
  final String buyerId;
  final String eventTitle;
  final String eventDate;
  final String eventLocation;
  final String ticketTypeName;
  final String holderName;
  final String holderEmail;
  final String qrPayload;
  final bool isCheckedIn;
  final DateTime createdAt;

  const DigitalTicket({
    required this.id,
    required this.ticketCode,
    required this.orderId,
    this.orderCode = '',
    required this.eventId,
    required this.buyerId,
    required this.eventTitle,
    required this.eventDate,
    required this.eventLocation,
    required this.ticketTypeName,
    required this.holderName,
    this.holderEmail = '',
    required this.qrPayload,
    this.isCheckedIn = false,
    required this.createdAt,
  });

  DigitalTicket copyWith({bool? isCheckedIn}) {
    return DigitalTicket(
      id: id,
      ticketCode: ticketCode,
      orderId: orderId,
      orderCode: orderCode,
      eventId: eventId,
      buyerId: buyerId,
      eventTitle: eventTitle,
      eventDate: eventDate,
      eventLocation: eventLocation,
      ticketTypeName: ticketTypeName,
      holderName: holderName,
      holderEmail: holderEmail,
      qrPayload: qrPayload,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      createdAt: createdAt,
    );
  }

  factory DigitalTicket.fromMap(Map<String, dynamic> map) {
    return DigitalTicket(
      id: map['id']?.toString() ?? '',
      ticketCode: map['ticket_code']?.toString() ?? '',
      orderId: map['order_id']?.toString() ?? '',
      orderCode: map['order_code']?.toString() ?? '',
      eventId: map['event_id']?.toString() ?? '',
      buyerId: map['buyer_id']?.toString() ?? '',
      eventTitle: map['event_title']?.toString() ?? '',
      eventDate: map['event_date']?.toString() ?? '',
      eventLocation: map['event_location']?.toString() ?? '',
      ticketTypeName: map['ticket_type_name']?.toString() ?? 'Reguler',
      holderName: map['holder_name']?.toString() ?? '',
      holderEmail: map['holder_email']?.toString() ?? '',
      qrPayload:
          map['qr_payload']?.toString() ?? map['ticket_code']?.toString() ?? '',
      isCheckedIn: map['is_checked_in'] as bool? ?? false,
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
