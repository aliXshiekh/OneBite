import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/util/file_download.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';

String _cell(Object? v) {
  final s = '${v ?? ''}';
  if (s.contains(',') || s.contains('"') || s.contains('\n')) {
    return '"${s.replaceAll('"', '""')}"';
  }
  return s;
}

/// Spreadsheet-friendly CSV of [orders].
String ordersToCsv(List<AppOrder> orders) {
  final f = DateFormat('yyyy-MM-dd HH:mm');
  final rows = <List<Object?>>[
    ['Order', 'Date', 'Customer', 'Phone', 'Address', 'Status', 'Items', 'Subtotal', 'Discount', 'Tax', 'Delivery', 'Total', 'Promo code', 'Promo discount', 'Payment', 'Rider', 'Note'],
    for (final o in orders)
      [
        o.shortId,
        f.format(o.createdAt),
        o.userName,
        o.userPhone,
        o.address,
        o.status.label,
        o.lines.map((l) => '${l.qty} x ${l.name}').join('; '),
        o.subtotal,
        o.discount,
        o.tax,
        o.deliveryFee,
        o.total,
        o.promoCode,
        o.promoDiscount,
        o.paymentMethod,
        o.riderName,
        o.note,
      ],
  ];
  return rows.map((r) => r.map(_cell).join(',')).join('\n');
}

/// Downloads [csv] in the browser, or copies it when downloads are unavailable.
Future<void> exportCsv(BuildContext context, String fileName, String csv, int count) async {
  if (count == 0) {
    showToast(context, 'Nothing to export yet', error: true);
    return;
  }
  final saved = await downloadTextFile(fileName, csv);
  if (!context.mounted) return;
  if (saved) {
    showToast(context, 'Exported $count rows to $fileName');
  } else {
    await Clipboard.setData(ClipboardData(text: csv));
    if (context.mounted) showToast(context, 'Copied $count rows to the clipboard');
  }
}
