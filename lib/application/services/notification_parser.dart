import 'package:crypto/crypto.dart';

import '../../domain/enums/transaction_type.dart';

class IncomingNotification {
  const IncomingNotification({
    this.id = '',
    required this.packageName,
    required this.title,
    required this.text,
    required this.receivedAt,
  });

  final String id;
  final String packageName;
  final String title;
  final String text;
  final DateTime receivedAt;
}

enum NotificationParseStatus { ignored, review, parsed }

class NotificationParseResult {
  const NotificationParseResult({
    required this.status,
    this.amount,
    this.type,
    this.reason,
  });

  final NotificationParseStatus status;
  final int? amount;
  final TransactionType? type;
  final String? reason;
}

abstract final class NotificationParser {
  static final _sensitive = RegExp(
    r'\b(otp|one[- ]time (password|code)|verification|security code|auth(entication)? code|authentication|autentikasi|verifikasi|login code|kode (otp|verifikasi|keamanan)|pin|cvv|password)\b',
    caseSensitive: false,
  );
  static final _transaction = RegExp(
    r'\b(transaction|transaksi|purchase|pembelian|payment|pembayaran|transfer|debit|credit|received|diterima|spent|paid|bayar|top[ -]?up|withdraw|penarikan|refund|cashback)\b',
    caseSensitive: false,
  );
  static final _expense = RegExp(
    r'\b(debit|purchase|pembelian|payment|pembayaran|spent|paid|bayar|withdraw|penarikan)\b',
    caseSensitive: false,
  );
  static final _income = RegExp(
    r'\b(credit|received|diterima|top[ -]?up|refund|cashback)\b',
    caseSensitive: false,
  );
  static final _currencyAmount = RegExp(
    r'(?:rp\.?|idr)\s*([0-9][0-9.,]*)|([0-9][0-9.,]*)\s*(?:rp\.?|idr)',
    caseSensitive: false,
  );

  static NotificationParseResult parse(IncomingNotification event) {
    final content = '${event.title} ${event.text}'.trim();
    if (content.isEmpty || _sensitive.hasMatch(content)) {
      return const NotificationParseResult(
        status: NotificationParseStatus.ignored,
      );
    }
    if (!_transaction.hasMatch(content)) {
      return const NotificationParseResult(
        status: NotificationParseStatus.ignored,
      );
    }

    final amountMatch = _currencyAmount.firstMatch(content);
    final digits = (amountMatch?.group(1) ?? amountMatch?.group(2))?.replaceAll(
      RegExp(r'\D'),
      '',
    );
    final amount = digits == null ? null : int.tryParse(digits);
    final expense = _expense.hasMatch(content);
    final income = _income.hasMatch(content);
    final type = expense == income
        ? null
        : expense
        ? TransactionType.expense
        : TransactionType.income;

    if (amount == null || amount <= 0 || type == null) {
      return NotificationParseResult(
        status: NotificationParseStatus.review,
        amount: amount,
        type: type,
        reason: amount == null || amount <= 0
            ? 'Amount needs review.'
            : 'Transaction type needs review.',
      );
    }
    return NotificationParseResult(
      status: NotificationParseStatus.parsed,
      amount: amount,
      type: type,
    );
  }

  static String fingerprint(IncomingNotification event) {
    // shortcut: identical source text in the same minute collides; use provider IDs when available.
    final minute = event.receivedAt.toUtc().millisecondsSinceEpoch ~/ 60000;
    final normalized =
        '${event.title.trim().toLowerCase()} '
        '${event.text.trim().toLowerCase()}';
    return sha256
        .convert('${event.packageName}\u0000$normalized\u0000$minute'.codeUnits)
        .toString();
  }
}
