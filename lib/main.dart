import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kmrldb/data/file_upload.dart';
import 'package:kmrldb/data/services/apploger.dart';
import 'package:kmrldb/firebase_options.dart';
import 'package:kmrldb/presentation/pages/screens/splashcreen.dart';
import 'package:provider/provider.dart';
import 'package:kmrldb/data/ai_service.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppLogger.log('Handling a background message: ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await NotificationService.initialize();

  // Load Gemini API key from env.json asset
  try {
    final envString = await rootBundle.loadString('env.json');
    final envMap = jsonDecode(envString) as Map<String, dynamic>;
    final apiKey = envMap['api_key'] as String? ?? '';
    if (apiKey.isNotEmpty) {
      AiService.setApiKey(apiKey);
      AppLogger.log('Gemini API key loaded from env.json');
    } else {
      AppLogger.log('Warning: Gemini API key is empty in env.json');
    }
  } catch (e) {
    AppLogger.log('Warning: Could not load env.json — AI features will use fallback: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    FirebaseMessaging.instance.requestPermission();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      AppLogger.log('Got a message whilst in the foreground!');
      AppLogger.log('Message data: ${message.data}');

      if (message.notification != null) {
        AppLogger.log(
          'Message also contained a notification: ${message.notification}',
        );
      }
    });

    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => FileUploadProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'KMRL DocHub',

        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Colors.grey[100],
        ),

        home: const Splashscreen(),
      ),
    );
  }
}
