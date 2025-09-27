import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../models/appointment.dart';
import '../services/database_service.dart';

class AddNoteScreen extends StatefulWidget {
  final String noteType;

  const AddNoteScreen({
    super.key,
    required this.noteType,
  });

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _mainConcernController = TextEditingController();
  final _notesController = TextEditingController();
  final _providerController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _symptomChangesController = TextEditingController();
  final _actionsTakenController = TextEditingController();
  final _challengesController = TextEditingController();
  final _additionalNotesController = TextEditingController();

  DateTime? _appointmentDate;
  DateTime? _followUpDate;
  bool _isLoading = false;

  // Template-specific lists
  List<String> _questionsForDoctor = [];
  List<String> _treatmentOptions = [];
  List<String> _monitoringParameters = [];
  List<String> _followUpQuestions = [];
  List<String> _actionSteps = [];

  @override
  void initState() {
    super.initState();
    _initializeTemplate();
  }

  void _initializeTemplate() {
    if (widget.noteType == 'initial') {
      _titleController.text = 'Initial Appointment';
      _questionsForDoctor = [];
      _treatmentOptions = [];
      _monitoringParameters = [];
    } else if (widget.noteType == 'follow_up') {
      _titleController.text = 'Follow-up Appointment';
      _followUpQuestions = [];
      _actionSteps = [];
    } else {
      _titleController.text = 'Freeform Note';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _mainConcernController.dispose();
    _notesController.dispose();
    _providerController.dispose();
    _specialtyController.dispose();
    _diagnosisController.dispose();
    _symptomChangesController.dispose();
    _actionsTakenController.dispose();
    _challengesController.dispose();
    _additionalNotesController.dispose();
    super.dispose();
  }

  Future<void> _selectAppointmentDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _appointmentDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _appointmentDate = date;
      });
    }
  }

  Future<void> _selectFollowUpDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _followUpDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _followUpDate = date;
      });
    }
  }

  void _addListItem(List<String> list, String hint) {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: Text('Add $hint'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              border: const OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    list.add(controller.text.trim());
                  });
                }
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _removeListItem(List<String> list, int index) {
    setState(() {
      list.removeAt(index);
    });
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Create the note content based on template
      String content = _buildNoteContent();

      final note = Note(
        type: widget.noteType,
        title: _titleController.text.trim(),
        content: content,
        appointmentDate: _appointmentDate,
        healthcareProvider: _providerController.text.trim().isEmpty 
            ? null 
            : _providerController.text.trim(),
        specialty: _specialtyController.text.trim().isEmpty 
            ? null 
            : _specialtyController.text.trim(),
        diagnosis: _diagnosisController.text.trim().isEmpty 
            ? null 
            : _diagnosisController.text.trim(),
        followUpDate: _followUpDate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await DatabaseService.instance.insertNote(note);

      // Create appointment if follow-up date is set
      if (_followUpDate != null) {
        final appointment = Appointment(
          title: 'Follow-up: ${_titleController.text.trim()}',
          date: _followUpDate!,
          healthcareProvider: _providerController.text.trim().isEmpty 
              ? null 
              : _providerController.text.trim(),
          specialty: _specialtyController.text.trim().isEmpty 
              ? null 
              : _specialtyController.text.trim(),
          notes: 'Follow-up appointment created from note',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await DatabaseService.instance.insertAppointment(appointment);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving note: $e')),
        );
      }
    }
  }

  String _buildNoteContent() {
    final buffer = StringBuffer();
    
    if (widget.noteType == 'initial') {
      if (_mainConcernController.text.isNotEmpty) {
        buffer.writeln('Main Concern: ${_mainConcernController.text}');
      }
      if (_notesController.text.isNotEmpty) {
        buffer.writeln('Notes: ${_notesController.text}');
      }
      
      if (_questionsForDoctor.isNotEmpty) {
        buffer.writeln('\nQuestions for Doctor:');
        for (int i = 0; i < _questionsForDoctor.length; i++) {
          buffer.writeln('${i + 1}. ${_questionsForDoctor[i]}');
        }
      }
      
      if (_treatmentOptions.isNotEmpty) {
        buffer.writeln('\nTreatment Options:');
        for (int i = 0; i < _treatmentOptions.length; i++) {
          buffer.writeln('${i + 1}. ${_treatmentOptions[i]}');
        }
      }
      
      if (_monitoringParameters.isNotEmpty) {
        buffer.writeln('\nMonitoring:');
        for (int i = 0; i < _monitoringParameters.length; i++) {
          buffer.writeln('${i + 1}. ${_monitoringParameters[i]}');
        }
      }
    } else if (widget.noteType == 'follow_up') {
      if (_symptomChangesController.text.isNotEmpty) {
        buffer.writeln('Symptom Changes: ${_symptomChangesController.text}');
      }
      if (_actionsTakenController.text.isNotEmpty) {
        buffer.writeln('Actions Taken: ${_actionsTakenController.text}');
      }
      if (_challengesController.text.isNotEmpty) {
        buffer.writeln('Challenges: ${_challengesController.text}');
      }
      
      if (_followUpQuestions.isNotEmpty) {
        buffer.writeln('\nQuestions/Concerns:');
        for (int i = 0; i < _followUpQuestions.length; i++) {
          buffer.writeln('${i + 1}. ${_followUpQuestions[i]}');
        }
      }
      
      if (_actionSteps.isNotEmpty) {
        buffer.writeln('\nAction Steps:');
        for (int i = 0; i < _actionSteps.length; i++) {
          buffer.writeln('${i + 1}. ${_actionSteps[i]}');
        }
      }
    } else {
      // Freeform content will be just additional notes
      if (_additionalNotesController.text.isNotEmpty) {
        buffer.writeln(_additionalNotesController.text);
      }
    }
    
    if (_additionalNotesController.text.isNotEmpty) {
      buffer.writeln('\nAdditional Notes: ${_additionalNotesController.text}');
    }
    
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.noteType == 'initial'
              ? 'Initial Appointment Note'
              : widget.noteType == 'follow_up'
                  ? 'Follow-up Appointment Note'
                  : 'New Freeform Note',
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveNote,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBasicInfo(),
                    const SizedBox(height: 24),
                    if (widget.noteType != 'freeform') _buildAppointmentDetails(),
                    const SizedBox(height: 24),
                    if (widget.noteType != 'freeform') _buildTemplateSpecificFields(),
                    const SizedBox(height: 24),
                    _buildAdditionalNotes(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBasicInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Basic Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Note Title *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildDateButton(
              label: 'Appointment Date',
              date: _appointmentDate,
              onTap: _selectAppointmentDate,
              icon: Icons.calendar_today,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Healthcare Provider',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _providerController,
              decoration: const InputDecoration(
                labelText: 'Provider Name',
                hintText: 'e.g., Dr. Smith',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _specialtyController,
              decoration: const InputDecoration(
                labelText: 'Specialty',
                hintText: 'e.g., Cardiology',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.medical_services),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _diagnosisController,
              decoration: const InputDecoration(
                labelText: 'Diagnosis',
                hintText: 'e.g., Hypertension',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.health_and_safety),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateSpecificFields() {
    if (widget.noteType == 'initial') {
      return _buildInitialAppointmentFields();
    } else {
      return _buildFollowUpAppointmentFields();
    }
  }

  Widget _buildInitialAppointmentFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Initial Appointment Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pre-Appointment',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _mainConcernController,
              decoration: const InputDecoration(
                labelText: 'Main Concern',
                hintText: 'What brought you to this appointment?',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.priority_high),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _buildChecklistSection(
              title: 'Questions to Ask',
              controller: _notesController,
              hint: 'Enter a question and press Add',
              items: _questionsForDoctor,
              onAdd: () => _addListItem(_questionsForDoctor, 'Question to ask'),
              onRemove: (i) => _removeListItem(_questionsForDoctor, i),
            ),
            const SizedBox(height: 24),
            const Text(
              'During Appointment',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildChecklistSection(
              title: 'Treatment Options',
              controller: TextEditingController(),
              hint: 'Enter treatment option and press Add',
              items: _treatmentOptions,
              onAdd: () => _addListItem(_treatmentOptions, 'Treatment option'),
              onRemove: (i) => _removeListItem(_treatmentOptions, i),
            ),
            const SizedBox(height: 24),
            _buildChecklistSection(
              title: 'Monitoring Parameters',
              controller: TextEditingController(),
              hint: 'Enter monitoring parameter and press Add',
              items: _monitoringParameters,
              onAdd: () => _addListItem(_monitoringParameters, 'Parameter to monitor'),
              onRemove: (i) => _removeListItem(_monitoringParameters, i),
            ),
            const SizedBox(height: 16),
            _buildDateButton(
              label: 'Follow-up Date',
              date: _followUpDate,
              onTap: _selectFollowUpDate,
              icon: Icons.schedule,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFollowUpAppointmentFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Follow-up Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pre-Appointment',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _symptomChangesController,
              decoration: const InputDecoration(
                labelText: 'Symptom Changes',
                hintText: 'How have symptoms changed since last appointment?',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.trending_up),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _actionsTakenController,
              decoration: const InputDecoration(
                labelText: 'Actions Taken',
                hintText: 'What actions have been taken since last appointment?',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.checklist),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _challengesController,
              decoration: const InputDecoration(
                labelText: 'Challenges with Treatment',
                hintText: 'Any challenges or difficulties with current treatment?',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.warning),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _buildChecklistSection(
              title: 'Questions/Concerns',
              controller: TextEditingController(),
              hint: 'Enter question/concern and press Add',
              items: _followUpQuestions,
              onAdd: () => _addListItem(_followUpQuestions, 'Question or concern'),
              onRemove: (i) => _removeListItem(_followUpQuestions, i),
            ),
            const SizedBox(height: 24),
            const Text(
              'During Appointment',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildChecklistSection(
              title: 'Action Steps',
              controller: TextEditingController(),
              hint: 'Enter action step and press Add',
              items: _actionSteps,
              onAdd: () => _addListItem(_actionSteps, 'Action to take'),
              onRemove: (i) => _removeListItem(_actionSteps, i),
            ),
            const SizedBox(height: 16),
            _buildDateButton(
              label: 'Next Follow-up Date',
              date: _followUpDate,
              onTap: _selectFollowUpDate,
              icon: Icons.schedule,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistSection({
    required String title,
    required TextEditingController controller,
    required String hint,
    required List<String> items,
    required VoidCallback onAdd,
    required Function(int) onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ElevatedButton.icon(
              onPressed: () => _addListItem(items, hint),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              'No items added yet',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          )
        else
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return StatefulBuilder(
              builder: (context, setLocalState) {
                bool checked = false;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: checked,
                        onChanged: (v) => setLocalState(() => checked = v ?? false),
                      ),
                      Expanded(
                        child: Text(
                          '${index + 1}. $item',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            decoration: checked ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => onRemove(index),
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        iconSize: 20,
                      ),
                    ],
                  ),
                );
              },
            );
          }),
      ],
    );
  }


  Widget _buildAdditionalNotes() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Additional Notes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _additionalNotesController,
              decoration: const InputDecoration(
                labelText: 'Additional Notes',
                hintText: 'Any other information to remember',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note_add),
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey.shade600),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    date != null 
                        ? DateFormat('MMM dd, yyyy').format(date)
                        : 'Tap to select',
                    style: TextStyle(
                      color: date != null ? Colors.black : Colors.grey.shade500,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

