import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:travel/app.dart';
import 'package:travel/core/state/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connects to Firebase using android/app/google-services.json.
  await Firebase.initializeApp();
  // Loads the saved login session before the first screen.
  await AuthController.instance.init();
  // EasyTravelApp already contains the one and only MaterialApp.
  runApp(const EasyTravelApp());
}
