
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../app.dart';
import '../../models/medical_report.dart';
import '../../models/user_profile.dart';
import '../../services/report_pdf_service.dart';

class DoctorReportPage extends StatefulWidget {
  final String appointmentId;

  const DoctorReportPage({super.key, required this.appointmentId});

  @override
  State<DoctorReportPage> createState() => _DoctorReportPageState();
}

class _DoctorReportPageState extends State<DoctorReportPage> {
  final hospitalController = TextEditingController();
  final consultantController = TextEditingController();
  final departmentController = TextEditingController();
  final appointmentDateController = TextEditingController();
  final genderController = TextEditingController();
  final ageController = TextEditingController();
  final contactController = TextEditingController();
  final cnicController = TextEditingController();
  final employeeNoController = TextEditingController();
  final designationController = TextEditingController();
  final presentingComplaintsController = TextEditingController();
  final clinicalFindingsController = TextEditingController();
  final diagnosisController = TextEditingController();
  final investigationsController = TextEditingController();
  final treatmentPlanController = TextEditingController();
  final doctorNotesController = TextEditingController();
  final adviceController = TextEditingController();
  final followUpController = TextEditingController();
  final workStatusController = TextEditingController();
  final referralHospitalController = TextEditingController();
  final referralSpecialistController = TextEditingController();
  final referralNotesController = TextEditingController();

  String? selectedHospital;
  String? selectedReferralHospital;
  String? selectedReferralSpecialist;
  bool referralNeeded = false;
  bool _loaded = false;
  bool _saving = false;

  final List<String> hospitalOptions = [
    'ADVANCE LAB',
    'AL-KHIDMAT WELFARE SOCIETY',
    'AL-TAMASH HOSPITAL',
    'ATIA GENERAL HOSPITAL MALIR',
    'AYESHA GENERAL HOSPITAL',
    'CREEK GENERAL HOSPITAL',
    'DAR UL SEHAT HOSPITAL',
    'DAR UL SHIFA GENERAL HOSPITAL',
    'DOW UNIVERSITY HOSPITAL',
    'DR. ESSA\'S LABORATORY',
    'DR SHAREEF HASHMANI EYE HOSPITAL',
    'DR. ZIAUDDIN HOSPITAL',
    'DR ZIA UDDIN HOSPITAL (KEEMARI)',
    'ESSA LAB',
    'FRIENDS MEDICAL STORE',
    'HILL PARK GENERAL HOSPITAL',
    'INFINITY EYE CARE CENTRE',
    'KARACHI ADVENTIST HOSPITAL',
    'KARACHI LABORATORY DIAGNOSTIC CENTER',
    'KHARADAR GENERAL HOSPITAL',
    'LIAQUAT NATIONAL HOSPITAL',
    'MAMJI HOSPITAL',
    'MURSHID HOSPITAL',
    'N.I.C.V.D',
    'NCCI',
    'OMI HOSPITAL',
    'PATEL HOSPITAL',
    'RAZIA MEDICAL COMPLEX',
    'SAIFEE HOSPITAL',
    'SINDH LAB',
    'TABBA HEART INSTITUTE',
  ]..sort();

  final List<String> referralSpecialistOptions = [
    'DR.KHALID AHMED KHALIL',
    'P.S KHATWANI',
    'M.C BHAJWANI',
    'DR IMTIAZ LONE',
    'DR ZAMAN SHAIKH',
    'DR SHARF ALI SHAH',
    'DR.SHAMS UL ARFEEN',
    'DR SHAMS UL ARFEEN',
    'DR.BASHIR DHARAJ',
    'DR DASRAT KUMAR RATHI',
  ]..sort();

  final List<String> medicineOptions = [
    'Paracetamol 500mg',
    'Paracetamol 650mg',
    'Ibuprofen 200mg',
    'Ibuprofen 400mg',
    'Diclofenac 50mg',
    'Naproxen 250mg',
    'Aspirin 75mg',
    'Aspirin 300mg',
    'Omeprazole 20mg',
    'Pantoprazole 40mg',
    'Esomeprazole 40mg',
    'Famotidine 20mg',
    'Domperidone 10mg',
    'Ondansetron 4mg',
    'Metoclopramide 10mg',
    'Cetirizine 10mg',
    'Loratadine 10mg',
    'Fexofenadine 120mg',
    'Montelukast 10mg',
    'Salbutamol 2mg',
    'Amoxicillin 500mg',
    'Co-Amoxiclav 625mg',
    'Azithromycin 250mg',
    'Azithromycin 500mg',
    'Ciprofloxacin 500mg',
    'Levofloxacin 500mg',
    'Doxycycline 100mg',
    'Metronidazole 400mg',
    'Fluconazole 150mg',
    'Albendazole 400mg',
    'Losartan 50mg',
    'Amlodipine 5mg',
    'Atenolol 50mg',
    'Bisoprolol 5mg',
    'Furosemide 40mg',
    'Metformin 500mg',
    'Metformin 850mg',
    'Glimepiride 2mg',
    'Insulin Regular 100IU/ml',
    'Rosuvastatin 10mg',
    'Atorvastatin 20mg',
    'Clopidogrel 75mg',
    'Levothyroxine 50mcg',
    'Vitamin D3 2000IU',
    'Calcium 500mg',
    'Iron Ferrous Sulfate 325mg',
    'Multivitamin 1 tab',
    'Prednisolone 5mg',
    'Hydrocortisone 10mg',
    'Loperamide 2mg',
  ]..sort();

  final List<String> doseOptions = [
    '1 tab',
    '2 tabs',
    '1 cap',
    '2 caps',
    '5 ml',
    '10 ml',
    '15 ml',
    '1 tsp',
    '2 tsp',
    '1 puff',
    '2 puffs',
    '1 sachet',
    '1 ampoule',
    '1 injection',
  ];

  final List<String> frequencyOptions = [
    'OD (once daily)',
    'BD (twice daily)',
    'TDS (three times daily)',
    'QID (four times daily)',
    'HS (at bedtime)',
    'SOS (as needed)',
    'Before meal',
    'After meal',
    'Morning only',
    'Evening only',
  ];

  final List<String> daysOptions = [
    '3 days',
    '5 days',
    '1 week',
    '2 week',
    '3 week',
    '4 week',
  ];

  final List<_MedicineRowData> _medicineRows = [];

  static const List<String> _structuredNoteLabels = [
    'Presenting Complaints',
    'Clinical Findings',
    'Investigations',
    'Treatment Plan',
    'Doctor Notes',
    'Advice',
    'Follow Up',
    'Work Status',
  ];

  @override
  void initState() {
    super.initState();
    _attachPreviewListeners();
  }


  void _ensureOption(List<String> options, String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) return;
    if (!options.contains(normalized)) {
      options.add(normalized);
      options.sort();
    }
  }

  void _syncReferralSelections({String? hospitalName, String? specialistName}) {
    _ensureOption(hospitalOptions, hospitalName ?? '');
    _ensureOption(referralSpecialistOptions, specialistName ?? '');
  }

  Map<String, String> _splitUsageAndDays(String raw) {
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

  void _attachPreviewListeners() {
    for (final controller in [
      hospitalController,
      consultantController,
      departmentController,
      appointmentDateController,
      genderController,
      ageController,
      contactController,
      cnicController,
      employeeNoController,
      designationController,
      presentingComplaintsController,
      clinicalFindingsController,
      diagnosisController,
      investigationsController,
      treatmentPlanController,
      doctorNotesController,
      adviceController,
      followUpController,
      workStatusController,
      referralHospitalController,
      referralSpecialistController,
      referralNotesController,
    ]) {
      controller.addListener(_refreshPreview);
    }
  }

  void _refreshPreview() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;

    final app = AppScope.of(context);
    final appointment = app.appointmentById(widget.appointmentId);
    final existing = app.reportByAppointmentId(widget.appointmentId);

    if (appointment != null) {
      final employee = app.employeeById(appointment.employeeId);
      final doctor = app.doctorById(appointment.doctorId);
      final hospital = doctor == null ? null : app.hospitalById(doctor.hospitalId);

      final initialHospital = (existing?.hospitalName ?? hospital?.name ?? '').trim();
      hospitalController.text = initialHospital;
      selectedHospital = initialHospital.isEmpty ? null : initialHospital;
      _syncReferralSelections(
        hospitalName: initialHospital,
        specialistName: existing?.referralSpecialist ?? appointment.doctorName,
      );

      consultantController.text = (existing?.consultantName ?? appointment.doctorName).trim();
      _syncReferralSelections(specialistName: consultantController.text);
      departmentController.text = existing?.department.isNotEmpty == true
          ? existing!.department
          : (doctor?.specialist.isNotEmpty == true
              ? doctor!.specialist
              : employee?.departmentName ?? '');
      appointmentDateController.text =
          existing?.appointmentDate ?? _formatDateTime(appointment.appointmentDateTime);
      genderController.text = existing?.gender ?? '';
      ageController.text = existing?.age ?? '';
      contactController.text = existing?.contactNo ?? employee?.phone ?? '';
      cnicController.text = existing?.cnic ?? '';
      employeeNoController.text =
          existing?.employeeNo ?? employee?.employeeNo ?? appointment.employeeId;
      designationController.text = existing?.designation ?? employee?.designation ?? '';
      diagnosisController.text = existing?.diagnosis ?? '';

      final existingNotes = existing?.doctorNotes ?? '';
      presentingComplaintsController.text = _extractStructuredSection(
        existingNotes,
        'Presenting Complaints',
      );
      clinicalFindingsController.text = _extractStructuredSection(
        existingNotes,
        'Clinical Findings',
      );
      investigationsController.text = _extractStructuredSection(
        existingNotes,
        'Investigations',
      );
      treatmentPlanController.text = _extractStructuredSection(
        existingNotes,
        'Treatment Plan',
      );
      doctorNotesController.text = _extractStructuredSection(
        existingNotes,
        'Doctor Notes',
        fallbackToRaw: true,
      );
      adviceController.text = _extractStructuredSection(existingNotes, 'Advice');
      followUpController.text = _extractStructuredSection(existingNotes, 'Follow Up');
      workStatusController.text = _extractStructuredSection(existingNotes, 'Work Status');

      referralNeeded = existing?.referralNeeded ?? false;
      referralHospitalController.text = existing?.referralHospital ?? initialHospital;
      selectedReferralHospital = referralHospitalController.text.trim().isEmpty
          ? null
          : referralHospitalController.text.trim();
      referralSpecialistController.text =
          existing?.referralSpecialist ?? appointment.doctorName;
      selectedReferralSpecialist = referralSpecialistController.text.trim().isEmpty
          ? null
          : referralSpecialistController.text.trim();
      _syncReferralSelections(
        hospitalName: referralHospitalController.text,
        specialistName: referralSpecialistController.text,
      );
      referralNotesController.text = existing?.referralNotes ?? '';

      _seedMedicineRows(existing?.medicines ?? const []);
    }

    if (_medicineRows.isEmpty) {
      _addMedicineRow();
    }

    _loaded = true;
  }

  void _seedMedicineRows(List<MedicalReportMedicine> medicines) {
    for (final row in _medicineRows) {
      row.dispose();
    }
    _medicineRows.clear();
    final source = medicines.isEmpty
        ? const [MedicalReportMedicine(name: '', quantity: '', usage: '')]
        : medicines;
    for (final medicine in source) {
      final usageParts = _splitUsageAndDays(medicine.usage);
      _medicineRows.add(
        _MedicineRowData(
          name: medicine.name,
          quantity: medicine.quantity,
          usage: usageParts['frequency'] ?? '',
          days: usageParts['days'] ?? '',
          onChanged: _refreshPreview,
        ),
      );
    }
  }

  void _addMedicineRow() {
    setState(() {
      _medicineRows.add(_MedicineRowData(onChanged: _refreshPreview));
    });
  }

  void _removeMedicineRow(int index) {
    if (_medicineRows.length == 1) {
      _medicineRows.first.clear();
      _refreshPreview();
      return;
    }
    setState(() {
      _medicineRows.removeAt(index).dispose();
    });
  }

  @override
  void dispose() {
    for (final row in _medicineRows) {
      row.dispose();
    }
    hospitalController.dispose();
    consultantController.dispose();
    departmentController.dispose();
    appointmentDateController.dispose();
    genderController.dispose();
    ageController.dispose();
    contactController.dispose();
    cnicController.dispose();
    employeeNoController.dispose();
    designationController.dispose();
    presentingComplaintsController.dispose();
    clinicalFindingsController.dispose();
    diagnosisController.dispose();
    investigationsController.dispose();
    treatmentPlanController.dispose();
    doctorNotesController.dispose();
    adviceController.dispose();
    followUpController.dispose();
    workStatusController.dispose();
    referralHospitalController.dispose();
    referralSpecialistController.dispose();
    referralNotesController.dispose();
    super.dispose();
  }

  bool _isCompactWidth(BuildContext context) =>
      MediaQuery.of(context).size.width < 430;

  EdgeInsets _fieldContentPadding(BuildContext context, {required bool multiline}) {
    final isCompact = _isCompactWidth(context);
    return EdgeInsets.symmetric(
      horizontal: isCompact ? 12 : 14,
      vertical: multiline ? (isCompact ? 10 : 12) : (isCompact ? 8 : 10),
    );
  }

  InputDecoration _fieldDecoration(
    BuildContext context,
    String label, {
    bool multiline = false,
  }) {
    final isCompact = _isCompactWidth(context);
    final borderRadius = BorderRadius.circular(isCompact ? 14 : 16);
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(fontSize: isCompact ? 13 : 14),
      floatingLabelStyle: TextStyle(fontSize: isCompact ? 13 : 14),
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: _fieldContentPadding(context, multiline: multiline),
      border: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Color(0xFFD5E8F6)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Color(0xFFD5E8F6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: Color(0xFF4AA3FF), width: 1.4),
      ),
    );
  }

  Widget _buildMedicineRow(int index, _MedicineRowData row) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = _isCompactWidth(context) || constraints.maxWidth < 720;

        final medicineField = _buildDropdownField(
          label: 'Medicine',
          value: row.nameController.text.trim().isEmpty
              ? null
              : row.nameController.text.trim(),
          items: medicineOptions,
          onChanged: (value) {
            setState(() {
              row.nameController.text = value ?? '';
            });
          },
        );

        final doseField = _buildDropdownField(
          label: 'Dose',
          value: row.quantityController.text.trim().isEmpty
              ? null
              : row.quantityController.text.trim(),
          items: doseOptions,
          onChanged: (value) {
            setState(() {
              row.quantityController.text = value ?? '';
            });
          },
        );

        final frequencyField = _buildDropdownField(
          label: 'Frequency',
          value: row.usageController.text.trim().isEmpty
              ? null
              : row.usageController.text.trim(),
          items: frequencyOptions,
          onChanged: (value) {
            setState(() {
              row.usageController.text = value ?? '';
            });
          },
        );

        final daysField = _buildDropdownField(
          label: 'Days',
          value: row.daysController.text.trim().isEmpty
              ? null
              : row.daysController.text.trim(),
          items: daysOptions,
          onChanged: (value) {
            setState(() {
              row.daysController.text = value ?? '';
            });
          },
        );

        final deleteButton = IconButton(
          tooltip: 'Remove medicine',
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          padding: EdgeInsets.zero,
          onPressed: () => _removeMedicineRow(index),
          icon: const Icon(Icons.delete_outline, size: 20),
        );

        if (isCompact) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: medicineField),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: doseField),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: frequencyField),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: daysField),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: deleteButton,
                  ),
                ],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 4, child: medicineField),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: doseField),
            const SizedBox(width: 8),
            Expanded(flex: 3, child: frequencyField),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: daysField),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: deleteButton,
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final appointment = app.appointmentById(widget.appointmentId);

    if (appointment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Medical Report')),
        body: const Center(child: Text('Appointment not found.')),
      );
    }

    final employee = app.employeeById(appointment.employeeId);
    final existingReport = app.reportByAppointmentId(widget.appointmentId);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: Text(existingReport == null ? 'Create Medical Report' : 'Edit Medical Report'),
        actions: [
          if (existingReport != null)
            IconButton(
              tooltip: 'Download PDF',
              onPressed: _saving ? null : () => _downloadExistingReport(existingReport),
              icon: const Icon(Icons.picture_as_pdf),
            ),
        ],
      ),
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(0.93),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeaderCard(
                employeeName: appointment.employeeName,
                employeeImageUrl: employee?.imageUrl ?? '',
                hospitalName: _resolvedHospitalName,
              ),
              const SizedBox(height: 12),
              _buildEmployeeSummaryCard(employee),
              const SizedBox(height: 12),
              _buildSectionTitle('Facility & Consultation Details'),
              const SizedBox(height: 8),
              _buildDropdownField(
                label: 'Hospital Name',
                value: selectedHospital,
                items: hospitalOptions,
                onChanged: (value) {
                  setState(() {
                    selectedHospital = value;
                    hospitalController.text = value ?? '';
                    if (referralHospitalController.text.trim().isEmpty) {
                      referralHospitalController.text = value ?? '';
                      selectedReferralHospital = value;
                    }
                    _syncReferralSelections(hospitalName: value);
                  });
                },
              ),
              const SizedBox(height: 8),
              _buildField(consultantController, 'Consultant / Doctor Name'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildField(departmentController, 'Department')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildField(appointmentDateController, 'Report / Appointment Date')),
                ],
              ),
              const SizedBox(height: 12),
              _buildSectionTitle('Patient Information'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildField(genderController, 'Gender')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildField(ageController, 'Age')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildField(contactController, 'Contact No')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildField(cnicController, 'CNIC')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildField(employeeNoController, 'Employee No')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildField(designationController, 'Designation')),
                ],
              ),
              const SizedBox(height: 12),
              _buildSectionTitle('Clinical Assessment'),
              const SizedBox(height: 10),
              _buildField(
                presentingComplaintsController,
                'Presenting Complaints / Symptoms',
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              _buildField(
                clinicalFindingsController,
                'Clinical Findings / Examination',
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              _buildField(diagnosisController, 'Provisional / Final Diagnosis', maxLines: 4),
              const SizedBox(height: 8),
              _buildField(
                investigationsController,
                'Investigations / Lab Tests',
                maxLines: 4,
              ),
              const SizedBox(height: 12),
              _buildSectionTitle('Medications & Treatment Plan'),
              const SizedBox(height: 8),
              ...List.generate(_medicineRows.length, (index) {
                final row = _medicineRows[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: _buildMedicineRow(index, row),
                    ),
                  ),
                );
              }),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _addMedicineRow,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Medicine'),
                ),
              ),
              const SizedBox(height: 8),
              _buildField(
                treatmentPlanController,
                'Treatment Plan / Procedures',
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              _buildField(
                doctorNotesController,
                'Doctor Notes',
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              _buildField(
                adviceController,
                'Advice / Recommendations',
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildField(followUpController, 'Follow Up Instructions')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildField(workStatusController, 'Work Status / Fitness')),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: referralNeeded,
                        onChanged: (value) => setState(() => referralNeeded = value),
                        title: const Text('Referral Required'),
                        subtitle: const Text('Enable if the patient needs external referral'),
                      ),
                      if (referralNeeded) ...[
                        const SizedBox(height: 10),
                        _buildDropdownField(
                          label: 'Referral Hospital',
                          value: selectedReferralHospital,
                          items: hospitalOptions,
                          onChanged: (value) {
                            setState(() {
                              selectedReferralHospital = value;
                              referralHospitalController.text = value ?? '';
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildDropdownField(
                          label: 'Referral Specialist / Consultant',
                          value: selectedReferralSpecialist,
                          items: referralSpecialistOptions,
                          onChanged: (value) {
                            setState(() {
                              selectedReferralSpecialist = value;
                              referralSpecialistController.text = value ?? '';
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildField(referralNotesController, 'Referral Notes', maxLines: 4),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildPreviewCard(appointment.employeeName),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : () => _saveReport(downloadAfterSave: false),
                      child: Text(
                        _saving
                            ? 'Saving...'
                            : existingReport == null
                                ? 'Save Medical Report'
                                : 'Update Medical Report',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : () => _saveReport(downloadAfterSave: true),
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('Save & PDF'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  String get _resolvedHospitalName {
    final selected = (selectedHospital ?? '').trim();
    if (selected.isNotEmpty) return selected;
    final typed = hospitalController.text.trim();
    return typed.isEmpty ? 'Selected Hospital' : typed;
  }

  Widget _buildHeaderCard({
    required String employeeName,
    required String employeeImageUrl,
    required String hospitalName,
  }) {
    final imageProvider = _buildEmployeeImageProvider(employeeImageUrl);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 78,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: imageProvider != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image(
                        image: imageProvider,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _avatarFallback(employeeName),
                      ),
                    )
                  : _avatarFallback(employeeName),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hospitalName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Professional Medical Report',
                    style: TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    employeeName,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
        ),
      ),
    );
  }

  ImageProvider<Object>? _buildEmployeeImageProvider(String imageValue) {
    final trimmed = imageValue.trim();
    if (trimmed.isEmpty) return null;

    final memoryBytes = _decodeBase64Image(trimmed);
    if (memoryBytes != null) {
      return MemoryImage(memoryBytes);
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return NetworkImage(trimmed);
    }

    return null;
  }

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

  Widget _buildEmployeeSummaryCard(UserProfile? employee) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Employee Snapshot'),
            const SizedBox(height: 8),
            Wrap(
              runSpacing: 8,
              spacing: 12,
              children: [
                _metaChip('Employee No', employeeNoController.text),
                _metaChip('Designation', designationController.text),
                _metaChip('Department', departmentController.text),
                _metaChip('Contact', contactController.text),
                _metaChip('CNIC', cnicController.text),
                _metaChip('Gender', genderController.text),
                _metaChip('Age', ageController.text),
                _metaChip('Status', employee?.employeeStatus ?? 'Employee'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8FC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, height: 1.4),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: _safe(value)),
          ],
        ),
      ),
    );
  }

  Widget _avatarFallback(String employeeName) {
    final initial = employeeName.trim().isEmpty ? 'P' : employeeName.trim()[0].toUpperCase();
    return Center(
      child: CircleAvatar(radius: 20, child: Text(initial, style: const TextStyle(fontSize: 14))),
    );
  }

  Widget _buildSectionTitle(String title) {
    final isCompact = _isCompactWidth(context);
    return Text(
      title,
      style: TextStyle(
        fontSize: isCompact ? 16 : 17,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    final isCompact = _isCompactWidth(context);
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(fontSize: isCompact ? 13 : 14),
      decoration: _fieldDecoration(
        context,
        label,
        multiline: maxLines > 1,
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final isCompact = _isCompactWidth(context);
    return DropdownButtonFormField<String>(
      value: (value != null && items.contains(value)) ? value : null,
      isExpanded: true,
      style: TextStyle(fontSize: isCompact ? 13 : 14, color: Colors.black87),
      iconSize: isCompact ? 20 : 24,
      decoration: _fieldDecoration(context, label),
      items: items
          .map(
            (item) => DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: isCompact ? 12 : 13),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildPreviewCard(String employeeName) {
    return Card(
      margin: EdgeInsets.zero,
      color: const Color(0xFFEEF4FA),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Live Report Summary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Hospital: ${_safe(_resolvedHospitalName)}'),
            Text('Patient: ${_safe(employeeName)}'),
            Text('Consultant: ${_safe(consultantController.text)}'),
            Text('Diagnosis: ${_safe(diagnosisController.text)}'),
            Text('Medicines: ${_safe(_medicineSummaryText)}'),
            Text('Referral: ${referralNeeded ? _safe(referralHospitalController.text) : 'Not required'}'),
          ],
        ),
      ),
    );
  }

  String get _medicineSummaryText {
    final items = _buildMedicines();
    if (items.isEmpty) return '-';
    return items
        .map((item) {
          final parts = [item.name, item.quantity, item.usage]
              .where((value) => value.trim().isNotEmpty)
              .toList();
          return parts.join(' - ');
        })
        .join(', ');
  }

  Future<void> _saveReport({required bool downloadAfterSave}) async {
    final app = AppScope.of(context);
    final appointment = app.appointmentById(widget.appointmentId);
    if (appointment == null) {
      _show('Appointment not found');
      return;
    }

    final hospitalName = _resolvedHospitalName;
    final consultantName = consultantController.text.trim();
    if (hospitalName.isEmpty || hospitalName == 'Selected Hospital') {
      _show('Hospital name is required');
      return;
    }
    if (consultantName.isEmpty) {
      _show('Consultant name is required');
      return;
    }
    if (departmentController.text.trim().isEmpty) {
      _show('Department is required');
      return;
    }
    if (presentingComplaintsController.text.trim().isEmpty) {
      _show('Presenting complaints are required');
      return;
    }
    if (diagnosisController.text.trim().isEmpty) {
      _show('Diagnosis is required');
      return;
    }

    final medicines = _buildMedicines();
    if (medicines.isEmpty) {
      _show('At least one medicine is required');
      return;
    }

    if (referralNeeded && referralHospitalController.text.trim().isEmpty) {
      _show('Referral hospital is required');
      return;
    }
    if (referralNeeded && referralSpecialistController.text.trim().isEmpty) {
      _show('Referral specialist is required');
      return;
    }

    setState(() => _saving = true);

    final result = app.submitMedicalReport(
      appointmentId: widget.appointmentId,
      hospitalName: hospitalName,
      consultantName: consultantName,
      department: departmentController.text.trim(),
      appointmentDate: appointmentDateController.text.trim(),
      gender: genderController.text.trim(),
      age: ageController.text.trim(),
      contactNo: contactController.text.trim(),
      cnic: cnicController.text.trim(),
      employeeNo: employeeNoController.text.trim(),
      designation: designationController.text.trim(),
      diagnosis: diagnosisController.text.trim(),
      medicines: medicines,
      doctorNotes: _composeStructuredNotes(),
      referralNeeded: referralNeeded,
      referralHospital: referralHospitalController.text.trim(),
      referralSpecialist: referralSpecialistController.text.trim(),
      referralNotes: referralNotesController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _saving = false);
    _show(result.message);

    if (result.success && downloadAfterSave) {
      final savedReport = app.reportByAppointmentId(widget.appointmentId);
      if (savedReport != null) {
        await ReportPdfService.printMedicalReport(savedReport);
      }
    }
  }

  Future<void> _downloadExistingReport(MedicalReport report) async {
    await ReportPdfService.printMedicalReport(report);
  }

  List<MedicalReportMedicine> _buildMedicines() {
    return _medicineRows
        .map(
          (row) => MedicalReportMedicine(
            name: row.nameController.text.trim(),
            quantity: row.quantityController.text.trim(),
            usage: row.buildUsageValue(),
          ),
        )
        .where((item) => item.name.trim().isNotEmpty)
        .toList(growable: false);
  }

  String _composeStructuredNotes() {
    final sections = <String>[];
    _appendNoteSection(sections, 'Presenting Complaints', presentingComplaintsController.text);
    _appendNoteSection(sections, 'Clinical Findings', clinicalFindingsController.text);
    _appendNoteSection(sections, 'Investigations', investigationsController.text);
    _appendNoteSection(sections, 'Treatment Plan', treatmentPlanController.text);
    _appendNoteSection(sections, 'Doctor Notes', doctorNotesController.text);
    _appendNoteSection(sections, 'Advice', adviceController.text);
    _appendNoteSection(sections, 'Follow Up', followUpController.text);
    _appendNoteSection(sections, 'Work Status', workStatusController.text);
    return sections.join('\n\n');
  }

  void _appendNoteSection(List<String> sections, String title, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    sections.add('$title:\n$trimmed');
  }

  String _extractStructuredSection(
    String raw,
    String title, {
    bool fallbackToRaw = false,
  }) {
    final source = raw.trim();
    if (source.isEmpty) return '';
    final marker = '$title:\n';
    final start = source.indexOf(marker);
    if (start == -1) {
      return fallbackToRaw ? source : '';
    }
    final contentStart = start + marker.length;
    var nextIndex = source.length;
    for (final label in _structuredNoteLabels) {
      if (label == title) continue;
      final candidate = source.indexOf('\n\n$label:\n', contentStart);
      if (candidate != -1 && candidate < nextIndex) {
        nextIndex = candidate;
      }
    }
    return source.substring(contentStart, nextIndex).trim();
  }

  String _formatDateTime(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.year}-$month-$day $hour:$minute';
  }

  String _safe(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? '-' : trimmed;
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _MedicineRowData {
  final TextEditingController nameController;
  final TextEditingController quantityController;
  final TextEditingController usageController;
  final TextEditingController daysController;

  _MedicineRowData({
    String name = '',
    String quantity = '',
    String usage = '',
    String days = '',
    VoidCallback? onChanged,
  })  : nameController = TextEditingController(text: name),
        quantityController = TextEditingController(text: quantity),
        usageController = TextEditingController(text: usage),
        daysController = TextEditingController(text: days) {
    if (onChanged != null) {
      nameController.addListener(onChanged);
      quantityController.addListener(onChanged);
      usageController.addListener(onChanged);
      daysController.addListener(onChanged);
    }
  }

  String buildUsageValue() {
    final frequency = usageController.text.trim();
    final days = daysController.text.trim();
    if (frequency.isEmpty) return days;
    if (days.isEmpty) return frequency;
    return '$frequency | $days';
  }

  void clear() {
    nameController.clear();
    quantityController.clear();
    usageController.clear();
    daysController.clear();
  }

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    usageController.dispose();
    daysController.dispose();
  }
}
