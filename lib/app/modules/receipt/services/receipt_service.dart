import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ReceiptService {
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Future<File> buildPdf({
    required String trxCode,
    required String dateText,
    required List> items, // {'name': String, 'qty': int, 'price': int}
    required int total,
    required int paid,
    required int change,
    String storeName = 'WARUNG KASIR',
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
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
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.Center(child: pw.Text('#$trxCode', style: const pw.TextStyle(fontSize: 8))),
            pw.Center(child: pw.Text(dateText, style: const pw.TextStyle(fontSize: 8))),
            pw.Divider(thickness: 0.5),
            ...items.map((item) {
              final name = item['name'].toString();
              final qty = (item['qty'] as int?) ?? 1;
              final price = (item['price'] as int?) ?? 0;
              final subtotal = qty * price;

              return pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(name, style: const pw.TextStyle(fontSize: 8.5)),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('$qty x ${_rupiah.format(price)}', style: const pw.TextStyle(fontSize: 7.5)),
                        pw.Text(_rupiah.format(subtotal), style: const pw.TextStyle(fontSize: 7.5)),
                      ],
                    ),
                  ],
                ),
              );
            }),
            pw.Divider(thickness: 0.5),
            _row('Total', _rupiah.format(total), bold: true),
            _row('Bayar', _rupiah.format(paid)),
            _row('Kembali', _rupiah.format(change)),
            pw.SizedBox(height: 6),
            pw.Center(child: pw.Text('Terima kasih', style: const pw.TextStyle(fontSize: 8))),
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

  Future<void> sharePdf({
    required String trxCode,
    required String dateText,
    required List> items,
    required int total,
    required int paid,
    required int change,
  }) async {
    final file = await buildPdf(
      trxCode: trxCode,
      dateText: dateText,
      items: items,
      total: total,
      paid: paid,
      change: change,
    );
    await Share.shareXFiles([XFile(file.path)], text: 'Struk #$trxCode');
  }
}