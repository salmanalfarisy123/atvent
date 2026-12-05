import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiket_event/models/app_models.dart';
import 'package:tiket_event/models/event_data.dart';
import 'package:tiket_event/services/app_repository.dart';
import 'package:tiket_event/services/ticket_pdf_service.dart';
import 'package:tiket_event/widgets/event_card.dart';

void main() {
  testWidgets('EventCard displays event title, price, and handles tap',
      (WidgetTester tester) async {
    var tapped = false;
    final sampleEvent = events.first;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 320,
            width: 340,
            child: EventCard(
              event: sampleEvent,
              onTap: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text(sampleEvent.title), findsOneWidget);
    expect(find.text(sampleEvent.displayPrice), findsOneWidget);

    await tester.tap(find.byType(EventCard));
    expect(tapped, isTrue);
  });

  test('End-to-end 3-actor flow: Partner -> Buyer -> Admin -> QR Ticket',
      () async {
    final repo = AppRepository.instance;
    repo.setDemoRole(UserRole.partner);

    // 1. Partner creates and publishes an event
    final createdEvent = await repo.saveEvent(
      title: 'Jakarta Jazz Night',
      category: 'Konser',
      date: '30 Dec 2026',
      location: 'Istora Senayan',
      description: 'Konser jazz akhir tahun.',
      status: EventPublishStatus.published,
      defaultTicketPrice: 200000,
      defaultTicketQuota: 50,
    );

    expect(
      repo.publishedEvents.any((e) => e.id == createdEvent.id),
      isTrue,
    );

    // 2. Buyer submits order with payment proof
    repo.setDemoRole(UserRole.buyer);
    final order = await repo.submitBuyerOrder(
      orderCode: 'EVT-TEST-001',
      event: createdEvent,
      ticketType: createdEvent.ticketTypes.first,
      quantity: 2,
      buyerName: 'Budi Santoso',
      buyerEmail: 'budi@email.com',
      buyerPhone: '081234567890',
      proofFileName: 'bukti.jpg',
    );
    expect(order.status, OrderStatus.waitingVerification);

    // 3. Admin verifies payment -> E-tickets with QR payloads are issued
    repo.setDemoRole(UserRole.admin);
    await repo.verifyOrderPayment(order.id, approve: true);

    final updatedOrder = repo.allOrders.firstWhere((o) => o.id == order.id);
    expect(updatedOrder.status, OrderStatus.paid);

    final issuedTickets =
        repo.allTickets.where((t) => t.orderId == order.id).toList();
    expect(issuedTickets.length, 2);
    expect(issuedTickets.first.qrPayload, contains('EVT-TEST-001'));

    final pdfBytes = await TicketPdfService.buildTicketPdf(issuedTickets.first);
    expect(pdfBytes.isNotEmpty, isTrue);
  });
}
