
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/reference_letter.dart';

class ReferenceLetterPdfService {
  static final Map<String, Uint8List> _pdfCache = <String, Uint8List>{};
  static final Map<String, Future<Uint8List>> _pdfBuildFutures =
      <String, Future<Uint8List>>{};
  static final Map<String, Future<pw.ImageProvider?>> _imageCache =
      <String, Future<pw.ImageProvider?>>{};

  static Future<pw.MemoryImage?>? _approvedStampFuture;
  static Future<pw.MemoryImage?>? _rejectedStampFuture;

  static const int _maxPdfCacheEntries = 20;

  /// Call this before user clicks Download/View for near-instant opening.
  static Future<void> warmUpReferenceLetterPdf(ReferenceLetter letter) async {
    await buildReferenceLetterPdf(letter);
  }

  static Future<void> preloadReferenceLetterResources(
    ReferenceLetter letter,
  ) async {
    final imageSource = letter.employeePhotoUrl.trim();

    await Future.wait<void>([
      _getApprovedStamp(),
      _getRejectedStamp(),
      if (imageSource.isNotEmpty) _getCachedImage(imageSource),
      warmUpReferenceLetterPdf(letter),
    ]);
  }

  static Future<Uint8List> buildReferenceLetterPdf(
    ReferenceLetter letter, {
    bool forceRefresh = false,
  }) async {
    final cacheKey = _buildCacheKey(letter);

    if (!forceRefresh) {
      final cachedBytes = _pdfCache[cacheKey];
      if (cachedBytes != null) {
        return cachedBytes;
      }

      final inflight = _pdfBuildFutures[cacheKey];
      if (inflight != null) {
        return inflight;
      }
    }

    final future = _buildReferenceLetterPdfInternal(letter, cacheKey);
    _pdfBuildFutures[cacheKey] = future;

    try {
      return await future;
    } finally {
      _pdfBuildFutures.remove(cacheKey);
    }
  }

  static Future<Uint8List> _buildReferenceLetterPdfInternal(
    ReferenceLetter letter,
    String cacheKey,
  ) async {
    final approvedStampImage = await _getApprovedStamp();
    final rejectedStampImage = await _getRejectedStamp();

    pw.ImageProvider? employeeImage;
    final imageSource = letter.employeePhotoUrl.trim();
    if (imageSource.isNotEmpty) {
      employeeImage = await _getCachedImage(imageSource);
    }

    final statusStamp = _buildStatusStampWidget(
      letter,
      approvedStampImage: approvedStampImage,
      rejectedStampImage: rejectedStampImage,
    );

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Stack(
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            children: [
                              pw.Text(
                                '( I.R & WELFARE DEPARTMENT )',
                                style: pw.TextStyle(
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 8),
                              pw.Text(
                                'REFERENCE LETTER',
                                style: pw.TextStyle(
                                  fontSize: 18,
                                  fontWeight: pw.FontWeight.bold,
                                  decoration: pw.TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text(letter.id),
                            pw.SizedBox(height: 6),
                            pw.Text(
                              '${letter.createdAt.day}-${letter.createdAt.month}-${letter.createdAt.year}',
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      letter.hospitalName,
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 16),
                    pw.Center(
                      child: pw.Text(
                        letter.patientType.trim().isEmpty
                            ? 'RETIRED'
                            : letter.patientType,
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 16),
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Wrap(
                                spacing: 16,
                                runSpacing: 8,
                                children: [
                                  pw.Text('Name: ${letter.employeeName}'),
                                  pw.Text('Age: ${letter.age}'),
                                  pw.Text('Relation: ${letter.relation}'),
                                  pw.Text('Designation: ${letter.designation}'),
                                  pw.Text('BPS: ${letter.bps}'),
                                  pw.Text('Department: ${letter.department}'),
                                  pw.Text('Personnel No: ${letter.personnelNo}'),
                                  pw.Text('CNIC: ${letter.cnic}'),
                                  pw.Text('Status: ${letter.status.name.toUpperCase()}'),
                                ],
                              ),
                              pw.SizedBox(height: 16),
                              pw.Text(
                                'Suffering From: ${letter.sufferingFrom.trim().isEmpty ? '________________' : letter.sufferingFrom}',
                              ),
                              pw.SizedBox(height: 16),
                              pw.Text(
                                'The patient is being referred to you for ${letter.referredFor.trim().isEmpty ? letter.specialist : letter.referredFor}',
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 20),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.center,
                          children: [
                            pw.Container(
                              width: 90,
                              height: 90,
                              decoration: pw.BoxDecoration(
                                border: pw.Border.all(color: PdfColors.grey600),
                              ),
                              child: employeeImage != null
                                  ? pw.Image(employeeImage, fit: pw.BoxFit.cover)
                                  : pw.Center(
                                      child: pw.Text(
                                        'No Image',
                                        style: const pw.TextStyle(fontSize: 10),
                                      ),
                                    ),
                            ),
                            pw.SizedBox(height: 12),
                            pw.SizedBox(
                              width: 90,
                              height: 90,
                              child: pw.BarcodeWidget(
                                barcode: pw.Barcode.qrCode(),
                                data: letter.qrPayload,
                                width: 90,
                                height: 90,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              '[Scan Here]',
                              style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 20),
                    pw.Divider(),
                    pw.SizedBox(height: 16),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Entitlement for admission'),
                        pw.SizedBox(height: 28),
                        pw.Text('______________________________'),
                        pw.SizedBox(height: 8),
                        pw.Text('Signature of the Patient/Employee'),
                        pw.SizedBox(height: 18),
                        pw.Text('Date ___________________________'),
                      ],
                    ),
                    pw.Spacer(),
                    pw.Text(
                      'INSTRUCTION TO HOSPITALS / SPECIALISTS / LAB / X-RAYS',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        decoration: pw.TextDecoration.underline,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      '*The above filled in columns must be verified with employee identity card and medical card before treatment/admission.',
                    ),
                  ],
                ),
                if (statusStamp != null)
                  pw.Positioned(
                    right: 10,
                    bottom: 85,
                    child: pw.SizedBox(
                      width: 150,
                      height: 150,
                      child: statusStamp,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );

    final bytes = await pdf.save();
    _storePdf(cacheKey, bytes);
    return bytes;
  }

  static Future<void> printReferenceLetter(ReferenceLetter letter) async {
    final bytes = await buildReferenceLetterPdf(letter);
    await Printing.layoutPdf(
      name: 'reference_letter_${letter.id}.pdf',
      onLayout: (_) async => bytes,
    );
  }

  static Future<void> downloadReferenceLetter(ReferenceLetter letter) async {
    final bytes = await buildReferenceLetterPdf(letter);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'reference_letter_${letter.id}.pdf',
    );
  }

  static void clearCache() {
    _pdfCache.clear();
    _pdfBuildFutures.clear();
    _imageCache.clear();
  }

  static Future<pw.MemoryImage?> _getApprovedStamp() {
    _approvedStampFuture ??= _loadAssetImage('assets/images/approved_stamp.png');
    return _approvedStampFuture!;
  }

  static Future<pw.MemoryImage?> _getRejectedStamp() {
    _rejectedStampFuture ??= _loadAssetImage('assets/images/rejected_stamp.png');
    return _rejectedStampFuture!;
  }

  static Future<pw.MemoryImage?> _loadAssetImage(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  static Future<pw.ImageProvider?> _getCachedImage(String source) {
    return _imageCache.putIfAbsent(source, () async {
      try {
        final normalized = source.trim();
        final base64Bytes = _decodeBase64Image(normalized);
        if (base64Bytes != null) {
          return pw.MemoryImage(base64Bytes);
        }

        if (normalized.startsWith('http://') || normalized.startsWith('https://')) {
          return await networkImage(normalized);
        }

        final data = await rootBundle.load(normalized);
        return pw.MemoryImage(data.buffer.asUint8List());
      } catch (_) {
        return null;
      }
    });
  }

  static Uint8List? _decodeBase64Image(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (!trimmed.startsWith('data:image')) return null;

    final commaIndex = trimmed.indexOf(',');
    if (commaIndex == -1) return null;

    try {
      return base64Decode(trimmed.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  static pw.Widget? _buildStatusStampWidget(
    ReferenceLetter letter, {
    pw.MemoryImage? approvedStampImage,
    pw.MemoryImage? rejectedStampImage,
  }) {
    if (letter.status == ReferenceLetterStatus.approved && approvedStampImage != null) {
      return pw.Image(approvedStampImage, fit: pw.BoxFit.contain);
    }

    if (letter.status == ReferenceLetterStatus.rejected && rejectedStampImage != null) {
      return pw.Image(rejectedStampImage, fit: pw.BoxFit.contain);
    }

    if (letter.status == ReferenceLetterStatus.approved) {
      return _buildFallbackStamp('APPROVED', PdfColor.fromHex('#12A847'));
    }

    if (letter.status == ReferenceLetterStatus.rejected) {
      return _buildFallbackStamp('REJECTED', PdfColor.fromHex('#D40000'));
    }

    if (letter.status == ReferenceLetterStatus.cancelled) {
      return _buildFallbackStamp('CANCELLED', PdfColors.grey600);
    }

    return null;
  }

  static pw.Widget _buildFallbackStamp(String label, PdfColor color) {
    return pw.Transform.rotate(
      angle: -0.28,
      child: pw.Container(
        alignment: pw.Alignment.center,
        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: pw.BoxDecoration(
          color: color,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Text(
          label,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  static String _buildCacheKey(ReferenceLetter letter) {
    return jsonEncode({
      'id': letter.id,
      'createdAt': letter.createdAt.toIso8601String(),
      'hospitalName': letter.hospitalName,
      'patientType': letter.patientType,
      'employeeName': letter.employeeName,
      'age': letter.age,
      'relation': letter.relation,
      'designation': letter.designation,
      'bps': letter.bps,
      'department': letter.department,
      'personnelNo': letter.personnelNo,
      'cnic': letter.cnic,
      'sufferingFrom': letter.sufferingFrom,
      'referredFor': letter.referredFor,
      'specialist': letter.specialist,
      'qrPayload': letter.qrPayload,
      'employeePhotoUrl': letter.employeePhotoUrl,
      'status': letter.status.name,
    });
  }

  static void _storePdf(String key, Uint8List bytes) {
    if (_pdfCache.length >= _maxPdfCacheEntries) {
      _pdfCache.remove(_pdfCache.keys.first);
    }
    _pdfCache[key] = bytes;
  }
}
