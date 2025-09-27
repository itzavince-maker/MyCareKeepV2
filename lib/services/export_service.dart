import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import '../models/medication.dart';
import '../models/medication_log.dart';
import '../models/note.dart';
import '../models/appointment.dart';
import '../models/todo_item.dart';
import 'database_service.dart';

class ExportService {
  static const String _exportKey = 'export_password';

  // Export all data to encrypted JSON file
  static Future<String?> exportAllData(String password) async {
    try {
      // Get all data from database
      final medications = await DatabaseService.instance.getAllMedications();
      final notes = await DatabaseService.instance.getAllNotes();
      final appointments = await DatabaseService.instance.getAllAppointments();
      final todoItems = await DatabaseService.instance.getAllTodoItems();
      
      // Get today's medication logs
      final today = DateTime.now().toIso8601String().split('T')[0];
      final allLogs = await DatabaseService.instance.getMedicationLogsForDate(today);

      // Create export data structure
      final exportData = {
        'version': '1.0',
        'exportDate': DateTime.now().toIso8601String(),
        'medications': medications.map((m) => m.toMap()).toList(),
        'medicationLogs': allLogs.map((l) => l.toMap()).toList(),
        'notes': notes.map((n) => n.toMap()).toList(),
        'appointments': appointments.map((a) => a.toMap()).toList(),
        'todoItems': todoItems.map((t) => t.toMap()).toList(),
      };

      // Convert to JSON and encrypt
      final jsonString = jsonEncode(exportData);
      final encryptedData = _encryptData(jsonString, password);

      // Save to file
      final directory = kIsWeb
          ? await getTemporaryDirectory()
          : await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'mycarekeep_export_$timestamp.mck';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(encryptedData);

      return file.path;
    } catch (e) {
      debugPrint('Export error: $e');
      return null;
    }
  }

  // Import data from encrypted JSON file
  static Future<bool> importAllData(String password) async {
    try {
      // Pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mck'],
      );

      if (result == null || result.files.isEmpty) {
        return false;
      }

      final file = File(result.files.first.path!);
      final encryptedData = await file.readAsString();

      // Decrypt data
      final jsonString = _decryptData(encryptedData, password);
      if (jsonString == null) {
        throw Exception('Invalid password or corrupted file');
      }

      final exportData = jsonDecode(jsonString);

      // Validate export data
      if (!_validateExportData(exportData)) {
        throw Exception('Invalid export file format');
      }

      // Clear existing data (optional - could be merge instead)
      await _clearExistingData();

      // Import medications
      if (exportData['medications'] != null) {
        for (final medicationData in exportData['medications']) {
          final medication = Medication.fromMap(medicationData);
          await DatabaseService.instance.insertMedication(medication);
        }
      }

      // Import medication logs
      if (exportData['medicationLogs'] != null) {
        for (final logData in exportData['medicationLogs']) {
          final log = MedicationLog.fromMap(logData);
          await DatabaseService.instance.insertMedicationLog(log);
        }
      }

      // Import notes
      if (exportData['notes'] != null) {
        for (final noteData in exportData['notes']) {
          final note = Note.fromMap(noteData);
          await DatabaseService.instance.insertNote(note);
        }
      }

      // Import appointments
      if (exportData['appointments'] != null) {
        for (final appointmentData in exportData['appointments']) {
          final appointment = Appointment.fromMap(appointmentData);
          await DatabaseService.instance.insertAppointment(appointment);
        }
      }

      // Import todo items
      if (exportData['todoItems'] != null) {
        for (final todoData in exportData['todoItems']) {
          final todoItem = TodoItem.fromMap(todoData);
          await DatabaseService.instance.insertTodoItem(todoItem);
        }
      }

      return true;
    } catch (e) {
      debugPrint('Import error: $e');
      return false;
    }
  }

  // Export medication list to PDF
  static Future<String?> exportMedicationListToPDF(List<Medication> medications) async {
    try {
      // This would require the pdf package to be properly implemented
      // For now, return a simple text export
      final directory = kIsWeb
          ? await getTemporaryDirectory()
          : await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'medication_list_$timestamp.txt';
      final file = File('${directory.path}/$fileName');

      final buffer = StringBuffer();
      buffer.writeln('MyCareKeep - Medication List');
      buffer.writeln('Generated: ${DateTime.now().toString()}');
      buffer.writeln('=' * 50);
      buffer.writeln();

      for (final medication in medications) {
        buffer.writeln('Medication: ${medication.name}');
        if (medication.strength != null) {
          buffer.writeln('Strength: ${medication.strength}');
        }
        buffer.writeln('Frequency: ${medication.frequency} times per day');
        buffer.writeln('Usage: ${medication.usageMethod}');
        
        final dosingTimes = medication.dosingTimes;
        if (dosingTimes.isNotEmpty) {
          buffer.writeln('Dosing Times: ${dosingTimes.join(', ')}');
        }
        
        if (medication.startDate != null) {
          buffer.writeln('Start Date: ${medication.startDate!.toString().split(' ')[0]}');
        }
        
        if (medication.stopDate != null) {
          buffer.writeln('Stop Date: ${medication.stopDate!.toString().split(' ')[0]}');
          if (medication.stopReason != null) {
            buffer.writeln('Stop Reason: ${medication.stopReason}');
          }
        }
        
        buffer.writeln('-' * 30);
        buffer.writeln();
      }

      await file.writeAsString(buffer.toString());
      return file.path;
    } catch (e) {
      debugPrint('PDF export error: $e');
      return null;
    }
  }

  // Export medication log to CSV
  static Future<String?> exportMedicationLogToCSV() async {
    try {
      final medications = await DatabaseService.instance.getAllMedications();
      final directory = kIsWeb
          ? await getTemporaryDirectory()
          : await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'medication_log_$timestamp.csv';
      final file = File('${directory.path}/$fileName');

      final buffer = StringBuffer();
      buffer.writeln('Date,Medication,Morning,Noon,Evening,Bedtime,Total Doses');

      // Get logs for the last 30 days
      final endDate = DateTime.now();
      final startDate = endDate.subtract(const Duration(days: 30));

      for (int i = 0; i <= 30; i++) {
        final currentDate = startDate.add(Duration(days: i));
        final dateString = currentDate.toIso8601String().split('T')[0];
        
        final logs = await DatabaseService.instance.getMedicationLogsForDate(dateString);
        
        if (logs.isNotEmpty) {
          for (final log in logs) {
            final medication = medications.firstWhere(
              (m) => m.id == log.medicationId,
              orElse: () => medications.first,
            );
            
            buffer.writeln([
              dateString,
              medication.name,
              log.morningTaken ? 'Yes' : 'No',
              log.noonTaken ? 'Yes' : 'No',
              log.eveningTaken ? 'Yes' : 'No',
              log.bedtimeTaken ? 'Yes' : 'No',
              log.totalDoses,
            ].join(','));
          }
        }
      }

      await file.writeAsString(buffer.toString());
      return file.path;
    } catch (e) {
      debugPrint('CSV export error: $e');
      return null;
    }
  }

  // Export note to PDF (simplified text version)
  static Future<String?> exportNoteToPDF(Note note) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'note_${note.id}_$timestamp.txt';
      final file = File('${directory.path}/$fileName');

      final buffer = StringBuffer();
      buffer.writeln('MyCareKeep - ${note.type == 'initial' ? 'Initial' : 'Follow-up'} Appointment Note');
      buffer.writeln('Generated: ${DateTime.now().toString()}');
      buffer.writeln('=' * 60);
      buffer.writeln();
      
      buffer.writeln('Title: ${note.title}');
      if (note.appointmentDate != null) {
        buffer.writeln('Appointment Date: ${note.appointmentDate!.toString().split(' ')[0]}');
      }
      if (note.healthcareProvider != null) {
        buffer.writeln('Healthcare Provider: ${note.healthcareProvider}');
      }
      if (note.specialty != null) {
        buffer.writeln('Specialty: ${note.specialty}');
      }
      if (note.diagnosis != null) {
        buffer.writeln('Diagnosis: ${note.diagnosis}');
      }
      if (note.followUpDate != null) {
        buffer.writeln('Follow-up Date: ${note.followUpDate!.toString().split(' ')[0]}');
      }
      
      buffer.writeln();
      buffer.writeln('Notes:');
      buffer.writeln('-' * 20);
      if (note.content != null) {
        buffer.writeln(note.content);
      }
      
      buffer.writeln();
      buffer.writeln('Created: ${note.createdAt.toString()}');
      buffer.writeln('Last Updated: ${note.updatedAt.toString()}');

      await file.writeAsString(buffer.toString());
      return file.path;
    } catch (e) {
      debugPrint('Note export error: $e');
      return null;
    }
  }

  // Save export password
  static Future<void> saveExportPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final hashedPassword = sha256.convert(utf8.encode(password)).toString();
    await prefs.setString(_exportKey, hashedPassword);
  }

  // Verify export password
  static Future<bool> verifyExportPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedHash = prefs.getString(_exportKey);
    if (savedHash == null) return true; // No password set yet
    
    final inputHash = sha256.convert(utf8.encode(password)).toString();
    return inputHash == savedHash;
  }

  // Simple encryption (in production, use proper encryption)
  static String _encryptData(String data, String password) {
    // This is a simple XOR encryption - in production, use proper encryption
    final key = password.codeUnits;
    final dataBytes = data.codeUnits;
    final encrypted = <int>[];
    
    for (int i = 0; i < dataBytes.length; i++) {
      encrypted.add(dataBytes[i] ^ key[i % key.length]);
    }
    
    return base64Encode(encrypted);
  }

  // Simple decryption
  static String? _decryptData(String encryptedData, String password) {
    try {
      final encrypted = base64Decode(encryptedData);
      final key = password.codeUnits;
      final decrypted = <int>[];
      
      for (int i = 0; i < encrypted.length; i++) {
        decrypted.add(encrypted[i] ^ key[i % key.length]);
      }
      
      return String.fromCharCodes(decrypted);
    } catch (e) {
      return null;
    }
  }

  // Validate export data structure
  static bool _validateExportData(Map<String, dynamic> data) {
    return data.containsKey('version') &&
           data.containsKey('exportDate') &&
           data.containsKey('medications') &&
           data.containsKey('medicationLogs') &&
           data.containsKey('notes') &&
           data.containsKey('appointments') &&
           data.containsKey('todoItems');
  }

  // Clear existing data (optional)
  static Future<void> _clearExistingData() async {
    // This would clear all existing data before import
    // In a real app, you might want to offer merge options instead
    // For now, we'll skip this to avoid data loss
  }
}

