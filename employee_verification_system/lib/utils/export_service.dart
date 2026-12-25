import 'export_service_stub.dart'
	if (dart.library.io) 'export_service_io.dart'
	if (dart.library.html) 'export_service_web.dart';

Future<String?> exportText({
  required String fileName,
  required String content,
  required String mimeType,
}) {
  return platformExportText(
	fileName: fileName,
	content: content,
	mimeType: mimeType,
  );
}

String csvEscape(Object? value) {
  final text = value?.toString() ?? '';
  if (text.contains(',') || text.contains('"') || text.contains('\n')) {
	return '"${text.replaceAll('"', '""')}"';
  }
  return text;
}

String mapListToCsv(List<Map<String, dynamic>> rows, List<String> columns) {
  final buffer = StringBuffer();
  buffer.writeln(columns.map(csvEscape).join(','));
  for (final row in rows) {
	buffer.writeln(columns.map((column) => csvEscape(row[column])).join(','));
  }
  return buffer.toString();
}
