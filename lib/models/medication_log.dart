class MedicationLog {
  final int? id;
  final int medicationId;
  final String date;
  final bool morningTaken;
  final bool noonTaken;
  final bool eveningTaken;
  final bool bedtimeTaken;

  MedicationLog({
    this.id,
    required this.medicationId,
    required this.date,
    this.morningTaken = false,
    this.noonTaken = false,
    this.eveningTaken = false,
    this.bedtimeTaken = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medication_id': medicationId,
      'date': date,
      'morning_taken': morningTaken ? 1 : 0,
      'noon_taken': noonTaken ? 1 : 0,
      'evening_taken': eveningTaken ? 1 : 0,
      'bedtime_taken': bedtimeTaken ? 1 : 0,
    };
  }

  factory MedicationLog.fromMap(Map<String, dynamic> map) {
    return MedicationLog(
      id: map['id'],
      medicationId: map['medication_id'],
      date: map['date'],
      morningTaken: map['morning_taken'] == 1,
      noonTaken: map['noon_taken'] == 1,
      eveningTaken: map['evening_taken'] == 1,
      bedtimeTaken: map['bedtime_taken'] == 1,
    );
  }

  MedicationLog copyWith({
    int? id,
    int? medicationId,
    String? date,
    bool? morningTaken,
    bool? noonTaken,
    bool? eveningTaken,
    bool? bedtimeTaken,
  }) {
    return MedicationLog(
      id: id ?? this.id,
      medicationId: medicationId ?? this.medicationId,
      date: date ?? this.date,
      morningTaken: morningTaken ?? this.morningTaken,
      noonTaken: noonTaken ?? this.noonTaken,
      eveningTaken: eveningTaken ?? this.eveningTaken,
      bedtimeTaken: bedtimeTaken ?? this.bedtimeTaken,
    );
  }

  int get totalDoses {
    int count = 0;
    if (morningTaken) count++;
    if (noonTaken) count++;
    if (eveningTaken) count++;
    if (bedtimeTaken) count++;
    return count;
  }

  bool get isComplete {
    // This would need to be compared against the medication's dosing schedule
    // For now, return true if any dose was taken
    return morningTaken || noonTaken || eveningTaken || bedtimeTaken;
  }
}

