import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../models/note.dart';
import '../models/appointment.dart';
import '../models/todo_item.dart';
import '../models/medication.dart';
import 'notes_screen.dart';
import 'calendar_screen.dart';
import 'medications_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Note> _recentNotes = [];
  List<Appointment> _upcomingAppointments = [];
  List<TodoItem> _pendingTodos = [];
  List<Medication> _activeMedications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final notes = await DatabaseService.instance.getAllNotes();
      final appointments = await DatabaseService.instance.getAllAppointments();
      final todos = await DatabaseService.instance.getAllTodoItems();
      final medications = await DatabaseService.instance.getAllMedications();

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      setState(() {
        // Get recent notes (last 5)
        _recentNotes = notes.take(5).toList();

        // Get upcoming appointments (next 7 days)
        _upcomingAppointments = appointments
            .where((apt) => apt.date.isAfter(today) || apt.isToday)
            .take(5)
            .toList();

        // Get pending todos
        _pendingTodos = todos.where((todo) => !todo.completed).take(5).toList();

        // Get active medications
        _activeMedications = medications.where((med) => med.isActive).toList();

        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading dashboard: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyCareKeep'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'dashboard_fab',
        onPressed: _showQuickAdd,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeCard(),
                    const SizedBox(height: 16),
                    _buildQuickStats(),
                    const SizedBox(height: 16),
                    _buildRecentNotes(),
                    const SizedBox(height: 16),
                    _buildUpcomingAppointments(),
                    const SizedBox(height: 16),
                    _buildPendingTodos(),
                    const SizedBox(height: 16),
                    _buildActiveMedications(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWelcomeCard() {
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Track your health journey with ease',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Active Medications',
            '${_activeMedications.length}',
            Icons.medication,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Upcoming Appointments',
            '${_upcomingAppointments.length}',
            Icons.calendar_today,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Pending Tasks',
            '${_pendingTodos.length}',
            Icons.task_alt,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentNotes() {
    return _buildSectionCard(
      'Recent Notes',
      _recentNotes,
      (note) => _buildNoteItem(note),
      Icons.note,
      onViewAll: () {
        // Navigate to notes screen
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const NotesScreen()),
        );
      },
    );
  }

  Widget _buildUpcomingAppointments() {
    return _buildSectionCard(
      'Upcoming Appointments',
      _upcomingAppointments,
      (appointment) => _buildAppointmentItem(appointment),
      Icons.calendar_today,
      onViewAll: () {
        // Navigate to calendar screen
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const CalendarScreen()),
        );
      },
    );
  }

  Widget _buildPendingTodos() {
    return _buildSectionCard(
      'Pending Tasks',
      _pendingTodos,
      (todo) => _buildTodoItem(todo),
      Icons.task_alt,
    );
  }

  Widget _buildActiveMedications() {
    return _buildSectionCard(
      'Active Medications',
      _activeMedications,
      (medication) => _buildMedicationItem(medication),
      Icons.medication,
      onViewAll: () {
        // Navigate to medications screen
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const MedicationsScreen()),
        );
      },
    );
  }

  Widget _buildSectionCard<T>(
    String title,
    List<T> items,
    Widget Function(T) itemBuilder,
    IconData icon, {
    VoidCallback? onViewAll,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                if (onViewAll != null && items.isNotEmpty)
                  TextButton(
                    onPressed: onViewAll,
                    child: const Text('View All'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No $title found',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...items.map((item) => itemBuilder(item)),
          ],
        ),
      ),
    );
  }

  void _showQuickAdd() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.note_add),
                title: const Text('Add Note'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const NotesScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.medication),
                title: const Text('Add Medication'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const MedicationsScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.event),
                title: const Text('Add Appointment'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const CalendarScreen()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoteItem(Note note) {
    return ListTile(
      title: Text(note.title),
      subtitle: Text(
        note.type == 'initial' ? 'Initial Appointment' : 'Follow-up',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Text(
        DateFormat('MMM dd').format(note.createdAt),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      onTap: () {
        // Navigate to note details
      },
    );
  }

  Widget _buildAppointmentItem(Appointment appointment) {
    return ListTile(
      title: Text(appointment.title),
      subtitle: Text(
        appointment.healthcareProvider ?? 'No provider specified',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Text(
        DateFormat('MMM dd').format(appointment.date),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      onTap: () {
        // Navigate to appointment details
      },
    );
  }

  Widget _buildTodoItem(TodoItem todo) {
    return ListTile(
      title: Text(todo.title),
      subtitle: todo.dueDate != null
          ? Text(
              'Due: ${DateFormat('MMM dd').format(todo.dueDate!)}',
              style: Theme.of(context).textTheme.bodySmall,
            )
          : null,
      trailing: Checkbox(
        value: todo.completed,
        onChanged: (value) {
          // Update todo completion
        },
      ),
      onTap: () {
        // Navigate to todo details
      },
    );
  }

  Widget _buildMedicationItem(Medication medication) {
    return ListTile(
      title: Text(medication.name),
      subtitle: Text(
        medication.strength ?? 'No strength specified',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Text(
        '${medication.frequency}x/day',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      onTap: () {
        // Navigate to medication details
      },
    );
  }

  String _getGreeting(int hour) {
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }
}

