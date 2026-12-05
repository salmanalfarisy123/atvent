import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/app_models.dart';

class TicketPdfService {
  static const List<String> officialTicketRules = [
    'Tiket ini berlaku sah untuk 1 (satu) orang sesuai nama pemilik dan jenis tiket yang tercantum.',
    'Pemilik tiket wajib menunjukkan e-ticket (versi cetak PDF atau tampilan digital) serta kartu identitas resmi (KTP/SIM/Paspor) saat pemeriksaan di pintu masuk.',
    'Kode QR bersifat unik dan hanya dapat dipindai 1 (satu) kali untuk proses check-in. Dilarang menggandakan atau menyebarkan kode QR kepada pihak lain.',
    'Tiket yang telah diverifikasi tidak dapat dibatalkan, ditukar, atau diuangkan kembali, kecuali acara dibatalkan secara resmi oleh pihak penyelenggara.',
    'Penyelenggara berhak menolak akses masuk apabila tiket terdeteksi tidak valid, sudah digunakan, atau melanggar tata tertib acara.',
  ];

  static Future<Uint8List> buildTicketPdf(DigitalTicket ticket) async {
    final doc = pw.Document(
      title: 'E-Ticket ${ticket.ticketCode} - ${ticket.eventTitle}',
      author: 'ATVENT',
    );

    final darkBg = PdfColor.fromHex('#121212');
    final surfaceBg = PdfColor.fromHex('#F8F7F4');
    final gold = PdfColor.fromHex('#B89352');
    final border = PdfColor.fromHex('#D9D3C7');
    final textDark = PdfColor.fromHex('#181818');
    final textMuted = PdfColor.fromHex('#5C5852');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Official dark & gold header
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
                decoration: pw.BoxDecoration(
                  color: darkBg,
                  borderRadius: const pw.BorderRadius.vertical(
                    top: pw.Radius.circular(10),
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'ATVENT',
                          style: pw.TextStyle(
                            color: gold,
                            fontSize: 20,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 3,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          'OFFICIAL DIGITAL EVENT TICKET',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 9.5,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: gold),
                        borderRadius: pw.BorderRadius.circular(5),
                      ),
                      child: pw.Text(
                        ticket.isCheckedIn ? 'SUDAH CHECK-IN' : 'TIKET SAH',
                        style: pw.TextStyle(
                          color: gold,
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Main ticket body
              pw.Container(
                padding: const pw.EdgeInsets.all(22),
                decoration: pw.BoxDecoration(
                  color: PdfColors.white,
                  border: pw.Border.all(color: border),
                  borderRadius: const pw.BorderRadius.vertical(
                    bottom: pw.Radius.circular(10),
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Event & QR row
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'ACARA / EVENT',
                                style: pw.TextStyle(
                                  color: textMuted,
                                  fontSize: 9,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              pw.SizedBox(height: 4),
                              pw.Text(
                                ticket.eventTitle,
                                style: pw.TextStyle(
                                  color: textDark,
                                  fontSize: 20,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 10),
                              _pdfInfoPair(
                                'Tanggal Pelaksanaan',
                                ticket.eventDate,
                                textDark,
                                textMuted,
                              ),
                              pw.SizedBox(height: 6),
                              _pdfInfoPair(
                                'Lokasi',
                                ticket.eventLocation,
                                textDark,
                                textMuted,
                              ),
                              pw.SizedBox(height: 6),
                              _pdfInfoPair(
                                'Jenis Tiket',
                                ticket.ticketTypeName,
                                textDark,
                                textMuted,
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 20),
                        pw.Container(
                          padding: const pw.EdgeInsets.all(10),
                          decoration: pw.BoxDecoration(
                            color: surfaceBg,
                            border: pw.Border.all(color: border),
                            borderRadius: pw.BorderRadius.circular(8),
                          ),
                          child: pw.Column(
                            children: [
                              pw.BarcodeWidget(
                                barcode: pw.Barcode.qrCode(),
                                data: ticket.qrPayload,
                                width: 112,
                                height: 112,
                              ),
                              pw.SizedBox(height: 6),
                              pw.Text(
                                ticket.ticketCode,
                                style: pw.TextStyle(
                                  color: textDark,
                                  fontSize: 9.5,
                                  fontWeight: pw.FontWeight.bold,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    pw.SizedBox(height: 18),
                    pw.Divider(color: border),
                    pw.SizedBox(height: 14),

                    // Owner & Ticket Code Section
                    pw.Text(
                      'KETERANGAN PEMILIK & KODE UNIK',
                      style: pw.TextStyle(
                        color: gold,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Container(
                      padding: const pw.EdgeInsets.all(14),
                      decoration: pw.BoxDecoration(
                        color: surfaceBg,
                        border: pw.Border.all(color: border),
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      child: pw.Column(
                        children: [
                          pw.Row(
                            children: [
                              pw.Expanded(
                                child: _pdfGridField(
                                  'Nama Pemilik Tiket',
                                  ticket.holderName,
                                  textDark,
                                  textMuted,
                                ),
                              ),
                              pw.Expanded(
                                child: _pdfGridField(
                                  'Kode Unik Tiket',
                                  ticket.ticketCode,
                                  textDark,
                                  textMuted,
                                ),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 10),
                          pw.Row(
                            children: [
                              pw.Expanded(
                                child: _pdfGridField(
                                  'Email Pemesan',
                                  ticket.holderEmail.isNotEmpty
                                      ? ticket.holderEmail
                                      : '-',
                                  textDark,
                                  textMuted,
                                ),
                              ),
                              pw.Expanded(
                                child: _pdfGridField(
                                  'Kode Pesanan',
                                  ticket.orderCode.isNotEmpty
                                      ? ticket.orderCode
                                      : ticket.orderId,
                                  textDark,
                                  textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    pw.SizedBox(height: 18),

                    // Official Ticket Rules
                    pw.Text(
                      'ATURAN & KETENTUAN TIKET',
                      style: pw.TextStyle(
                        color: gold,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    ...List.generate(officialTicketRules.length, (i) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 5),
                        child: pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              '${i + 1}. ',
                              style: pw.TextStyle(
                                color: textDark,
                                fontSize: 9.5,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Expanded(
                              child: pw.Text(
                                officialTicketRules[i],
                                style: pw.TextStyle(
                                  color: textMuted,
                                  fontSize: 9.5,
                                  lineSpacing: 2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    pw.SizedBox(height: 14),
                    pw.Divider(color: border),
                    pw.SizedBox(height: 8),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Diterbitkan secara resmi oleh platform ATVENT',
                          style: pw.TextStyle(color: textMuted, fontSize: 8.5),
                        ),
                        pw.Text(
                          'Tanggal terbit: ${ticket.createdAt.toLocal().toString().split(" ").first}',
                          style: pw.TextStyle(color: textMuted, fontSize: 8.5),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _pdfInfoPair(
    String label,
    String value,
    PdfColor textDark,
    PdfColor textMuted,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 110,
          child: pw.Text(
            label,
            style: pw.TextStyle(color: textMuted, fontSize: 10),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: pw.TextStyle(
              color: textDark,
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _pdfGridField(
    String label,
    String value,
    PdfColor textDark,
    PdfColor textMuted,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(color: textMuted, fontSize: 8.5),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            color: textDark,
            fontSize: 10.5,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  static Future<void> printTicket(DigitalTicket ticket) async {
    await Printing.layoutPdf(
      name: 'ATVENT-Ticket-${ticket.ticketCode}.pdf',
      onLayout: (_) => buildTicketPdf(ticket),
    );
  }

  static Future<void> shareTicketPdf(DigitalTicket ticket) async {
    final bytes = await buildTicketPdf(ticket);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'ATVENT-Ticket-${ticket.ticketCode}.pdf',
    );
  }
}
