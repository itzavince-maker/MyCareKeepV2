import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../models/medication.dart';
import '../models/medication_log.dart';
import '../theme/app_theme.dart';

class MedicationLogScreen extends StatefulWidget {
  const MedicationLogScreen({super.key});

  @override
  State<MedicationLogScreen> createState() => _MedicationLogScreenState();
}

class _MedicationLogScreenState extends State<MedicationLogScreen> {
  List<Medication> _activeMedications = [];
  List<MedicationLog> _todayLogs = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  bool _isWeeklyView = false;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final medications = await DatabaseService.instance.getAllMedications();
      final activeMedications = medications.where((med) => med.isActive).toList();
      
      final todayString = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final logs = await DatabaseService.instance.getMedicationLogsForDate(todayString);
      
      setState(() {
        _activeMedications = activeMedications;
        _todayLogs = logs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading medication log: $e')),
        );
      }
    }
  }

  Future<void> _toggleMedicationDose(Medication medication, String timeSlot) async {
    final todayString = DateFormat('yyyy-MM-dd').format(_selectedDate);
    
    // Find existing log or create new one
    MedicationLog? existingLog = _todayLogs.firstWhere(
      (log) => log.medicationId == medication.id,
      orElse: () => MedicationLog(
        medicationId: medication.id!,
        date: todayString,
      ),
    );

    bool isNewLog = !_todayLogs.any((log) => log.medicationId == medication.id);
    
    // Update the log based on time slot
    MedicationLog updatedLog = existingLog.copyWith(
      morningTaken: timeSlot == 'morning' ? !existingLog.morningTaken : existingLog.morningTaken,
      noonTaken: timeSlot == 'noon' ? !existingLog.noonTaken : existingLog.noonTaken,
      eveningTaken: timeSlot == 'evening' ? !existingLog.eveningTaken : existingLog.eveningTaken,
      bedtimeTaken: timeSlot == 'bedtime' ? !existingLog.bedtimeTaken : existingLog.bedtimeTaken,
    );

    try {
      if (isNewLog) {
        await DatabaseService.instance.insertMedicationLog(updatedLog);
        _todayLogs.add(updatedLog);
      } else {
        await DatabaseService.instance.updateMedicationLog(updatedLog);
        final index = _todayLogs.indexWhere((log) => log.medicationId == medication.id);
        if (index != -1) {
          _todayLogs[index] = updatedLog;
        }
      }
      
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating medication log: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isWeeklyView ? 'Weekly Log' : 'Daily Log'),
        actions: [
          IconButton(
            icon: Icon(_isWeeklyView ? Icons.calendar_view_day : Icons.calendar_view_week),
            onPressed: () {
              setState(() {
                _isWeeklyView = !_isWeeklyView;
              });
              _loadData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _activeMedications.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    _buildDateSelector(),
                    Expanded(
                      child: _isWeeklyView ? _buildWeeklyView() : _buildDailyView(),
                    ),
                  ],
                ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                _selectedDate = _selectedDate.subtract(const Duration(days: 1));
              });
              _loadData();
            },
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Center(
              child: Text(
                DateFormat('EEEE, MMM dd, yyyy').format(_selectedDate),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: _selectedDate.isBefore(DateTime.now()) ? () {
              setState(() {
                _selectedDate = _selectedDate.add(const Duration(days: 1));
              });
              _loadData();
            } : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medication,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 24),
            Text(
              'No Active Medications',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add medications to your list to start logging doses',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyView() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _activeMedications.length,
            itemBuilder: (context, index) {
              final medication = _activeMedications[index];
              return _buildMedicationLogCard(medication);
            },
          ),
        ),
        _buildNotesSection(),
      ],
    );
  }

  Widget _buildWeeklyView() {
    final weekStart = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    final weekDays = List.generate(7, (index) => weekStart.add(Duration(days: index)));
    
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: weekDays.length,
            itemBuilder: (context, index) {
              final day = weekDays[index];
              final isToday = day.day == DateTime.now().day && 
                             day.month == DateTime.now().month && 
                             day.year == DateTime.now().year;
              return _buildWeeklyDayCard(day, isToday);
            },
          ),
        ),
        _buildNotesSection(),
      ],
    );
  }

  Widget _buildWeeklyDayCard(DateTime day, bool isToday) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  DateFormat('EEEE, MMM dd').format(day),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isToday ? Colors.blue : null,
                  ),
                ),
                if (isToday) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Today',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            ..._activeMedications.map((medication) => _buildWeeklyMedicationRow(medication, day)),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyMedicationRow(Medication medication, DateTime day) {
    final dayString = DateFormat('yyyy-MM-dd').format(day);
    final log = _todayLogs.firstWhere(
      (l) => l.medicationId == medication.id && l.date == dayString,
      orElse: () => MedicationLog(
        medicationId: medication.id!,
        date: dayString,
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medication.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (medication.strength != null)
                  Text(
                    medication.strength!,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          _buildWeeklyDosingIndicators(medication, log),
        ],
      ),
    );
  }

  Widget _buildWeeklyDosingIndicators(Medication medication, MedicationLog log) {
    return Row(
      children: [
        if (medication.morning)
          _buildWeeklyDoseIndicator('M', log.morningTaken, AppTheme.morningColor),
        if (medication.noon)
          _buildWeeklyDoseIndicator('N', log.noonTaken, AppTheme.noonColor),
        if (medication.evening)
          _buildWeeklyDoseIndicator('E', log.eveningTaken, AppTheme.eveningColor),
        if (medication.bedtime)
          _buildWeeklyDoseIndicator('B', log.bedtimeTaken, AppTheme.bedtimeColor),
      ],
    );
  }

  Widget _buildWeeklyDoseIndicator(String label, bool isTaken, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: 4),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isTaken ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: isTaken ? Colors.white : color,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Notes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(
              hintText: 'Add notes about your day, side effects, or observations...',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.note_add),
            ),
            maxLines: 3,
            onChanged: (value) {
              // Auto-save notes as user types
              _saveNotes();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _saveNotes() async {
    // This would save notes to a separate table or shared preferences
    // For now, we'll just store in memory
    // In a real app, you'd want to persist this data
  }

  Widget _buildMedicationLogCard(Medication medication) {
    final log = _todayLogs.firstWhere(
      (l) => l.medicationId == medication.id,
      orElse: () => MedicationLog(
        medicationId: medication.id!,
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      ),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Medication header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.medication,
                    color: Colors.blue.shade700,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medication.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (medication.strength != null)
                        Text(
                          medication.strength!,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
                _buildComplianceIndicator(log, medication),
              ],
            ),
            const SizedBox(height: 16),
            
            // Dosing buttons
            _buildDosingButtons(medication, log),
          ],
        ),
      ),
    );
  }

  Widget _buildComplianceIndicator(MedicationLog log, Medication medication) {
    final totalDoses = medication.dosingTimes.length;
    final takenDoses = log.totalDoses;
    
    if (totalDoses == 0) return const SizedBox.shrink();
    
    final percentage = takenDoses / totalDoses;
    Color color;
    
    if (percentage == 1.0) {
      color = Colors.green;
    } else if (percentage >= 0.5) {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        '$takenDoses/$totalDoses',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildDosingButtons(Medication medication, MedicationLog log) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (medication.morning)
          _buildDosingButton(
            timeSlot: 'morning',
            label: 'Morning',
            icon: Icons.wb_sunny,
            color: AppTheme.morningColor,
            isTaken: log.morningTaken,
            medication: medication,
          ),
        if (medication.noon)
          _buildDosingButton(
            timeSlot: 'noon',
            label: 'Noon',
            icon: Icons.wb_sunny_outlined,
            color: AppTheme.noonColor,
            isTaken: log.noonTaken,
            medication: medication,
          ),
        if (medication.evening)
          _buildDosingButton(
            timeSlot: 'evening',
            label: 'Evening',
            icon: Icons.wb_twilight,
            color: AppTheme.eveningColor,
            isTaken: log.eveningTaken,
            medication: medication,
          ),
        if (medication.bedtime)
          _buildDosingButton(
            timeSlot: 'bedtime',
            label: 'Bedtime',
            icon: Icons.nights_stay,
            color: AppTheme.bedtimeColor,
            isTaken: log.bedtimeTaken,
            medication: medication,
          ),
      ],
    );
  }

  Widget _buildDosingButton({
    required String timeSlot,
    required String label,
    required IconData icon,
    required Color color,
    required bool isTaken,
    required Medication medication,
  }) {
    return InkWell(
      onTap: () => _toggleMedicationDose(medication, timeSlot),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: isTaken ? Colors.black : color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isTaken ? Colors.black : color,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isTaken ? Colors.white : color,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isTaken ? Colors.white : color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (isTaken)
              const Icon(
                Icons.check_circle,
                color: Colors.white,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}

