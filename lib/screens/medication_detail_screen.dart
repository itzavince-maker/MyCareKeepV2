import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medication.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

class MedicationDetailScreen extends StatefulWidget {
  final Medication medication;

  const MedicationDetailScreen({
    super.key,
    required this.medication,
  });

  @override
  State<MedicationDetailScreen> createState() => _MedicationDetailScreenState();
}

class _MedicationDetailScreenState extends State<MedicationDetailScreen> {
  late Medication _medication;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _medication = widget.medication;
  }

  Future<void> _deleteMedication() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Medication'),
        content: Text('Are you sure you want to delete "${_medication.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        await DatabaseService.instance.deleteMedication(_medication.id!);
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting medication: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medication Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to edit medication screen
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _isLoading ? null : _deleteMedication,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(),
                  const SizedBox(height: 16),
                  _buildDetailsCard(),
                  const SizedBox(height: 16),
                  _buildDosingScheduleCard(),
                  const SizedBox(height: 16),
                  _buildDatesCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getStatusColor(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.medication,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _medication.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_medication.strength != null)
                        Text(
                          _medication.strength!,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                    ],
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Medication Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              'Frequency',
              '${_medication.frequency} times per day',
              Icons.schedule,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              'How to Take',
              _medication.usageMethod,
              Icons.accessibility,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDosingScheduleCard() {
    final dosingTimes = _medication.dosingTimes;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dosing Schedule',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (dosingTimes.isEmpty)
              Text(
                'No dosing times specified',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: dosingTimes.map((time) {
                  Color color;
                  IconData icon;
                  
                  switch (time.toLowerCase()) {
                    case 'morning':
                      color = AppTheme.morningColor;
                      icon = Icons.wb_sunny;
                      break;
                    case 'noon':
                      color = AppTheme.noonColor;
                      icon = Icons.wb_sunny_outlined;
                      break;
                    case 'evening':
                      color = AppTheme.eveningColor;
                      icon = Icons.wb_twilight;
                      break;
                    case 'bedtime':
                      color = AppTheme.bedtimeColor;
                      icon = Icons.nights_stay;
                      break;
                    default:
                      color = Colors.grey;
                      icon = Icons.schedule;
                  }

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: color, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          time,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dates',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (_medication.startDate != null)
              _buildDetailRow(
                'Start Date',
                DateFormat('MMM dd, yyyy').format(_medication.startDate!),
                Icons.play_circle,
              ),
            if (_medication.startDate != null && _medication.stopDate != null)
              const SizedBox(height: 12),
            if (_medication.stopDate != null) ...[
              _buildDetailRow(
                'Stop Date',
                DateFormat('MMM dd, yyyy').format(_medication.stopDate!),
                Icons.stop_circle,
              ),
              if (_medication.stopReason != null) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  'Reason for Stopping',
                  _medication.stopReason!,
                  Icons.info,
                ),
              ],
            ],
            const SizedBox(height: 12),
            _buildDetailRow(
              'Added',
              DateFormat('MMM dd, yyyy • h:mm a').format(_medication.createdAt),
              Icons.add_circle,
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              'Last Updated',
              DateFormat('MMM dd, yyyy • h:mm a').format(_medication.updatedAt),
              Icons.update,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    Color color;
    String text;
    
    if (!_medication.isActive) {
      color = Colors.grey;
      text = 'Stopped';
    } else if (_medication.startDate == null || DateTime.now().isBefore(_medication.startDate!)) {
      color = Colors.orange;
      text = 'Not Started';
    } else {
      color = Colors.green;
      text = 'Active';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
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

  Color _getStatusColor() {
    if (!_medication.isActive) return Colors.grey;
    if (_medication.startDate == null || DateTime.now().isBefore(_medication.startDate!)) {
      return Colors.orange;
    }
    return Colors.green;
  }
}

