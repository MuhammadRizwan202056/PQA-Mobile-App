
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Naya naya add kiya hai
import 'firebase_options.dart';                  // Naya naya add kiya hai
import 'app.dart';

void main() async { // Yahan 'async' add kiya hai
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase ko initialize karne ka code
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const PqaMedicalApp());
}