import 'package:flutter/material.dart';
// Removed unused intl import
import '../services/database_service.dart';
import '../models/medication.dart';
import 'add_medication_screen.dart';
import 'medication_detail_screen.dart';

class MedicationListScreen extends StatefulWidget {
  const MedicationListScreen({super.key});

  @override
  State<MedicationListScreen> createState() => _MedicationListScreenState();
}

class _MedicationListScreenState extends State<MedicationListScreen> {
  List<Medication> _medications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload medications when returning from other screens
    _loadMedications();
  }

  Future<void> _loadMedications() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final medications = await DatabaseService.instance.getAllMedications();
      setState(() {
        _medications = medications;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading medications: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _medications.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadMedications,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _medications.length,
                    itemBuilder: (context, index) {
                      final medication = _medications[index];
                      return _buildMedicationCard(medication);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddMedicationScreen(),
            ),
          );
          if (result == true) {
            _loadMedications();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Medication'),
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
              'No Medications Yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add your first medication to start tracking',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddMedicationScreen(),
                  ),
                );
                if (result == true) {
                  _loadMedications();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Add First Medication'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationCard(Medication medication) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => MedicationDetailScreen(medication: medication),
            ),
          );
          if (result == true) {
            _loadMedications();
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
                      color: _getMedicationStatusColor(medication),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.medication,
                      color: Colors.white,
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
                  _buildStatusBadge(medication),
                ],
              ),
              const SizedBox(height: 12),
              _buildMedicationDetails(medication),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(Medication medication) {
    Color color;
    String text;
    
    if (!medication.isActive) {
      color = Colors.grey;
      text = 'Stopped';
    } else if (medication.startDate == null || DateTime.now().isBefore(medication.startDate!)) {
      color = Colors.orange;
      text = 'Not Started';
    } else {
      color = Colors.green;
      text = 'Active';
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

  Widget _buildMedicationDetails(Medication medication) {
    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              '${medication.frequency}x per day',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(width: 16),
            Icon(Icons.accessibility, size: 16, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              medication.usageMethod,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildDosingTimes(medication),
      ],
    );
  }

  Widget _buildDosingTimes(Medication medication) {
    final dosingTimes = medication.dosingTimes;
    if (dosingTimes.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      children: dosingTimes.map((time) {
        Color color;
        switch (time.toLowerCase()) {
          case 'morning':
            color = Colors.orange;
            break;
          case 'noon':
            color = Colors.green;
            break;
          case 'evening':
            color = Colors.red;
            break;
          case 'bedtime':
            color = Colors.purple;
            break;
          default:
            color = Colors.grey;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Text(
            time,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getMedicationStatusColor(Medication medication) {
    if (!medication.isActive) return Colors.grey;
    if (medication.startDate == null || DateTime.now().isBefore(medication.startDate!)) {
      return Colors.orange;
    }
    return Colors.green;
  }
}

