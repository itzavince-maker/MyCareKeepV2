import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../models/note.dart';
import 'note_detail_screen.dart';
import 'add_note_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload notes when returning from other screens
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final notes = await DatabaseService.instance.getAllNotes();
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading notes: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotes,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadNotes,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _notes.length,
                    itemBuilder: (context, index) {
                      final note = _notes[index];
                      return _buildNoteCard(note);
                    },
                  ),
                ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "fab_follow_up",
            onPressed: () => _addNote('follow_up'),
            backgroundColor: Colors.green,
            child: const Icon(Icons.follow_the_signs),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: "fab_freeform",
            onPressed: () => _addNote('freeform'),
            backgroundColor: Colors.orange,
            child: const Icon(Icons.note_alt),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: "fab_initial",
            onPressed: () => _addNote('initial'),
            icon: const Icon(Icons.add),
            label: const Text('New Note'),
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
              Icons.note,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 24),
            Text(
              'No Notes Yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Create your first appointment note to get started',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildTemplateButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _addNote('initial'),
            icon: const Icon(Icons.add),
            label: const Text('Initial Appointment Note'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _addNote('follow_up'),
            icon: const Icon(Icons.follow_the_signs),
            label: const Text('Follow-up Appointment Note'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteCard(Note note) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => NoteDetailScreen(note: note),
            ),
          );
          if (result == true) {
            _loadNotes();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: note.isInitialAppointment ? Colors.blue : Colors.green,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      note.isInitialAppointment ? Icons.add : Icons.follow_the_signs,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          note.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          note.isInitialAppointment ? 'Initial Appointment' : 'Follow-up',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildNoteStatus(note),
                ],
              ),
              const SizedBox(height: 12),
              _buildNotePreview(note),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Text(
                    note.appointmentDate != null
                        ? DateFormat('MMM dd, yyyy').format(note.appointmentDate!)
                        : 'No date set',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('MMM dd, yyyy').format(note.createdAt),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoteStatus(Note note) {
    Color color;
    String text;
    
    if (note.appointmentDate == null) {
      color = Colors.orange;
      text = 'Draft';
    } else if (note.appointmentDate!.isAfter(DateTime.now())) {
      color = Colors.blue;
      text = 'Upcoming';
    } else {
      color = Colors.green;
      text = 'Completed';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildNotePreview(Note note) {
    String preview = '';
    
    if (note.healthcareProvider != null) {
      preview += 'Provider: ${note.healthcareProvider}';
    }
    
    if (note.diagnosis != null && note.diagnosis!.isNotEmpty) {
      if (preview.isNotEmpty) preview += ' • ';
      preview += 'Diagnosis: ${note.diagnosis}';
    }
    
    if (preview.isEmpty && note.content != null && note.content!.isNotEmpty) {
      preview = note.content!.length > 100 
          ? '${note.content!.substring(0, 100)}...'
          : note.content!;
    }

    if (preview.isEmpty) {
      preview = 'No details available';
    }

    return Text(
      preview,
      style: TextStyle(
        color: Colors.grey.shade700,
        fontSize: 14,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Future<void> _addNote(String type) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddNoteScreen(noteType: type),
      ),
    );
    if (result == true) {
      _loadNotes();
    }
  }
}

