import 'dart:html' as html;

Future<String?> platformExportText({
  required String fileName,
  required String content,
  required String mimeType,
}) async {
  final blob = html.Blob([content], mimeType);
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
	..setAttribute('download', fileName)
	..click();
  html.Url.revokeObjectUrl(url);
  return null;
}
