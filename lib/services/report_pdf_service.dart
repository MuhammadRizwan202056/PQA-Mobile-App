
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/medical_report.dart';

class ReportPdfService {
  static const List<String> _labels = [
    'Presenting Complaints',
    'Clinical Findings',
    'Investigations',
    'Treatment Plan',
    'Doctor Notes',
    'Advice',
    'Follow Up',
    'Work Status',
  ];

  static Future<void> printMedicalReport(MedicalReport report) async {
    await Printing.layoutPdf(
      name: 'medical_report_${report.employeeName.replaceAll(' ', '_')}.pdf',
      onLayout: (_) => _buildPdf(report),
    );
  }

  static Future<Uint8List> _buildPdf(MedicalReport report) async {
    final pdf = pw.Document();
    final logo = await _loadPqaLogo();
    final employeePhoto = await _loadEmployeePhoto(report.employeeImageUrl);

    final presentingComplaints = _extractSection(report.doctorNotes, 'Presenting Complaints');
    final clinicalFindings = _extractSection(report.doctorNotes, 'Clinical Findings');
    final investigations = _extractSection(report.doctorNotes, 'Investigations');
    final treatmentPlan = _extractSection(report.doctorNotes, 'Treatment Plan');
    final doctorNotes = _extractSection(report.doctorNotes, 'Doctor Notes', fallbackToRaw: true);
    final advice = _extractSection(report.doctorNotes, 'Advice');
    final followUp = _extractSection(report.doctorNotes, 'Follow Up');
    final workStatus = _extractSection(report.doctorNotes, 'Work Status');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(12),
        build: (context) => [
          pw.Container(
            height: PdfPageFormat.a4.height - 24,
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.blueGrey300),
              borderRadius: pw.BorderRadius.circular(12),
              color: PdfColors.white,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (logo != null)
                      pw.Container(
                        width: 52,
                        height: 52,
                        margin: const pw.EdgeInsets.only(right: 10),
                        child: pw.Image(logo, fit: pw.BoxFit.contain),
                      )
                    else
                      pw.Container(
                        width: 52,
                        height: 52,
                        margin: const pw.EdgeInsets.only(right: 10),
                        alignment: pw.Alignment.center,
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: PdfColors.grey400),
                          borderRadius: pw.BorderRadius.circular(8),
                        ),
                        child: pw.Text('PQA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            report.hospitalName,
                            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            'Professional Medical Report',
                            style: const pw.TextStyle(fontSize: 9, color: PdfColors.blueGrey700),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text('Consultant: ${_safe(report.consultantName)}', style: const pw.TextStyle(fontSize: 8)),
                          pw.Text('Department: ${_safe(report.department)}', style: const pw.TextStyle(fontSize: 8)),
                          pw.Text('Date: ${_safe(report.appointmentDate)}', style: const pw.TextStyle(fontSize: 8)),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    _employeePhotoBox(employeePhoto, report.employeeName),
                  ],
                ),
                pw.SizedBox(height: 10),
                _sectionHeader('Patient Information'),
                pw.SizedBox(height: 8),
                _twoColumnInfoRow(
                  _infoChip('Patient Name', report.employeeName),
                  _infoChip('Employee No', report.employeeNo),
                ),
                _twoColumnInfoRow(
                  _infoChip('Designation', report.designation),
                  _infoChip('Gender', report.gender),
                ),
                _twoColumnInfoRow(
                  _infoChip('Age', report.age),
                  _infoChip('Contact', report.contactNo),
                ),
                _twoColumnInfoRow(
                  _infoChip('CNIC', report.cnic),
                  null,
                ),
                pw.SizedBox(height: 8),
                _sectionHeader('Clinical Summary'),
                pw.SizedBox(height: 8),
                _twoColumnDetailRow(
                  'Presenting Complaints',
                  presentingComplaints,
                  'Clinical Findings',
                  clinicalFindings,
                ),
                _twoColumnDetailRow(
                  'Diagnosis',
                  report.diagnosis,
                  'Investigations',
                  investigations,
                ),
                _twoColumnDetailRow(
                  'Treatment Plan',
                  treatmentPlan,
                  'Doctor Notes',
                  doctorNotes,
                ),
                _twoColumnDetailRow(
                  'Advice',
                  advice,
                  'Follow Up',
                  followUp,
                ),
                _twoColumnDetailRow(
                  'Work Status',
                  workStatus,
                  '',
                  '',
                ),
                pw.SizedBox(height: 8),
                _sectionHeader('Medicines'),
                pw.SizedBox(height: 8),
                _medicineTable(report.cleanedMedicines),
                if (report.referralNeeded || report.hasReferralDetails) ...[
                  pw.SizedBox(height: 8),
                  _sectionHeader('Referral Details'),
                  pw.SizedBox(height: 8),
                  _detailBlock('Referral Hospital', report.referralHospital),
                  _detailBlock('Referral Specialist', report.referralSpecialist),
                  _detailBlock('Referral Notes', report.referralNotes),
                ],
                pw.SizedBox(height: 12),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Container(height: 1, color: PdfColors.grey500),
                          pw.SizedBox(height: 2),
                          pw.Text('Doctor Signature / Stamp', style: const pw.TextStyle(fontSize: 8)),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Container(height: 1, color: PdfColors.grey500),
                          pw.SizedBox(height: 2),
                          pw.Text('Patient Acknowledgement', style: const pw.TextStyle(fontSize: 8)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _sectionHeader(String title) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Text(
        title,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      ),
    );
  }

  static pw.Widget _twoColumnDetailRow(
    String leftLabel,
    String leftValue,
    String rightLabel,
    String rightValue,
  ) {
    final hasRight = rightLabel.trim().isNotEmpty;
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: _detailCard(leftLabel, leftValue)),
          if (hasRight) pw.SizedBox(width: 6),
          pw.Expanded(
            child: hasRight ? _detailCard(rightLabel, rightValue) : pw.SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  static pw.Widget _detailCard(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5)),
          pw.SizedBox(height: 2),
          pw.Text(_safe(value), style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
    );
  }

  static pw.Widget _detailBlock(String label, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return pw.SizedBox.shrink();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5)),
          pw.SizedBox(height: 2),
          pw.Text(trimmed, style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
    );
  }

  static pw.Widget _twoColumnInfoRow(pw.Widget left, pw.Widget? right) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: left),
          pw.SizedBox(width: 6),
          pw.Expanded(child: right ?? pw.SizedBox.shrink()),
        ],
      ),
    );
  }

  static pw.Widget _infoChip(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.RichText(
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: '$label: ',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.TextSpan(text: _safe(value)),
          ],
        ),
      ),
    );
  }

  static pw.Widget _medicineTable(List<MedicalReportMedicine> medicines) {
    if (medicines.isEmpty) {
      return pw.Text('No medicines added.');
    }
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
      columnWidths: const {
        0: pw.FlexColumnWidth(4),
        1: pw.FlexColumnWidth(2),
        2: pw.FlexColumnWidth(3),
        3: pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.blue50),
          children: [
            _tableCell('Medicine', isHeader: true),
            _tableCell('Dose', isHeader: true),
            _tableCell('Frequency', isHeader: true),
            _tableCell('Days', isHeader: true),
          ],
        ),
        ...medicines.map(
          (medicine) {
            final usageParts = _splitUsageAndDays(medicine.usage);
            return pw.TableRow(
              children: [
                _tableCell(_safe(medicine.name)),
                _tableCell(_safe(medicine.quantity)),
                _tableCell(_safe(usageParts['frequency'] ?? '')),
                _tableCell(_safe(usageParts['days'] ?? '')),
              ],
            );
          },
        ),
      ],
    );
  }

  static pw.Widget _tableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: isHeader ? pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8) : const pw.TextStyle(fontSize: 7.5),
      ),
    );
  }

  static String _extractSection(String raw, String title, {bool fallbackToRaw = false}) {
    final source = raw.trim();
    if (source.isEmpty) return '';
    final marker = '$title:\n';
    final start = source.indexOf(marker);
    if (start == -1) {
      return fallbackToRaw ? source : '';
    }
    final contentStart = start + marker.length;
    var nextIndex = source.length;
    for (final label in _labels) {
      if (label == title) continue;
      final candidate = source.indexOf('\n\n$label:\n', contentStart);
      if (candidate != -1 && candidate < nextIndex) {
        nextIndex = candidate;
      }
    }
    return source.substring(contentStart, nextIndex).trim();
  }

  static Map<String, String> _splitUsageAndDays(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return {'frequency': '', 'days': ''};
    }
    final parts = trimmed.split('|').map((part) => part.trim()).toList();
    if (parts.length >= 2) {
      return {'frequency': parts[0], 'days': parts[1]};
    }
    return {'frequency': trimmed, 'days': ''};
  }

  static String _safe(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? '-' : trimmed;
  }

  static pw.Widget _employeePhotoBox(pw.ImageProvider? image, String employeeName) {
    return pw.Container(
      width: 52,
      height: 62,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: image != null
          ? pw.ClipRRect(
              horizontalRadius: 6,
              verticalRadius: 6,
              child: pw.Image(image, fit: pw.BoxFit.cover, width: 52, height: 62),
            )
          : pw.Text(
              employeeName.trim().isEmpty ? 'EMP' : employeeName.trim().substring(0, 1).toUpperCase(),
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
    );
  }

  static Future<pw.ImageProvider?> _loadEmployeePhoto(String imageUrl) async {
    final normalized = imageUrl.trim();
    if (normalized.isEmpty) return null;

    final base64Bytes = _decodeBase64Image(normalized);
    if (base64Bytes != null) {
      return pw.MemoryImage(base64Bytes);
    }

    if (!normalized.startsWith('http://') && !normalized.startsWith('https://')) {
      return null;
    }

    try {
      return await networkImage(normalized);
    } catch (_) {
      return null;
    }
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

  static Future<pw.MemoryImage?> _loadPqaLogo() async {
    try {
      final data = await rootBundle.load('assets/images/pqa_logo.png');
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }
}
