
// import 'package:flutter/material.dart';
// import 'package:qr_flutter/qr_flutter.dart';

// import '../../app.dart';
// import '../../models/reference_letter.dart';
// import '../../services/reference_letter_pdf_service.dart';
// import '../../state/app_controller.dart';

// class EmployeeGenerateReferencePage extends StatefulWidget {
//   const EmployeeGenerateReferencePage({super.key});

//   @override
//   State<EmployeeGenerateReferencePage> createState() =>
//       _EmployeeGenerateReferencePageState();
// }

// class _EmployeeGenerateReferencePageState
//     extends State<EmployeeGenerateReferencePage> {
//   String? selectedHospitalId;
//   String? selectedSpecialist;

//   ReferenceLetter? _latestReferenceLetter(AppController app) {
//     if (app.myLetters.isEmpty) return null;

//     final letters = [...app.myLetters]
//       ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

//     return letters.first;
//   }

//   Future<void> _downloadReferenceLetter(ReferenceLetter letter) async {
//     try {
//       await ReferenceLetterPdfService.downloadReferenceLetter(letter);

//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Reference letter PDF ready for download/share.'),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to download PDF: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   Future<void> _printReferenceLetter(ReferenceLetter letter) async {
//     try {
//       await ReferenceLetterPdfService.printReferenceLetter(letter);
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to print PDF: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   Future<void> _confirmDeleteLatestLetter(
//     BuildContext context,
//     ReferenceLetter letter,
//   ) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Delete Reference Letter'),
//         content: Text(
//           'Are you sure you want to delete reference letter ${letter.id}? This action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('No'),
//           ),
//           FilledButton(
//             style: FilledButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () => Navigator.pop(dialogContext, true),
//             child: const Text('Yes, Delete'),
//           ),
//         ],
//       ),
//     );

//     if (confirmed == true && context.mounted) {
//       _handleDeleteLatestLetter(context, letter);
//     }
//   }

//   void _handleDeleteLatestLetter(BuildContext context, ReferenceLetter letter) {
//     final app = AppScope.of(context);
//     final result = app.deleteReferenceLetter(letterId: letter.id);

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(result.message)),
//     );

//     if (result.success) {
//       setState(() {});
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final app = AppScope.of(context);
//     final specialists = selectedHospitalId == null
//         ? <String>[]
//         : app.specialistsForHospital(selectedHospitalId!);
//     final latest = _latestReferenceLetter(app);

//     return Scaffold(
//       appBar: AppBar(title: const Text('Generate Reference Letter')),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           DropdownButtonFormField<String>(
//             value: selectedHospitalId,
//             decoration: const InputDecoration(
//               labelText: 'Select Hospital',
//               border: OutlineInputBorder(),
//             ),
//             items: app.hospitals
//                 .map(
//                   (hospital) => DropdownMenuItem(
//                     value: hospital.id,
//                     child: Text('${hospital.name} (${hospital.city})'),
//                   ),
//                 )
//                 .toList(),
//             onChanged: (value) {
//               setState(() {
//                 selectedHospitalId = value;
//                 selectedSpecialist = null;
//               });
//             },
//           ),
//           const SizedBox(height: 14),
//           DropdownButtonFormField<String>(
//             value: selectedSpecialist,
//             decoration: const InputDecoration(
//               labelText: 'Select Specialist',
//               border: OutlineInputBorder(),
//             ),
//             items: specialists
//                 .map(
//                   (item) => DropdownMenuItem(
//                     value: item,
//                     child: Text(item),
//                   ),
//                 )
//                 .toList(),
//             onChanged: specialists.isEmpty
//                 ? null
//                 : (value) {
//                     setState(() {
//                       selectedSpecialist = value;
//                     });
//                   },
//           ),
//           const SizedBox(height: 18),
//           SizedBox(
//             width: double.infinity,
//             child: FilledButton(
//               onPressed: () async {
//                 if (selectedHospitalId == null || selectedSpecialist == null) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text('Hospital and specialist are required'),
//                     ),
//                   );
//                   return;
//                 }

//                 final result = app.generateReferenceLetter(
//                   hospitalId: selectedHospitalId!,
//                   specialist: selectedSpecialist!,
//                 );

//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text(result.message)),
//                 );

//                 if (result.success) {
//                   setState(() {
//                     selectedHospitalId = null;
//                     selectedSpecialist = null;
//                   });

//                   final latestLetter = _latestReferenceLetter(app);
//                   if (latestLetter != null) {
//                     await ReferenceLetterPdfService.warmUpReferenceLetterPdf(
//                       latestLetter,
//                     );
//                   }
//                 }
//               },
//               child: const Text('Generate Now'),
//             ),
//           ),
//           const SizedBox(height: 18),
//           if (latest != null) ...[
//             const Text(
//               'Latest Reference Letter Preview',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
//             ),
//             const SizedBox(height: 10),
//             _ReferenceLetterPreview(letter: latest),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => EmployeeReferenceLetterDetailsPage(
//                             letter: latest,
//                           ),
//                         ),
//                       );
//                     },
//                     icon: const Icon(Icons.visibility_outlined),
//                     label: const Text('View Details'),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () => _downloadReferenceLetter(latest),
//                     icon: const Icon(Icons.download_outlined),
//                     label: const Text('Download PDF'),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () => _printReferenceLetter(latest),
//                     icon: const Icon(Icons.print_outlined),
//                     label: const Text('Print PDF'),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: Colors.red,
//                     ),
//                     onPressed: latest.status == ReferenceLetterStatus.pending ||
//                             latest.status == ReferenceLetterStatus.rejected ||
//                             latest.status == ReferenceLetterStatus.cancelled
//                         ? () => _confirmDeleteLatestLetter(context, latest)
//                         : null,
//                     icon: const Icon(Icons.delete_outline),
//                     label: const Text('Delete Letter'),
//                   ),
//                 ),
//               ],
//             ),
//           ] else
//             const Card(
//               child: Padding(
//                 padding: EdgeInsets.all(16),
//                 child: Text('No reference letter generated yet.'),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// class EmployeeReferenceLetterDetailsPage extends StatelessWidget {
//   final ReferenceLetter letter;

//   const EmployeeReferenceLetterDetailsPage({
//     super.key,
//     required this.letter,
//   });

//   Future<void> _downloadReferenceLetter(BuildContext context) async {
//     try {
//       await ReferenceLetterPdfService.downloadReferenceLetter(letter);

//       if (!context.mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Reference letter PDF ready for download/share.'),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e) {
//       if (!context.mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to download PDF: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   Future<void> _printReferenceLetter(BuildContext context) async {
//     try {
//       await ReferenceLetterPdfService.printReferenceLetter(letter);
//     } catch (e) {
//       if (!context.mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to print PDF: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Reference Letter Details'),
//         actions: [
//           IconButton(
//             tooltip: 'Download PDF',
//             onPressed: () => _downloadReferenceLetter(context),
//             icon: const Icon(Icons.download_outlined),
//           ),
//           IconButton(
//             tooltip: 'Print PDF',
//             onPressed: () => _printReferenceLetter(context),
//             icon: const Icon(Icons.print_outlined),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: _ReferenceLetterPreview(letter: letter),
//       ),
//     );
//   }
// }

// class _ReferenceLetterPreview extends StatelessWidget {
//   final ReferenceLetter letter;

//   const _ReferenceLetterPreview({required this.letter});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: const [
//                       Text(
//                         '( I.R & WELFARE DEPARTMENT )',
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 18,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                       SizedBox(height: 8),
//                       Text(
//                         'REFERENCE LETTER',
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 20,
//                           decoration: TextDecoration.underline,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       letter.id,
//                       style: const TextStyle(fontWeight: FontWeight.w700),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       '${letter.createdAt.day}-${letter.createdAt.month}-${letter.createdAt.year}',
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             Text(
//               letter.hospitalName,
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 18,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Center(
//               child: Text(
//                 letter.patientType.trim().isEmpty ? 'RETIRED' : letter.patientType,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 18,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             Wrap(
//               spacing: 20,
//               runSpacing: 12,
//               children: [
//                 Text('Name: ${letter.employeeName}'),
//                 Text('Age: ${letter.age}'),
//                 Text('Relation: ${letter.relation}'),
//                 Text('Designation: ${letter.designation}'),
//                 Text('BPS: ${letter.bps}'),
//                 Text('Department: ${letter.department}'),
//                 Text('Personnel No: ${letter.personnelNo}'),
//                 Text('CNIC: ${letter.cnic}'),
//                 Text('Status: ${letter.status.name.toUpperCase()}'),
//               ],
//             ),
//             const SizedBox(height: 18),
//             Text(
//               'Suffering From: ${letter.sufferingFrom.isEmpty ? '________________' : letter.sufferingFrom}',
//             ),
//             const SizedBox(height: 18),
//             Text(
//               'The patient is being referred to you for ${letter.referredFor.isEmpty ? letter.specialist : letter.referredFor}',
//               style: const TextStyle(fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 18),
//             const Divider(),
//             const SizedBox(height: 12),
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: const [
//                       SizedBox(height: 18),
//                       Text('Entitlement for admission'),
//                       SizedBox(height: 28),
//                       Text('______________________________'),
//                       SizedBox(height: 8),
//                       Text('Signature of the Patient/Employee'),
//                       SizedBox(height: 18),
//                       Text('Date ___________________________'),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 20),
//                 Column(
//                   children: [
//                     Container(
//                       width: 110,
//                       height: 110,
//                       color: Colors.white,
//                       child: QrImageView(
//                         data: letter.qrPayload,
//                         size: 110,
//                         backgroundColor: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Container(
//                       width: 110,
//                       height: 120,
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.black26),
//                       ),
//                       child: letter.employeePhotoUrl.isNotEmpty
//                           ? Image.network(
//                               letter.employeePhotoUrl,
//                               fit: BoxFit.cover,
//                               errorBuilder: (_, __, ___) =>
//                                   const Icon(Icons.person, size: 48),
//                             )
//                           : const Icon(Icons.person, size: 48),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),
//             const Text(
//               'INSTRUCTION TO HOSPITALS / SPECIALISTS / LAB / X-RAYS',
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 18,
//                 decoration: TextDecoration.underline,
//               ),
//             ),
//             const SizedBox(height: 10),
//             const Text(
//               '*The above filled in columns must be verified with employee identity card and medical card before treatment/admission.',
//             ),
//             if (letter.status == ReferenceLetterStatus.approved) ...[
//               const SizedBox(height: 24),
//               const Align(
//                 alignment: Alignment.centerRight,
//                 child: _LetterStatusStamp(
//                   label: 'APPROVED',
//                   borderColor: Colors.red,
//                   fillColor: Color(0xFFFFEBEE),
//                   textColor: Colors.red,
//                 ),
//               ),
//             ],
//             if (letter.status == ReferenceLetterStatus.rejected) ...[
//               const SizedBox(height: 24),
//               const Align(
//                 alignment: Alignment.centerRight,
//                 child: _LetterStatusStamp(
//                   label: 'REJECTED',
//                   borderColor: Colors.red,
//                   fillColor: Color(0xFFFFEBEE),
//                   textColor: Colors.red,
//                 ),
//               ),
//             ],
//             if (letter.status == ReferenceLetterStatus.cancelled) ...[
//               const SizedBox(height: 24),
//               const Align(
//                 alignment: Alignment.centerRight,
//                 child: _LetterStatusStamp(
//                   label: 'CANCELLED',
//                   borderColor: Colors.grey,
//                   fillColor: Color(0xFFEEEEEE),
//                   textColor: Colors.black54,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _LetterStatusStamp extends StatelessWidget {
//   final String label;
//   final Color borderColor;
//   final Color fillColor;
//   final Color textColor;

//   const _LetterStatusStamp({
//     required this.label,
//     required this.borderColor,
//     required this.fillColor,
//     required this.textColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Transform.rotate(
//       angle: -0.18,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//         decoration: BoxDecoration(
//           border: Border.all(color: borderColor, width: 3),
//           borderRadius: BorderRadius.circular(10),
//           color: fillColor,
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             color: textColor,
//             fontSize: 18,
//             fontWeight: FontWeight.w900,
//             letterSpacing: 1.5,
//           ),
//         ),
//       ),
//     );
//   }
// }

























import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app.dart';
import '../../models/reference_letter.dart';
import '../../services/reference_letter_pdf_service.dart';
import '../../state/app_controller.dart';

class EmployeeGenerateReferencePage extends StatefulWidget {
  const EmployeeGenerateReferencePage({super.key});

  @override
  State<EmployeeGenerateReferencePage> createState() =>
      _EmployeeGenerateReferencePageState();
}

class _EmployeeGenerateReferencePageState
    extends State<EmployeeGenerateReferencePage> {
  String? selectedHospitalId;
  String? selectedSpecialist;

  ReferenceLetter? _latestReferenceLetter(AppController app) {
    if (app.myLetters.isEmpty) return null;

    final letters = [...app.myLetters]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return letters.first;
  }

  Future<void> _downloadReferenceLetter(ReferenceLetter letter) async {
    try {
      await ReferenceLetterPdfService.downloadReferenceLetter(letter);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reference letter PDF ready for download/share.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _printReferenceLetter(ReferenceLetter letter) async {
    try {
      await ReferenceLetterPdfService.printReferenceLetter(letter);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to print PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _confirmDeleteLatestLetter(
    BuildContext context,
    ReferenceLetter letter,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Reference Letter'),
        content: Text(
          'Are you sure you want to delete reference letter ${letter.id}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('No'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Yes, Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      _handleDeleteLatestLetter(context, letter);
    }
  }

  void _handleDeleteLatestLetter(BuildContext context, ReferenceLetter letter) {
    final app = AppScope.of(context);
    final result = app.deleteReferenceLetter(letterId: letter.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );

    if (result.success) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final specialists = selectedHospitalId == null
        ? <String>[]
        : app.specialistsForHospital(selectedHospitalId!);
    final latest = _latestReferenceLetter(app);

    return Scaffold(
      appBar: AppBar(title: const Text('Generate Reference Letter')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: selectedHospitalId,
            decoration: const InputDecoration(
              labelText: 'Select Hospital',
              border: OutlineInputBorder(),
            ),
            items: app.hospitals
                .map(
                  (hospital) => DropdownMenuItem(
                    value: hospital.id,
                    child: Text('${hospital.name} (${hospital.city})'),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedHospitalId = value;
                selectedSpecialist = null;
              });
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: selectedSpecialist,
            decoration: const InputDecoration(
              labelText: 'Select Specialist',
              border: OutlineInputBorder(),
            ),
            items: specialists
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: specialists.isEmpty
                ? null
                : (value) {
                    setState(() {
                      selectedSpecialist = value;
                    });
                  },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () async {
                if (selectedHospitalId == null || selectedSpecialist == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Hospital and specialist are required'),
                    ),
                  );
                  return;
                }

                final result = app.generateReferenceLetter(
                  hospitalId: selectedHospitalId!,
                  specialist: selectedSpecialist!,
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result.message)),
                );

                if (result.success) {
                  setState(() {
                    selectedHospitalId = null;
                    selectedSpecialist = null;
                  });

                  final latestLetter = _latestReferenceLetter(app);
                  if (latestLetter != null) {
                    await ReferenceLetterPdfService.warmUpReferenceLetterPdf(
                      latestLetter,
                    );
                  }
                }
              },
              child: const Text('Generate Now'),
            ),
          ),
          const SizedBox(height: 18),
          if (latest != null) ...[
            const Text(
              'Latest Reference Letter Preview',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            _ReferenceLetterPreview(letter: latest),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmployeeReferenceLetterDetailsPage(
                            letter: latest,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadReferenceLetter(latest),
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Download PDF'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _printReferenceLetter(latest),
                    icon: const Icon(Icons.print_outlined),
                    label: const Text('Print PDF'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                    onPressed: latest.status == ReferenceLetterStatus.pending ||
                            latest.status == ReferenceLetterStatus.rejected ||
                            latest.status == ReferenceLetterStatus.cancelled
                        ? () => _confirmDeleteLatestLetter(context, latest)
                        : null,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete Letter'),
                  ),
                ),
              ],
            ),
          ] else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No reference letter generated yet.'),
              ),
            ),
        ],
      ),
    );
  }
}

class EmployeeReferenceLetterDetailsPage extends StatelessWidget {
  final ReferenceLetter letter;

  const EmployeeReferenceLetterDetailsPage({
    super.key,
    required this.letter,
  });

  Future<void> _downloadReferenceLetter(BuildContext context) async {
    try {
      await ReferenceLetterPdfService.downloadReferenceLetter(letter);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reference letter PDF ready for download/share.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _printReferenceLetter(BuildContext context) async {
    try {
      await ReferenceLetterPdfService.printReferenceLetter(letter);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to print PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reference Letter Details'),
        actions: [
          IconButton(
            tooltip: 'Download PDF',
            onPressed: () => _downloadReferenceLetter(context),
            icon: const Icon(Icons.download_outlined),
          ),
          IconButton(
            tooltip: 'Print PDF',
            onPressed: () => _printReferenceLetter(context),
            icon: const Icon(Icons.print_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _ReferenceLetterPreview(letter: letter),
      ),
    );
  }
}

class _ReferenceLetterPreview extends StatelessWidget {
  final ReferenceLetter letter;

  const _ReferenceLetterPreview({required this.letter});

  Uint8List? _decodeBase64Image(String value) {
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

  Widget _buildEmployeePhoto(String imageSource) {
    final trimmed = imageSource.trim();
    final memoryBytes = _decodeBase64Image(trimmed);

    if (memoryBytes != null) {
      return Image.memory(
        memoryBytes,
        fit: BoxFit.cover,
        width: 110,
        height: 120,
        errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 48),
      );
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        fit: BoxFit.cover,
        width: 110,
        height: 120,
        errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 48),
      );
    }

    return const Icon(Icons.person, size: 48);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: const [
                      Text(
                        '( I.R & WELFARE DEPARTMENT )',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'REFERENCE LETTER',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      letter.id,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${letter.createdAt.day}-${letter.createdAt.month}-${letter.createdAt.year}',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              letter.hospitalName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                letter.patientType.trim().isEmpty ? 'RETIRED' : letter.patientType,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 20,
              runSpacing: 12,
              children: [
                Text('Name: ${letter.employeeName}'),
                Text('Age: ${letter.age}'),
                Text('Relation: ${letter.relation}'),
                Text('Designation: ${letter.designation}'),
                Text('BPS: ${letter.bps}'),
                Text('Department: ${letter.department}'),
                Text('Personnel No: ${letter.personnelNo}'),
                Text('CNIC: ${letter.cnic}'),
                Text('Status: ${letter.status.name.toUpperCase()}'),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Suffering From: ${letter.sufferingFrom.isEmpty ? '________________' : letter.sufferingFrom}',
            ),
            const SizedBox(height: 18),
            Text(
              'The patient is being referred to you for ${letter.referredFor.isEmpty ? letter.specialist : letter.referredFor}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SizedBox(height: 18),
                      Text('Entitlement for admission'),
                      SizedBox(height: 28),
                      Text('______________________________'),
                      SizedBox(height: 8),
                      Text('Signature of the Patient/Employee'),
                      SizedBox(height: 18),
                      Text('Date ___________________________'),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      color: Colors.white,
                      child: QrImageView(
                        data: letter.qrPayload,
                        size: 110,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 110,
                      height: 120,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black26),
                      ),
                      child: _buildEmployeePhoto(letter.employeePhotoUrl),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'INSTRUCTION TO HOSPITALS / SPECIALISTS / LAB / X-RAYS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '*The above filled in columns must be verified with employee identity card and medical card before treatment/admission.',
            ),
            if (letter.status == ReferenceLetterStatus.approved) ...[
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerRight,
                child: _LetterStatusStamp(
                  label: 'APPROVED',
                  borderColor: Colors.red,
                  fillColor: Color(0xFFFFEBEE),
                  textColor: Colors.red,
                ),
              ),
            ],
            if (letter.status == ReferenceLetterStatus.rejected) ...[
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerRight,
                child: _LetterStatusStamp(
                  label: 'REJECTED',
                  borderColor: Colors.red,
                  fillColor: Color(0xFFFFEBEE),
                  textColor: Colors.red,
                ),
              ),
            ],
            if (letter.status == ReferenceLetterStatus.cancelled) ...[
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerRight,
                child: _LetterStatusStamp(
                  label: 'CANCELLED',
                  borderColor: Colors.grey,
                  fillColor: Color(0xFFEEEEEE),
                  textColor: Colors.black54,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LetterStatusStamp extends StatelessWidget {
  final String label;
  final Color borderColor;
  final Color fillColor;
  final Color textColor;

  const _LetterStatusStamp({
    required this.label,
    required this.borderColor,
    required this.fillColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.18,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: borderColor, width: 3),
          borderRadius: BorderRadius.circular(10),
          color: fillColor,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}