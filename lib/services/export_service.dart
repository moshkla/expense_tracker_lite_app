import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import '../models/expense.dart';

class ExportService {
  final DateFormat _dateFormatter = DateFormat('yyyy-MM-dd HH:mm');
  final DateFormat _fileNameFormatter = DateFormat('yyyyMMdd_HHmmss');

  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      // For Android 13+ (API 33+), we need different permissions
      if (Platform.version.contains('33') || 
          Platform.version.contains('34') ||
          int.tryParse(Platform.version.split('.').first) != null &&
          int.parse(Platform.version.split('.').first) >= 33) {
        // For Android 13+, we don't need WRITE_EXTERNAL_STORAGE
        // Files will be saved to app-specific directory
        return true;
      }
      
      final status = await Permission.storage.status;
      if (!status.isGranted) {
        final result = await Permission.storage.request();
        return result.isGranted;
      }
      return true;
    }
    return true;
  }

  Future<String?> exportToCsv(List<Expense> expenses) async {
    try {
      await _requestStoragePermission();

      // Create CSV data
      List<List<dynamic>> rows = [
        ['Date', 'Category', 'Description', 'Amount (EUR)', 'Amount (USD)', 'Status']
      ];

      for (final expense in expenses) {
        rows.add([
          _dateFormatter.format(expense.date),
          expense.category,
          expense.description,
          expense.amount.toStringAsFixed(2),
          expense.convertedAmount?.toStringAsFixed(2) ?? 'Pending',
          expense.needsConversion ? 'Needs Conversion' : 'Converted',
        ]);
      }

      // Convert to CSV string
      String csv = const ListToCsvConverter().convert(rows);

      // Get directory to save file
      Directory? directory;
      if (Platform.isAndroid) {
        // Use app-specific directory that doesn't require special permissions
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        if (kDebugMode) {
          print('Error: Could not get storage directory');
        }
        return null;
      }

      // Create file
      final timestamp = _fileNameFormatter.format(DateTime.now());
      final filePath = '${directory.path}/expenses_$timestamp.csv';
      final file = File(filePath);

      // Write to file
      await file.writeAsString(csv);
      if (kDebugMode) {
        print('CSV exported successfully to: $filePath');
      }
      return filePath;
    } catch (e) {
      if (kDebugMode) {
        print('Error exporting to CSV: $e');
        print('Stack trace: ${StackTrace.current}');
      }
      return null;
    }
  }

  Future<String?> exportToPdf(List<Expense> expenses) async {
    try {
      await _requestStoragePermission();

      final pdf = pw.Document();

      // Calculate totals
      double totalEur = 0;
      double totalUsd = 0;
      int convertedCount = 0;

      for (final expense in expenses) {
        totalEur += expense.amount;
        if (expense.convertedAmount != null) {
          totalUsd += expense.convertedAmount!;
          convertedCount++;
        }
      }

      // Handle empty expenses
      if (expenses.isEmpty) {
        pdf.addPage(
          pw.Page(
            build: (context) => pw.Center(
              child: pw.Text('No expenses to export'),
            ),
          ),
        );
      } else {
        // Create PDF pages
        final pageTheme = pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
        );

        // Group expenses by pages (15 per page)
        const itemsPerPage = 15;
        final pageCount = (expenses.length / itemsPerPage).ceil();

        for (int pageIndex = 0; pageIndex < pageCount; pageIndex++) {
          final startIndex = pageIndex * itemsPerPage;
          final endIndex = (startIndex + itemsPerPage).clamp(0, expenses.length);
          final pageExpenses = expenses.sublist(startIndex, endIndex);

          pdf.addPage(
            pw.Page(
              pageTheme: pageTheme,
              build: (context) {
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Header (only on first page)
                    if (pageIndex == 0) ...[
                      pw.Text(
                        'Expense Report',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'Generated: ${_dateFormatter.format(DateTime.now())}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Total Expenses: ${expenses.length}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                      pw.SizedBox(height: 20),
                      pw.Divider(),
                      pw.SizedBox(height: 20),
                    ],

                    // Table
                    pw.Table(
                      border: pw.TableBorder.all(color: PdfColors.grey400),
                      children: [
                        // Header row
                        pw.TableRow(
                          decoration: const pw.BoxDecoration(
                            color: PdfColors.grey300,
                          ),
                          children: [
                            _buildTableCell('Date', isHeader: true),
                            _buildTableCell('Category', isHeader: true),
                            _buildTableCell('Description', isHeader: true),
                            _buildTableCell('EUR', isHeader: true),
                            _buildTableCell('USD', isHeader: true),
                          ],
                        ),
                        // Data rows
                        ...pageExpenses.map((expense) {
                          return pw.TableRow(
                            children: [
                              _buildTableCell(
                                _dateFormatter.format(expense.date),
                              ),
                              _buildTableCell(expense.category),
                              _buildTableCell(
                                expense.description.length > 30
                                    ? '${expense.description.substring(0, 27)}...'
                                    : expense.description,
                              ),
                              _buildTableCell(
                                '€${expense.amount.toStringAsFixed(2)}',
                              ),
                              _buildTableCell(
                                expense.convertedAmount != null
                                    ? '\$${expense.convertedAmount!.toStringAsFixed(2)}'
                                    : 'Pending',
                              ),
                            ],
                          );
                        }),
                      ],
                    ),

                    // Summary (only on last page)
                    if (pageIndex == pageCount - 1) ...[
                      pw.SizedBox(height: 20),
                      pw.Divider(),
                      pw.SizedBox(height: 10),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'Total (EUR):',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            '€${totalEur.toStringAsFixed(2)}',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'Total (USD):',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            '\$${totalUsd.toStringAsFixed(2)}',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Converted: $convertedCount/${expenses.length}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                    ],

                    // Page number
                    pw.Spacer(),
                    pw.Align(
                      alignment: pw.Alignment.bottomRight,
                      child: pw.Text(
                        'Page ${pageIndex + 1} of $pageCount',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        }
      }

      // Get directory to save file
      Directory? directory;
      if (Platform.isAndroid) {
        // Use app-specific directory that doesn't require special permissions
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        if (kDebugMode) {
          print('Error: Could not get storage directory');
        }
        return null;
      }

      // Save file
      final timestamp = _fileNameFormatter.format(DateTime.now());
      final filePath = '${directory.path}/expenses_$timestamp.pdf';
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      if (kDebugMode) {
        print('PDF exported successfully to: $filePath');
      }
      return filePath;
    } catch (e) {
      if (kDebugMode) {
        print('Error exporting to PDF: $e');
        print('Stack trace: ${StackTrace.current}');
      }
      return null;
    }
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 9,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
