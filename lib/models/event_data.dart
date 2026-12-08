import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../utils/formatters.dart';
import 'app_models.dart';

class EventData {
  final String id;
  final String partnerId;
  final String partnerName;
  final String title;
  final String category;
  final String interest;
  final String date;
  final String location;
  final String address;
  final String price;
  final String description;
  final String imageUrl;
  final Uint8List? posterBytes;
  final IconData icon;
  final List<Color> colors;
  final EventPublishStatus status;
  final List<TicketType> ticketTypes;
  final DateTime? startDate;
  final DateTime? endDate;

  const EventData({
    this.id = '',
    this.partnerId = '',
    this.partnerName = 'Mitra ATVENT',
    required this.title,
    required this.category,
    this.interest = '',
    required this.date,
    required this.location,
    this.address = '',
    required this.price,
    required this.description,
    this.imageUrl = '',
    this.posterBytes,
    required this.icon,
    required this.colors,
    this.status = EventPublishStatus.published,
    this.ticketTypes = const [],
    this.startDate,
    this.endDate,
  });

  int get numericPrice {
    if (ticketTypes.isNotEmpty) {
      final minPrice = ticketTypes
          .map((t) => t.price)
          .reduce((a, b) => a < b ? a : b);
      return minPrice;
    }
    return parseRupiah(price);
  }

  String get displayPrice =>
      ticketTypes.isNotEmpty ? formatRupiah(numericPrice) : price;

  int get totalQuota =>
      ticketTypes.fold<int>(0, (sum, item) => sum + item.quota);

  int get totalSold =>
      ticketTypes.fold<int>(0, (sum, item) => sum + item.soldCount);

  String get dayNumber {
    final parts = date.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : '--';
  }

  String get monthShort {
    final parts = date.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts[1].toUpperCase() : '';
  }

  String get yearLabel {
    final parts = date.trim().split(RegExp(r'\s+'));
    return parts.length > 2 ? parts[2] : '';
  }

  EventData copyWith({
    String? id,
    String? partnerId,
    String? partnerName,
    String? title,
    String? category,
    String? interest,
    String? date,
    String? location,
    String? address,
    String? price,
    String? description,
    String? imageUrl,
    Uint8List? posterBytes,
    IconData? icon,
    List<Color>? colors,
    EventPublishStatus? status,
    List<TicketType>? ticketTypes,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return EventData(
      id: id ?? this.id,
      partnerId: partnerId ?? this.partnerId,
      partnerName: partnerName ?? this.partnerName,
      title: title ?? this.title,
      category: category ?? this.category,
      interest: interest ?? this.interest,
      date: date ?? this.date,
      location: location ?? this.location,
      address: address ?? this.address,
      price: price ?? this.price,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      posterBytes: posterBytes ?? this.posterBytes,
      icon: icon ?? this.icon,
      colors: colors ?? this.colors,
      status: status ?? this.status,
      ticketTypes: ticketTypes ?? this.ticketTypes,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  static IconData iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'seminar':
        return Icons.business_center_outlined;
      case 'konser':
        return Icons.music_note_outlined;
      case 'workshop':
        return Icons.palette_outlined;
      case 'talkshow':
        return Icons.mic_none_outlined;
      case 'festival':
        return Icons.festival_outlined;
      default:
        return Icons.confirmation_number_outlined;
    }
  }

  static IconData iconForInterest(String interest) {
    switch (interest.toLowerCase()) {
      case 'seni':
        return Icons.brush_outlined;
      case 'olahraga':
        return Icons.sports_soccer_outlined;
      case 'musik':
        return Icons.music_note_outlined;
      case 'diskusi ide':
        return Icons.lightbulb_outline;
      case 'otomotif':
        return Icons.directions_car_outlined;
      default:
        return Icons.explore_outlined;
    }
  }

  static String imageForInterest(String interest) {
    switch (interest.toLowerCase()) {
      case 'seni':
        return 'assets/images/interest_seni.jpg';
      case 'olahraga':
        return 'assets/images/interest_olahraga.jpg';
      case 'musik':
        return 'assets/images/interest_musik.jpg';
      case 'diskusi ide':
        return 'assets/images/interest_diskusi.jpg';
      case 'otomotif':
        return 'assets/images/interest_otomotif.jpg';
      default:
        return 'assets/images/hero_event.jpg';
    }
  }

  static String subtitleForInterest(String interest) {
    switch (interest.toLowerCase()) {
      case 'seni':
        return 'Pameran & karya visual';
      case 'olahraga':
        return 'Turnamen & sport event';
      case 'musik':
        return 'Konser & live stage';
      case 'diskusi ide':
        return 'Seminar & talkshow';
      case 'otomotif':
        return 'Meetup & pameran';
      default:
        return 'Jelajahi semua topik';
    }
  }

  static List<Color> colorsForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'seminar':
        return const [Color(0xFF2B2318), Color(0xFF171410)];
      case 'konser':
        return const [Color(0xFF241C2B), Color(0xFF151218)];
      case 'workshop':
        return const [Color(0xFF192723), Color(0xFF121816)];
      case 'talkshow':
        return const [Color(0xFF2B1D22), Color(0xFF171214)];
      case 'festival':
        return const [Color(0xFF2C2517), Color(0xFF171410)];
      default:
        return const [Color(0xFF1B232C), Color(0xFF12161A)];
    }
  }

  static String defaultPosterForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'seminar':
        return 'assets/images/poster_business_summit.jpg';
      case 'konser':
        return 'assets/images/poster_sound_jakarta.jpg';
      case 'workshop':
        return 'assets/images/poster_creative_workshop.jpg';
      case 'talkshow':
        return 'assets/images/poster_beyond_conversation.jpg';
      case 'festival':
        return 'assets/images/poster_jakarta_festival.jpg';
      default:
        return 'assets/images/hero_event.jpg';
    }
  }
}

const List<String> categories = [
  'Semua',
  'Seminar',
  'Konser',
  'Workshop',
  'Talkshow',
  'Festival',
];

const List<String> interests = [
  'Semua',
  'Seni',
  'Olahraga',
  'Musik',
  'Diskusi Ide',
  'Otomotif',
];

const List<String> jabodetabekCities = [
  'Jakarta',
  'Bogor',
  'Depok',
  'Tangerang',
  'Bekasi',
];

final List<EventData> events = [
  EventData(
    id: 'evt-1',
    partnerId: 'prt-1',
    partnerName: 'Nusantara Live',
    title: 'Future Business Summit',
    category: 'Seminar',
    date: '15 Nov 2026',
    location: 'Jakarta Convention Center',
    price: 'Rp 150.000',
    description:
        'Forum tahunan yang mempertemukan praktisi bisnis, pendiri startup, dan pelaku industri untuk membahas strategi pertumbuhan serta transformasi pasar di 2027.',
    imageUrl: 'assets/images/poster_business_summit.jpg',
    icon: Icons.business_center_outlined,
    colors: [Color(0xFF2B2318), Color(0xFF171410)],
    ticketTypes: [
      TicketType(
        id: 'tt-1a',
        eventId: 'evt-1',
        name: 'Early Bird',
        description: 'Akses sesi seminar utama (kuota terbatas).',
        price: 150000,
        quota: 100,
        soldCount: 42,
      ),
      TicketType(
        id: 'tt-1b',
        eventId: 'evt-1',
        name: 'VIP Networking',
        description: 'Kursi baris depan, makan siang, dan sesi networking.',
        price: 350000,
        quota: 40,
        soldCount: 15,
      ),
    ],
  ),
  EventData(
    id: 'evt-2',
    partnerId: 'prt-1',
    partnerName: 'Nusantara Live',
    title: 'The Sound of Jakarta',
    category: 'Konser',
    date: '22 Nov 2026',
    location: 'Jakarta International Stadium',
    price: 'Rp 250.000',
    description:
        'Pertunjukan musik malam dengan tata panggung penuh dan deretan musisi lintas generasi di Jakarta International Stadium.',
    imageUrl: 'assets/images/poster_sound_jakarta.jpg',
    icon: Icons.music_note_outlined,
    colors: [Color(0xFF241C2B), Color(0xFF151218)],
    ticketTypes: [
      TicketType(
        id: 'tt-2a',
        eventId: 'evt-2',
        name: 'Festival Standing',
        description: 'Area berdiri di depan panggung utama.',
        price: 250000,
        quota: 500,
        soldCount: 210,
      ),
      TicketType(
        id: 'tt-2b',
        eventId: 'evt-2',
        name: 'Tribune Gold',
        description: 'Tempat duduk bernomor dengan pandangan langsung.',
        price: 450000,
        quota: 200,
        soldCount: 88,
      ),
    ],
  ),
  EventData(
    id: 'evt-3',
    partnerId: 'prt-2',
    partnerName: 'Ruang Kreasi Studio',
    title: 'Creative Minds Workshop',
    category: 'Workshop',
    date: '28 Nov 2026',
    location: 'M Bloc Space, Jakarta',
    price: 'Rp 100.000',
    description:
        'Kelas praktik intensif berdurasi satu hari mengenai perancangan konsep visual, branding, dan eksekusi produk kreatif.',
    imageUrl: 'assets/images/poster_creative_workshop.jpg',
    icon: Icons.palette_outlined,
    colors: [Color(0xFF192723), Color(0xFF121816)],
    ticketTypes: [
      TicketType(
        id: 'tt-3a',
        eventId: 'evt-3',
        name: 'Regular Pass',
        description: 'Materi modul digital dan sertifikat keikutsertaan.',
        price: 100000,
        quota: 60,
        soldCount: 24,
      ),
    ],
  ),
  EventData(
    id: 'evt-4',
    partnerId: 'prt-2',
    partnerName: 'Ruang Kreasi Studio',
    title: 'Beyond The Conversation',
    category: 'Talkshow',
    date: '5 Dec 2026',
    location: 'The Kasablanka Hall',
    price: 'Rp 125.000',
    description:
        'Sesi diskusi tatap muka bersama pembicara industri kreatif dan media mengenai proses berkarya dan membangun reputasi jangka panjang.',
    imageUrl: 'assets/images/poster_beyond_conversation.jpg',
    icon: Icons.mic_none_outlined,
    colors: [Color(0xFF2B1D22), Color(0xFF171214)],
    ticketTypes: [
      TicketType(
        id: 'tt-4a',
        eventId: 'evt-4',
        name: 'General Seat',
        description: 'Tempat duduk reguler untuk seluruh sesi talkshow.',
        price: 125000,
        quota: 150,
        soldCount: 51,
      ),
    ],
  ),
  EventData(
    id: 'evt-5',
    partnerId: 'prt-1',
    partnerName: 'Nusantara Live',
    title: 'Jakarta Creative Festival',
    category: 'Festival',
    date: '12 Dec 2026',
    location: 'Senayan, Jakarta',
    price: 'Rp 175.000',
    description:
        'Festival akhir pekan yang menghadirkan pameran karya lokal, pasar kurasi, pertunjukan panggung, dan sesi komunitas di kawasan Senayan.',
    imageUrl: 'assets/images/poster_jakarta_festival.jpg',
    icon: Icons.festival_outlined,
    colors: [Color(0xFF2C2517), Color(0xFF171410)],
    ticketTypes: [
      TicketType(
        id: 'tt-5a',
        eventId: 'evt-5',
        name: '1-Day Pass',
        description: 'Akses penuh seluruh area pameran dan panggung musik.',
        price: 175000,
        quota: 300,
        soldCount: 112,
      ),
    ],
  ),
  EventData(
    id: 'evt-6',
    partnerId: 'prt-2',
    partnerName: 'Ruang Kreasi Studio',
    title: 'Design Talks 2026',
    category: 'Talkshow',
    date: '19 Dec 2026',
    location: 'Jakarta Selatan',
    price: 'Rp 85.000',
    description:
        'Bincang santai dan bedah studi kasus bersama desainer produk dan art director mengenai arah desain digital dan editorial.',
    imageUrl: 'assets/images/poster_design_talks.jpg',
    icon: Icons.design_services_outlined,
    colors: [Color(0xFF1B232C), Color(0xFF12161A)],
    ticketTypes: [
      TicketType(
        id: 'tt-6a',
        eventId: 'evt-6',
        name: 'Regular Ticket',
        description: 'Akses ruang diskusi dan sesi tanya jawab.',
        price: 85000,
        quota: 80,
        soldCount: 19,
      ),
    ],
  ),
];
