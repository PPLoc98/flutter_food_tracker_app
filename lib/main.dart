import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/supabaseKey.dart';
import 'package:flutter_food_tracker_app/views/splash_screen_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  //เชื่อมต่อกับ Supabase โดยใช้ URL และ Key ของโปรเจค
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: Secrets.supabaseUrl,
    publishableKey: Secrets.supabaseAnonKey,
  );
  
  runApp(const FlutterFoodTrackerApp());
}

class FlutterFoodTrackerApp extends StatefulWidget {
  const FlutterFoodTrackerApp({super.key});

  @override
  State<FlutterFoodTrackerApp> createState() => _FlutterFoodTrackerAppState();
}

class _FlutterFoodTrackerAppState extends State<FlutterFoodTrackerApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      //คำสั่งปิดแถบ debug banner
      debugShowCheckedModeBanner: false,
      //กำหนดเรียกใช้งานหน้าจอหลักของแอปพลิเคชัน
      home: SplashScreenUi(),
	//กำหนด theme ของแอปพลิเคชัน โดยเฉพาะ ฟอนต์หลักแอป
	theme: ThemeData(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: GoogleFonts.kanit().fontFamily,
          fontFamilyFallback: GoogleFonts.kanit().fontFamilyFallback,
        ),
      ),
    );
  }
}