import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Triggers a browser download of [content] as [name].
Future<bool> downloadTextFile(String name, String content, {String mime = 'text/csv'}) async {
  try {
    final blob = web.Blob([content.toJS].toJS, web.BlobPropertyBag(type: '$mime;charset=utf-8'));
    final url = web.URL.createObjectURL(blob);
    final a = web.HTMLAnchorElement()
      ..href = url
      ..download = name;
    a.click();
    web.URL.revokeObjectURL(url);
    return true;
  } catch (_) {
    return false;
  }
}
