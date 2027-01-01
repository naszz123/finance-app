import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/receipt.dart';

class ReceiptService {
  Future<String> generateReceiptPdf(Receipt receipt) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(receipt),
              pw.SizedBox(height: 24),
              
              // Items
              _buildItems(receipt),
              pw.SizedBox(height: 24),
              
              // Total
              _buildTotal(receipt),
              pw.SizedBox(height: 32),
              
              // Footer
              _buildFooter(),
            ],
          );
        },
      ),
    );

    // Save to file
    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/receipt_${receipt.id}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    return filePath;
  }

  Future<void> shareReceipt(String filePath) async {
    await Share.shareXFiles([XFile(filePath)]);
  }

  pw.Widget _buildHeader(Receipt receipt) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'STRUK TRANSAKSI',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromInt(0xFF2C3E50),
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          receipt.shopName,
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Tanggal: ${_formatDate(receipt.date)}',
          style: pw.TextStyle(
            fontSize: 12,
            color: PdfColor.fromInt(0xFF7F8C8D),
          ),
        ),
        pw.Divider(thickness: 2, color: PdfColor.fromInt(0xFF2C3E50)),
      ],
    );
  }

  pw.Widget _buildItems(Receipt receipt) {
    return pw.Column(
      children: receipt.items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 8),
          padding: const pw.EdgeInsets.symmetric(vertical: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(
                color: index == receipt.items.length - 1 ? PdfColor.fromInt(0x00000000) : PdfColor.fromInt(0xFFBDC3C7),
                width: 1,
              ),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      item.name,
                      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                    ),
                    if (item.quantity > 1)
                      pw.Text(
                        '${item.quantity} x Rp ${_formatCurrency(item.price)}',
                        style: pw.TextStyle(fontSize: 12, color: PdfColor.fromInt(0xFF7F8C8D)),
                      ),
                  ],
                ),
              ),
              pw.Text(
                'Rp ${_formatCurrency(item.totalPrice)}',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildTotal(Receipt receipt) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromInt(0xFFECF0F1),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'TOTAL',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromInt(0xFF2C3E50),
            ),
          ),
          pw.Text(
            'Rp ${_formatCurrency(receipt.total)}',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromInt(0xFF2C3E50),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter() {
    return pw.Center(
      child: pw.Text(
        'Terima kasih atas kunjungan Anda!',
        style: pw.TextStyle(
          color: PdfColor.fromInt(0xFF7F8C8D),
          fontSize: 12,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
