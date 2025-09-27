class Appointment {
  final int? id;
  final String title;
  final DateTime date;
  final String? time;
  final String? healthcareProvider;
  final String? specialty;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Appointment({
    this.id,
    required this.title,
    required this.date,
    this.time,
    this.healthcareProvider,
    this.specialty,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String().split('T')[0], // Store only date part
      'time': time,
      'healthcare_provider': healthcareProvider,
      'specialty': specialty,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'],
      title: map['title'],
      date: DateTime.parse(map['date']),
      time: map['time'],
      healthcareProvider: map['healthcare_provider'],
      specialty: map['specialty'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Appointment copyWith({
    int? id,
    String? title,
    DateTime? date,
    String? time,
    String? healthcareProvider,
    String? specialty,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      healthcareProvider: healthcareProvider ?? this.healthcareProvider,
      specialty: specialty ?? this.specialty,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool get isPast {
    final now = DateTime.now();
    return date.isBefore(DateTime(now.year, now.month, now.day));
  }

  bool get isUpcoming {
    return !isPast && !isToday;
  }
}

