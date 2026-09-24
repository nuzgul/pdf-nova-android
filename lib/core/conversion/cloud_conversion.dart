import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../config/app_config.dart';
import '../errors/paperly_failure.dart';

/// Office ↔ PDF needs a real converter (LibreOffice-class) that can't run on the phone.
enum OfficeTarget { pdf, docx, xlsx, pptx }

const officeInputExtensions = ['doc', 'docx', 'odt', 'rtf', 'xls', 'xlsx', 'ods', 'ppt', 'pptx', 'odp'];

abstract interface class ConversionProvider {
  /// Uploads [file] and returns the converted bytes. Callers must hold the user's cloud-conversion consent.
  Future<Uint8List> convert(File file, OfficeTarget target);
}

/// Paperly backend converter: the file is uploaded over HTTPS, converted, returned and deleted server-side.
class RemoteConversionProvider implements ConversionProvider {
  RemoteConversionProvider(this.baseUrl, {http.Client? client}) : _client = client ?? http.Client();
  final String baseUrl;
  final http.Client _client;

  @override
  Future<Uint8List> convert(File file, OfficeTarget target) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/v1/convert?to=${target.name}'))
      ..files.add(await http.MultipartFile.fromPath('file', file.path, filename: p.basename(file.path)));
    try {
      final res = await http.Response.fromStream(await _client.send(req).timeout(const Duration(minutes: 3)));
      if (res.statusCode == 413) throw const PaperlyFailure(FailureKind.fileTooLarge);
      if (res.statusCode == 415) throw const PaperlyFailure(FailureKind.unsupportedFile);
      if (res.statusCode != 200 || res.bodyBytes.isEmpty) throw PaperlyFailure(FailureKind.conversionFailed, detail: 'HTTP ${res.statusCode}');
      return res.bodyBytes;
    } on SocketException {
      throw const PaperlyFailure(FailureKind.networkUnavailable);
    } on TimeoutException {
      throw const PaperlyFailure(FailureKind.networkUnavailable, detail: 'timeout');
    } on http.ClientException {
      throw const PaperlyFailure(FailureKind.networkUnavailable);
    }
  }
}

/// null = not configured; the Office tools then stay disabled with an honest explanation.
ConversionProvider? createConversionProvider() => FeatureFlags.enableCloudConversion ? RemoteConversionProvider(AppConfig.aiBaseUrl) : null;
