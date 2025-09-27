class Medication {
  final int? id;
  final String name;
  final String? strength;
  final int frequency;
  final String usageMethod;
  final bool morning;
  final bool noon;
  final bool evening;
  final bool bedtime;
  final DateTime? startDate;
  final DateTime? stopDate;
  final String? stopReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  Medication({
    this.id,
    required this.name,
    this.strength,
    required this.frequency,
    required this.usageMethod,
    this.morning = false,
    this.noon = false,
    this.evening = false,
    this.bedtime = false,
    this.startDate,
    this.stopDate,
    this.stopReason,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'strength': strength,
      'frequency': frequency,
      'usage_method': usageMethod,
      'morning': morning ? 1 : 0,
      'noon': noon ? 1 : 0,
      'evening': evening ? 1 : 0,
      'bedtime': bedtime ? 1 : 0,
      'start_date': startDate?.toIso8601String(),
      'stop_date': stopDate?.toIso8601String(),
      'stop_reason': stopReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'],
      name: map['name'],
      strength: map['strength'],
      frequency: map['frequency'],
      usageMethod: map['usage_method'],
      morning: map['morning'] == 1,
      noon: map['noon'] == 1,
      evening: map['evening'] == 1,
      bedtime: map['bedtime'] == 1,
      startDate: map['start_date'] != null ? DateTime.parse(map['start_date']) : null,
      stopDate: map['stop_date'] != null ? DateTime.parse(map['stop_date']) : null,
      stopReason: map['stop_reason'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Medication copyWith({
    int? id,
    String? name,
    String? strength,
    int? frequency,
    String? usageMethod,
    bool? morning,
    bool? noon,
    bool? evening,
    bool? bedtime,
    DateTime? startDate,
    DateTime? stopDate,
    String? stopReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      strength: strength ?? this.strength,
      frequency: frequency ?? this.frequency,
      usageMethod: usageMethod ?? this.usageMethod,
      morning: morning ?? this.morning,
      noon: noon ?? this.noon,
      evening: evening ?? this.evening,
      bedtime: bedtime ?? this.bedtime,
      startDate: startDate ?? this.startDate,
      stopDate: stopDate ?? this.stopDate,
      stopReason: stopReason ?? this.stopReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isActive {
    if (startDate == null) return false;
    if (stopDate != null) return DateTime.now().isBefore(stopDate!);
    return DateTime.now().isAfter(startDate!);
  }

  List<String> get dosingTimes {
    List<String> times = [];
    if (morning) times.add('Morning');
    if (noon) times.add('Noon');
    if (evening) times.add('Evening');
    if (bedtime) times.add('Bedtime');
    return times;
  }
}

