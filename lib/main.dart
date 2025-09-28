import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:kmrldb/data/file_upload.dart';
import 'package:kmrldb/data/services/apploger.dart';
import 'package:kmrldb/firebase_options.dart';
import 'package:kmrldb/presentation/pages/screens/splashcreen.dart';
import 'package:provider/provider.dart';

/// Handles background messages from FCM
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Log or process the message when the app is in the background or terminated
  AppLogger.log('Handling a background message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize custom notification service (implementation not shown here)
  await NotificationService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Request permissions for iOS and web
    FirebaseMessaging.instance.requestPermission();

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');

      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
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
        // Start with the Splashscreen, which will then navigate to the AuthWrapper.
        home: const Splashscreen(),
      ),
    );
  }
}
