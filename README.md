# MyCareKeep - Health Journaling & Caregiver Support App

MyCareKeep is an offline-first health journaling and caregiver support app designed for family and casual caregivers. The app keeps all data stored locally on the user's device to avoid PHI/HIPAA compliance issues.

## Features

### 🏠 Dashboard
- Overview of recent notes, upcoming appointments, and pending tasks
- Quick stats showing active medications, appointments, and tasks
- Clean, intuitive interface with large buttons

### 📅 Calendar
- Local calendar view for managing appointments
- Visual indicators for past, current, and upcoming appointments
- Easy appointment creation with minimal required fields

### 💊 Medications
- **Medication List**: Add, edit, and manage medications with detailed information
- **Daily Log**: Track medication doses with colorful, easy-to-use buttons
  - Morning (Yellow), Noon (Green), Evening (Red), Bedtime (Purple)
  - Tap to mark as taken (turns black with white checkmark)
  - Compliance tracking and export options

### 📝 Notes
- **Initial Appointment Template**: Comprehensive template for first-time visits
- **Follow-up Appointment Template**: Streamlined template for ongoing care
- Pre-populated fields for common information
- Export notes to PDF for doctor visits

### ⚙️ Settings & Data Management
- **Export Options**:
  - Full data backup (encrypted JSON)
  - Medication list (PDF for doctors)
  - Medication log (CSV for compliance tracking)
- **Import**: Restore data from encrypted backup files
- **Privacy**: 100% local storage, no cloud sync

## Design Principles

- **Offline-first**: All data stored locally, no internet required
- **Simple UI**: Big buttons, clean layout, minimal steps
- **Non-technical friendly**: Easy to use for family caregivers
- **Data safety**: Nothing leaves device unless manually exported
- **Accessibility**: Large text, high contrast, clear navigation

## Installation

1. Install Flutter SDK (3.0.0 or higher)
2. Clone or download this project
3. Run `flutter pub get` to install dependencies
4. Run `flutter run` to start the app

## Usage

### Adding Medications
1. Go to Medications tab → Medication List
2. Tap "Add Medication" button
3. Fill in required fields (Name, Times per Day, How to Take)
4. Select dosing times using the colorful buttons
5. Add optional information (strength, dates, etc.)

### Logging Medication Doses
1. Go to Medications tab → Daily Log
2. See all active medications for today
3. Tap the colored dosing buttons to mark as taken
4. Track compliance over time

### Creating Appointment Notes
1. Go to Notes tab
2. Choose "Initial Appointment" or "Follow-up"
3. Fill in appointment details
4. Use template sections for questions, treatments, etc.
5. Export to PDF for doctor visits

### Managing Appointments
1. Go to Calendar tab
2. Tap "+" to add new appointment
3. Only title is required - all other fields optional
4. View appointments by date with status indicators

### Exporting Data
1. Go to Settings tab
2. Choose export type (Full backup, Medication list, etc.)
3. Set password for encrypted files
4. Share files via email, cloud storage, etc.

## Data Privacy & Security

- **Local Storage**: All data stored in device's SQLite database
- **No Cloud Sync**: No data sent to external servers
- **Encrypted Exports**: Export files are password-protected
- **HIPAA-Ready Design**: Built with healthcare privacy in mind
- **User Control**: You decide when and how to share data

## File Formats

- **Full Backup**: `.mck` files (encrypted JSON)
- **Medication List**: `.txt` files (formatted text)
- **Medication Log**: `.csv` files (comma-separated values)
- **Notes**: `.txt` files (formatted text)

## Technical Details

- **Framework**: Flutter 3.0+
- **Database**: SQLite (local)
- **Encryption**: Simple XOR encryption for exports
- **Platforms**: Android & iOS
- **Dependencies**: See pubspec.yaml

## Future Enhancements

- Cloud sync with proper HIPAA compliance
- Advanced medication reminders
- Integration with health devices
- Multi-patient support
- Advanced reporting and analytics

## Support

This app is designed to be simple and self-explanatory. All data is stored locally on your device, so there's no customer support needed for data recovery - your information is always with you.

## License

This project is designed for personal use and family caregiving. Please ensure compliance with local healthcare regulations when using for medical purposes.

