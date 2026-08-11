enum AppointmentStatus { pending, accepted, declined, completed }

class Appointment {
  final String id;
  final String referenceLetterId;
  final String employeeId;
  final String employeeName;
  final String doctorId;
  final String doctorName;
  final DateTime appointmentDateTime;
  final AppointmentStatus status;
  final String declineReason;

  const Appointment({
    required this.id,
    required this.referenceLetterId,
    required this.employeeId,
    required this.employeeName,
    required this.doctorId,
    required this.doctorName,
    required this.appointmentDateTime,
    required this.status,
    this.declineReason = '',
  });

  Appointment copyWith({
    AppointmentStatus? status,
    String? declineReason,
  }) {
    return Appointment(
      id: id,
      referenceLetterId: referenceLetterId,
      employeeId: employeeId,
      employeeName: employeeName,
      doctorId: doctorId,
      doctorName: doctorName,
      appointmentDateTime: appointmentDateTime,
      status: status ?? this.status,
      declineReason: declineReason ?? this.declineReason,
    );
  }
}
