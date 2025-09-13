import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:kmrldb/firebase_options.dart';
import 'package:kmrldb/presentation/pages/logins/signuppage.dart';
import 'package:kmrldb/presentation/pages/screens/documentscrreen.dart';
import 'package:kmrldb/presentation/widgets/bottombar.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    
    
    const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      debugShowCheckedModeBanner: false,
      home:  Bottombar(),
    );
  }
}

