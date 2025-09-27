class Note {
  final int? id;
  final String type; // 'initial' or 'follow_up'
  final String title;
  final String? content;
  final DateTime? appointmentDate;
  final String? healthcareProvider;
  final String? specialty;
  final String? diagnosis;
  final DateTime? followUpDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    this.id,
    required this.type,
    required this.title,
    this.content,
    this.appointmentDate,
    this.healthcareProvider,
    this.specialty,
    this.diagnosis,
    this.followUpDate,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'content': content,
      'appointment_date': appointmentDate?.toIso8601String(),
      'healthcare_provider': healthcareProvider,
      'specialty': specialty,
      'diagnosis': diagnosis,
      'follow_up_date': followUpDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      type: map['type'],
      title: map['title'],
      content: map['content'],
      appointmentDate: map['appointment_date'] != null ? DateTime.parse(map['appointment_date']) : null,
      healthcareProvider: map['healthcare_provider'],
      specialty: map['specialty'],
      diagnosis: map['diagnosis'],
      followUpDate: map['follow_up_date'] != null ? DateTime.parse(map['follow_up_date']) : null,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Note copyWith({
    int? id,
    String? type,
    String? title,
    String? content,
    DateTime? appointmentDate,
    String? healthcareProvider,
    String? specialty,
    String? diagnosis,
    DateTime? followUpDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      healthcareProvider: healthcareProvider ?? this.healthcareProvider,
      specialty: specialty ?? this.specialty,
      diagnosis: diagnosis ?? this.diagnosis,
      followUpDate: followUpDate ?? this.followUpDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isInitialAppointment => type == 'initial';
  bool get isFollowUpAppointment => type == 'follow_up';
}

