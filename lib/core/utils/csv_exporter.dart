import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction_model.dart';

class CsvExporter {
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _timeFormat = DateFormat('HH:mm:ss');

  /// Export transactions to CSV and trigger share sheet
  static Future<void> exportTransactions(
    List<TransactionModel> transactions,
  ) async {
    final csv = _generateCsv(transactions);
    final fileName = 'notifibooks_export_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv';

    // Write to temporary file
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(csv);

    // Share the file
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'NotifiBooks Transaction Export',
      text: 'Transaction export from NotifiBooks',
    );
  }

  /// Generate CSV string from transactions
  static String _generateCsv(List<TransactionModel> transactions) {
    final buffer = StringBuffer();

    // Header row
    buffer.writeln('ID,Date,Time,Type,Amount (ETB),Description,Source,Raw Notification Text');

    // Data rows
    for (final txn in transactions) {
      final date = DateTime.fromMillisecondsSinceEpoch(txn.timestamp);
      final dateStr = _dateFormat.format(date);
      final timeStr = _timeFormat.format(date);

      buffer.write('${txn.id ?? ""},');
      buffer.write('$dateStr,');
      buffer.write('$timeStr,');
      buffer.write('${txn.type},');
      buffer.write('${txn.amount},');
      buffer.write('"${_escapeCsv(txn.description)}",');
      buffer.write('${txn.source},');
      buffer.write('"${_escapeCsv(txn.rawText ?? "")}"');
      buffer.writeln();
    }

    return buffer.toString();
  }

  /// Escape CSV special characters
  static String _escapeCsv(String text) {
    return text.replaceAll('"', '""');
  }
}
