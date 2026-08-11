
import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/utils/formatters.dart';
import '../../models/appointment.dart';
import '../../models/reference_letter.dart';

class EmployeeBookAppointmentPage extends StatefulWidget {
  const EmployeeBookAppointmentPage({super.key, this.appointment});

  final Appointment? appointment;

  @override
  State<EmployeeBookAppointmentPage> createState() =>
      _EmployeeBookAppointmentPageState();
}

class _EmployeeBookAppointmentPageState
    extends State<EmployeeBookAppointmentPage> {
  String? letterId;
  DateTime? selectedDateTime;

  bool get isEditMode => widget.appointment != null;

  @override
  void initState() {
    super.initState();
    letterId = widget.appointment?.referenceLetterId;
    selectedDateTime = widget.appointment?.appointmentDateTime;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final approvedLetters = app.myApprovedLetters;

    ReferenceLetter? selectedLetter;
    if (letterId != null) {
      for (final item in approvedLetters) {
        if (item.id == letterId) {
          selectedLetter = item;
          break;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Appointment' : 'Book Appointment'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (approvedLetters.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No approved reference letter found. Please wait for approval before booking an appointment.',
                ),
              ),
            )
          else ...[
            DropdownButtonFormField<String>(
              value: letterId,
              decoration: const InputDecoration(
                labelText: 'Approved Reference Letter',
                border: OutlineInputBorder(),
              ),
              items: approvedLetters
                  .map(
                    (item) => DropdownMenuItem(
                      value: item.id,
                      child: Text('${item.id} • ${item.doctorName}'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  letterId = value;
                });
              },
            ),
            if (selectedLetter != null) ...[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditMode
                            ? 'Selected Reference Letter for Edit'
                            : 'Selected Reference Letter',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text('Hospital: ${selectedLetter.hospitalName}'),
                      Text('Doctor: ${selectedLetter.doctorName}'),
                      Text('Specialist: ${selectedLetter.specialist}'),
                      Text(
                        'Status: ${selectedLetter.status.name.toUpperCase()}',
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 120)),
                  initialDate: selectedDateTime ?? DateTime.now(),
                );
                if (!mounted || date == null) return;

                final initialTime = selectedDateTime == null
                    ? const TimeOfDay(hour: 8, minute: 0)
                    : TimeOfDay(
                        hour: selectedDateTime!.hour,
                        minute: selectedDateTime!.minute,
                      );

                final time = await showTimePicker(
                  context: context,
                  initialTime: initialTime,
                );
                if (!mounted || time == null) return;

                setState(() {
                  selectedDateTime = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  );
                });
              },
              icon: const Icon(Icons.access_time),
              label: Text(
                selectedDateTime == null
                    ? 'Choose Date & Time'
                    : formatReadable(selectedDateTime!),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                if (letterId == null || selectedDateTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Select a letter and appointment slot'),
                    ),
                  );
                  return;
                }

                final result = isEditMode
                    ? app.updateAppointment(
                        appointmentId: widget.appointment!.id,
                        letterId: letterId!,
                        slot: selectedDateTime!,
                      )
                    : app.bookAppointment(
                        letterId: letterId!,
                        slot: selectedDateTime!,
                      );

                if (result.success) {
                  Navigator.of(context).pop();
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result.message)),
                );
              },
              child: Text(
                isEditMode
                    ? 'Update Appointment'
                    : 'Submit Appointment Request',
              ),
            ),
            const SizedBox(height: 18),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Rule applied: employee cannot book outside doctor working hours (8:00 AM to 5:00 PM).',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
