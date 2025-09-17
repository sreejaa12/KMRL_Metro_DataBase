import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:kmrldb/data/file_upload.dart';
import 'package:kmrldb/data/pagecheck.dart';
import 'package:kmrldb/firebase_options.dart';
import 'package:kmrldb/presentation/pages/screens/splashcreen.dart';
import 'package:provider/provider.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FileUploadProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'KMRL Connect',
        
        
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor:Colors.grey[100],
          
        ),
        home: const Splashscreen(),
      ),
    );
  }
}
