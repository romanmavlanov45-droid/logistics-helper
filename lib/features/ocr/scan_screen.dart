import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/api/api_client.dart';
import '../../core/l10n/app_localizations.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  String? _result;
  bool _scanning = false;

  Future<void> _scanStub() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _scanning = true;
      _result = null;
    });

    try {
      final dir = await getTemporaryDirectory();
      final stubFile = File('${dir.path}/scan_stub.jpg');
      if (!await stubFile.exists()) {
        await stubFile.writeAsBytes(const []);
      }

      final response = await ApiClient.instance.post(
        '/ocr/scan',
        data: {
          'fileName': 'document.jpg',
          'documentType': 'waybill',
        },
      );
      final data = response.data as Map<String, dynamic>?;
      setState(() {
        _result = data?['text']?.toString() ??
            data?['recognizedText']?.toString() ??
            'Распознанный текст документа';
      });
    } catch (e) {
      setState(() => _result = '${l10n.error}: $e');
    } finally {
      setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanDocument)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: _scanning ? null : _scanStub,
              icon: const Icon(Icons.camera_alt),
              label: Text(l10n.takePhoto),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _scanning ? null : _scanStub,
              icon: const Icon(Icons.upload_file),
              label: Text(l10n.uploadFile),
            ),
            const SizedBox(height: 24),
            if (_scanning) Center(child: Text(l10n.loading)),
            if (_result != null)
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SingleChildScrollView(child: Text(_result!)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
