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
            color: PdfColors.blue800,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          receipt.shopName,
          style: const pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Tanggal: ${_formatDate(receipt.date)}',
          style: const pw.TextStyle(
            fontSize: 12,
            color: PdfColors.grey600,
          ),
        ),
        pw.Divider(thickness: 2, color: PdfColors.blue800),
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
                color: index == receipt.items.length - 1 ? PdfColors.transparent : PdfColors.grey300,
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
                      style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.w500),
                    ),
                    if (item.quantity > 1)
                      pw.Text(
                        '${item.quantity} x Rp ${_formatCurrency(item.price)}',
                        style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                      ),
                  ],
                ),
              ),
              pw.Text(
                'Rp ${_formatCurrency(item.totalPrice)}',
                style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.w500),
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
        color: PdfColors.blue50,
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
              color: PdfColors.blue800,
            ),
          ),
          pw.Text(
            'Rp ${_formatCurrency(receipt.total)}',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue800,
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
        style: const pw.TextStyle(
          color: PdfColors.grey600,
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
