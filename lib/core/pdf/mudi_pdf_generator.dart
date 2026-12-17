import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/brand_settings/domain/brand_settings.dart';
import '../../features/tickets/domain/ticket.dart';
import '../theme/mudi_logo.dart';

class MudiPdfGenerator {
  MudiPdfGenerator._();

  static const _teal = PdfColor.fromInt(0xFF0D8C92);
  static const _graphite = PdfColor.fromInt(0xFF1C1B19);
  static const _arena200 = PdfColor.fromInt(0xFFE2DACE);
  static const _piedra500 = PdfColor.fromInt(0xFF8C857A);

  static Future<Uint8List> build(Ticket ticket, BrandSettings brand) async {
    final doc = pw.Document(
      title: 'Cotización ${ticket.folio}',
      author: brand.businessName,
    );

    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    final dateFmt = DateFormat('dd/MM/yyyy');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.symmetric(horizontal: 48, vertical: 44),
        build: (context) => [
          // Encabezado Editorial Minimal
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.SvgImage(svg: MudiLogoSvg.teal, width: 28, height: 28),
                  pw.SizedBox(width: 10),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'MUDI',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: _graphite,
                          letterSpacing: 3,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        brand.tagline,
                        style: const pw.TextStyle(
                          fontSize: 9.5,
                          color: _piedra500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'COTIZACIÓN  ·  ${ticket.folio}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: _teal,
                      letterSpacing: 1,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    '${dateFmt.format(ticket.issueDate)}  -  Válida hasta ${dateFmt.format(ticket.validUntil)}',
                    style: const pw.TextStyle(fontSize: 8.5, color: _piedra500),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Divider(color: _arena200, thickness: 0.7),
          pw.SizedBox(height: 18),

          // Datos del cliente y contacto MUDI
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'PREPARADO PARA',
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: _piedra500,
                      letterSpacing: 1.2,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    ticket.clientName.isEmpty
                        ? 'Cliente general'
                        : ticket.clientName,
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: _graphite,
                    ),
                  ),
                  if (ticket.clientPhone.isNotEmpty ||
                      ticket.clientEmail.isNotEmpty) ...[
                    pw.SizedBox(height: 2),
                    pw.Text(
                      [
                        if (ticket.clientPhone.isNotEmpty) ticket.clientPhone,
                        if (ticket.clientEmail.isNotEmpty) ticket.clientEmail,
                      ].join('  ·  '),
                      style: const pw.TextStyle(fontSize: 9, color: _piedra500),
                    ),
                  ],
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'CONTACTO MUDI',
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: _piedra500,
                      letterSpacing: 1.2,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    brand.phone,
                    style: const pw.TextStyle(fontSize: 9, color: _graphite),
                  ),
                  pw.Text(
                    '${brand.email}  ·  ${brand.website}',
                    style: const pw.TextStyle(fontSize: 9, color: _piedra500),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 28),

          // Encabezado de tabla minimalista
          pw.Row(
            children: [
              pw.Expanded(
                flex: 5,
                child: pw.Text(
                  'CONCEPTO',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: _piedra500,
                    letterSpacing: 1,
                  ),
                ),
              ),
              pw.SizedBox(
                width: 45,
                child: pw.Text(
                  'CANT.',
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: _piedra500,
                    letterSpacing: 1,
                  ),
                ),
              ),
              pw.SizedBox(
                width: 75,
                child: pw.Text(
                  'P. UNIT.',
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: _piedra500,
                    letterSpacing: 1,
                  ),
                ),
              ),
              pw.SizedBox(
                width: 80,
                child: pw.Text(
                  'IMPORTE',
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: _piedra500,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Divider(color: _graphite, thickness: 1),

          // Partidas
          ...ticket.items.map(
            (item) => pw.Column(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 10),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        flex: 5,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              item.description,
                              style: const pw.TextStyle(
                                fontSize: 9.5,
                                color: _graphite,
                              ),
                            ),
                            if (item.discount > 0)
                              pw.Padding(
                                padding: const pw.EdgeInsets.only(top: 2),
                                child: pw.Text(
                                  'Descuento aplicado: -${currency.format(item.discount)}',
                                  style: const pw.TextStyle(
                                    fontSize: 8,
                                    color: _teal,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      pw.SizedBox(
                        width: 45,
                        child: pw.Text(
                          item.quantity.toStringAsFixed(
                            item.quantity.truncateToDouble() == item.quantity
                                ? 0
                                : 2,
                          ),
                          textAlign: pw.TextAlign.right,
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            color: _graphite,
                          ),
                        ),
                      ),
                      pw.SizedBox(
                        width: 75,
                        child: pw.Text(
                          currency.format(item.unitPrice),
                          textAlign: pw.TextAlign.right,
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            color: _piedra500,
                          ),
                        ),
                      ),
                      pw.SizedBox(
                        width: 80,
                        child: pw.Text(
                          currency.format(item.lineTotal),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            fontWeight: pw.FontWeight.bold,
                            color: _graphite,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Divider(color: _arena200, thickness: 0.5),
              ],
            ),
          ),
          pw.SizedBox(height: 18),

          // Totales
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.SizedBox(
                width: 210,
                child: pw.Column(
                  children: [
                    _totalRow('Subtotal', currency.format(ticket.subtotal)),
                    if (ticket.includeTax) ...[
                      pw.SizedBox(height: 5),
                      _totalRow(
                        'IVA (${ticket.taxRate.toStringAsFixed(0)}%)',
                        currency.format(ticket.taxTotal),
                      ),
                    ],
                    pw.SizedBox(height: 8),
                    pw.Divider(color: _graphite, thickness: 1),
                    pw.SizedBox(height: 6),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Total MXN',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: _graphite,
                          ),
                        ),
                        pw.Text(
                          currency.format(ticket.total),
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: _teal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 28),

          // Notas y condiciones
          if (ticket.notes.isNotEmpty) ...[
            pw.Text(
              ticket.notes,
              style: const pw.TextStyle(fontSize: 9, color: _graphite),
            ),
            pw.SizedBox(height: 12),
          ],
          if (brand.termsAndConditions.isNotEmpty)
            pw.Text(
              brand.termsAndConditions.replaceAll('•', '-'),
              style: const pw.TextStyle(fontSize: 8, color: _piedra500),
            ),
          if (brand.bankDetails.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              'Datos bancarios: ${brand.bankDetails}',
              style: const pw.TextStyle(fontSize: 8, color: _piedra500),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _totalRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 9.5, color: _piedra500),
        ),
        pw.Text(
          value,
          style: const pw.TextStyle(fontSize: 9.5, color: _graphite),
        ),
      ],
    );
  }
}
