import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../models/transaction.dart';
import '../models/receipt.dart';
import '../services/receipt_service.dart';

class ReceiptScreen extends StatefulWidget {
  final Transaction transaction;

  const ReceiptScreen({super.key, required this.transaction});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final ReceiptService _receiptService = ReceiptService();
  bool _isLoading = false;
  String? _receiptPath;

  @override
  void initState() {
    super.initState();
    _generateReceipt();
  }

  Future<void> _generateReceipt() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Create a receipt from the transaction
      final receipt = Receipt(
        id: widget.transaction.id,
        shopName: widget.transaction.category,
        items: [
          ReceiptItem(
            name: widget.transaction.category,
            price: widget.transaction.amount,
            quantity: 1,
          ),
        ],
        total: widget.transaction.amount,
        date: widget.transaction.date,
        note: widget.transaction.note,
      );

      _receiptPath = await _receiptService.generateReceiptPdf(receipt);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat struk: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _shareReceipt() async {
    if (_receiptPath == null) return;

    try {
      await _receiptService.shareReceipt(_receiptPath!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Struk berhasil dibagikan')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membagikan struk: $e')),
        );
      }
    }
  }

  Future<void> _printReceipt() async {
    if (_receiptPath == null) return;

    try {
      await Printing.sharePdf(
        bytes: File(_receiptPath!).readAsBytesSync(),
        filename: 'receipt_${widget.transaction.id}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mencetak: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Transaksi'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _receiptPath == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      const Text('Gagal memuat struk'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _generateReceipt,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: PdfPreview(
                        build: (format) => File(_receiptPath!).readAsBytesSync(),
                        allowPrinting: true,
                        allowSharing: true,
                        pdfFileName: 'receipt_${widget.transaction.id}.pdf',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _generateReceipt,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: _shareReceipt,
                              icon: const Icon(Icons.share),
                              label: const Text('Bagikan'),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 50),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
