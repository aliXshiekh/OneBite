/// Non-web platforms cannot save files silently; callers fall back to the clipboard.
Future<bool> downloadTextFile(String name, String content, {String mime = 'text/csv'}) async => false;
