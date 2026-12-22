import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:projek_uas_mobile/core/currency_formatter.dart';
import 'package:projek_uas_mobile/models/sale.dart';
import 'package:share_plus/share_plus.dart';

/// Layanan pembuat dan pembagi struk PDF 58 mm untuk LarisManis.
class ReceiptService {
  Future<File> buildPdf(
    Sale sale, {
    String storeName = 'LARISMANIS',
  }) async {
    final doc = pw.Document();
    final trxCode = 'TRX-${sale.id ?? 0}';

    doc.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(
          58 * PdfPageFormat.mm,
          double.infinity,
          marginAll: 5 * PdfPageFormat.mm,
        ),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Center(
              child: pw.Text(
                storeName,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Center(
              child: pw.Text('#$trxCode', style: const pw.TextStyle(fontSize: 8)),
            ),
            pw.Center(
              child: pw.Text(
                sale.createdAt,
                style: const pw.TextStyle(fontSize: 8),
              ),
            ),
            pw.Divider(thickness: 0.5),
            ...sale.items.map((item) {
              return pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      item.productName,
                      style: const pw.TextStyle(fontSize: 8.5),
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          '${item.qty} x ${CurrencyFormatter.format(item.price)}',
                          style: const pw.TextStyle(fontSize: 7.5),
                        ),
                        pw.Text(
                          CurrencyFormatter.format(item.subtotal),
                          style: const pw.TextStyle(fontSize: 7.5),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            pw.Divider(thickness: 0.5),
            _row('Total', CurrencyFormatter.format(sale.total), bold: true),
            _row('Bayar', CurrencyFormatter.format(sale.paid)),
            _row('Kembali', CurrencyFormatter.format(sale.changeAmount)),
            pw.SizedBox(height: 6),
            pw.Center(
              child: pw.Text(
                'Terima kasih sudah berbelanja',
                style: const pw.TextStyle(fontSize: 8),
              ),
            ),
          ],
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/struk_$trxCode.pdf');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  pw.Widget _row(String k, String v, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: 8.5,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [pw.Text(k, style: style), pw.Text(v, style: style)],
    );
  }

  Future<void> sharePdf(Sale sale) async {
    final file = await buildPdf(sale);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Struk LarisManis #TRX-${sale.id ?? 0}',
      ),
    );
  }
}
