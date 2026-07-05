class PatientBackground {
  final String id;
  final String patientId;
  final String type;
  final String description;
  final DateTime createdAt;

  const PatientBackground({
    required this.id,
    required this.patientId,
    required this.type,
    required this.description,
    required this.createdAt,
  });

  PatientBackground copyWith({
    String? id,
    String? patientId,
    String? type,
    String? description,
    DateTime? createdAt,
  }) {
    return PatientBackground(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      type: type ?? this.type,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
