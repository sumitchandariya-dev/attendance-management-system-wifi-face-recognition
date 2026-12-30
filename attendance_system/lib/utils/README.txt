AMS Flutter Utils Folder

Files:
- validators.dart: reusable form validators for login and student registration.
- app_helpers.dart: SnackBar, date/time formatting, title case, attendance percentage and status colors.

Installation:
1. Extract this ZIP.
2. Copy the lib/utils folder into your Flutter project's lib folder.
3. Keep your existing pubspec.yaml; these utilities use Flutter's built-in Material library only.

Example:
TextFormField(
  validator: Validators.email,
)

Import:
import '../utils/validators.dart';
import '../utils/app_helpers.dart';

Note:
Adjust relative import paths depending on the screen's folder depth.
