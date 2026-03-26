import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/splash_screen.dart'; 
import 'services/data_seeder.dart'; // Import file seeder

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // --- GỌI HÀM SEED DATA ---
  // Chạy cái này 1 lần rồi Restart App là dữ liệu sẽ lên Firebase
  await seedKatinatBranches(); 
  await seedVouchers(); 

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Katinat App',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF1A3C40),
        scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      ),
      home: const SplashScreen(), 
    );
  }
}