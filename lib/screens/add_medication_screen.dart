import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medication.dart';
import '../services/database_service.dart';

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _strengthController = TextEditingController();
  int? _selectedFrequency;
  String? _selectedUsage;
  
  bool _morning = false;
  bool _noon = false;
  bool _evening = false;
  bool _bedtime = false;
  bool _isStopped = false;
  String? _stopReason;
  
  DateTime? _startDate;
  DateTime? _stopDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _strengthController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _startDate = date;
      });
    }
  }

  Future<void> _selectStopDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _stopDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _stopDate = date;
      });
    }
  }

  Future<void> _saveMedication() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Check if at least one dosing time is selected
    if (!_morning && !_noon && !_evening && !_bedtime) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one dosing time')),
      );
      return;
    }
    if (_selectedFrequency == null || _selectedUsage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select times per day and how to take')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final medication = Medication(
        name: _nameController.text.trim(),
        strength: _strengthController.text.trim().isEmpty 
            ? null 
            : _strengthController.text.trim(),
        frequency: _selectedFrequency!,
        usageMethod: _selectedUsage!,
        morning: _morning,
        noon: _noon,
        evening: _evening,
        bedtime: _bedtime,
        startDate: _startDate,
        stopDate: _isStopped ? _stopDate : null,
        stopReason: _isStopped ? _stopReason : null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await DatabaseService.instance.insertMedication(medication);
      
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving medication: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Medication'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveMedication,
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
                    _buildRequiredInfo(),
                    const SizedBox(height: 24),
                    _buildDosingTimes(),
                    const SizedBox(height: 24),
                    _buildOptionalInfo(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRequiredInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info, color: Colors.blue, size: 20),
                SizedBox(width: 8),
                Text(
                  'Required Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _nameController,
              label: 'Medication Name *',
              hint: 'e.g., Metformin, Lisinopril',
              icon: Icons.medication,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _strengthController,
              label: 'Strength/Dosage',
              hint: 'e.g., 500mg, 10mg tablet',
              icon: Icons.straighten,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _selectedFrequency,
              decoration: const InputDecoration(
                labelText: 'Times per Day *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.schedule),
              ),
              items: const [1, 2, 3, 4, 5, 6]
                  .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                  .toList(),
              onChanged: (v) => setState(() => _selectedFrequency = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedUsage,
              decoration: const InputDecoration(
                labelText: 'How to Take *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.accessibility),
              ),
              items: const [
                'By mouth',
                'Injection',
                'Inhalation',
                'Topical',
                'Sublingual',
                'Other',
              ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => _selectedUsage = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDosingTimes() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'When to Take *',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select the times you take this medication',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDosingTimeButton(
                    label: 'Morning',
                    icon: Icons.wb_sunny,
                    color: Colors.orange,
                    isSelected: _morning,
                    onTap: () => setState(() => _morning = !_morning),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDosingTimeButton(
                    label: 'Noon',
                    icon: Icons.wb_sunny_outlined,
                    color: Colors.green,
                    isSelected: _noon,
                    onTap: () => setState(() => _noon = !_noon),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDosingTimeButton(
                    label: 'Evening',
                    icon: Icons.wb_twilight,
                    color: Colors.red,
                    isSelected: _evening,
                    onTap: () => setState(() => _evening = !_evening),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDosingTimeButton(
                    label: 'Bedtime',
                    icon: Icons.nights_stay,
                    color: Colors.purple,
                    isSelected: _bedtime,
                    onTap: () => setState(() => _bedtime = !_bedtime),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDosingTimeButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : color,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionalInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Additional Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'All fields below are optional',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            _buildDateSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateButton(
          label: 'Start Date',
          date: _startDate,
          onTap: _selectStartDate,
          icon: Icons.play_circle,
        ),
        const SizedBox(height: 16),
        _buildStoppedSection(),
      ],
    );
  }

  Widget _buildStoppedSection() {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('This medication has been stopped'),
          value: _isStopped,
          onChanged: (value) {
            setState(() {
              _isStopped = value;
              if (!value) {
                _stopDate = null;
                _stopReason = null;
              }
            });
          },
        ),
        if (_isStopped) ...[
          const SizedBox(height: 16),
          _buildDateButton(
            label: 'Stop Date',
            date: _stopDate,
            onTap: _selectStopDate,
            icon: Icons.stop_circle,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: TextEditingController(text: _stopReason ?? ''),
            label: 'Reason for Stopping',
            hint: 'e.g., Side effects, No longer needed',
            icon: Icons.info,
            onChanged: (value) => _stopReason = value,
          ),
        ],
      ],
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
      validator: (value) {
        if (label.contains('*') && (value == null || value.trim().isEmpty)) {
          return 'This field is required';
        }
        if (keyboardType == TextInputType.number && value != null && value.isNotEmpty) {
          final num = int.tryParse(value.trim());
          if (num == null || num <= 0) {
            return 'Please enter a valid number';
          }
        }
        return null;
      },
    );
  }
}

