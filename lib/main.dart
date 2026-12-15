import 'package:flutter/material.dart';
import 'package:stepire_app/app.dart';
import 'package:stepire_app/services/local_file_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Opslag op de gsm voor de offline kaart en de wachtrij van wandelingen.
  LocalFileStore.shared = LocalFileStore();
  runApp(const StepireApp());
}
