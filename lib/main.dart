import 'package:bubble/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/photo_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://yovqsydjuzafbuunyxgo.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlvdnFzeWRqdXphZmJ1dW55eGdvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzczNzI3MzgsImV4cCI6MjA5Mjk0ODczOH0.o0GlnJ_rM1RVIVKdQZgKGq-sTb0AYwFFHRRgDZuog-0', // 👈 Project Settings → API → anon public key
  );

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await PhotoStore.instance.init();
  runApp(const OurLittleBubbleApp());
}

class OurLittleBubbleApp extends StatelessWidget {
  const OurLittleBubbleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Our Little Bubble',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Georgia',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB5294E)),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}