import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Use a FutureBuilder to check the initialization state of Firebase
  final Future<FirebaseApp> _initialization = Firebase.initializeApp();
  String _status = 'Firebase is connected. Press the button to write to Firestore.';

  void _addDataToFirestore() {
    FirebaseFirestore.instance.collection('test').add({'timestamp': FieldValue.serverTimestamp()}).then((value) {
      setState(() {
        _status = 'Data written to Firestore successfully!';
      });
    }).catchError((error) {
      setState(() {
        _status = 'Error writing to Firestore: $error';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Demo'),
      ),
      body: FutureBuilder(
        future: _initialization,
        builder: (context, snapshot) {
          // Check for errors
          if (snapshot.hasError) {
            return const Center(
              child: Text('Error initializing Firebase'),
            );
          }

          // Once complete, show your application
          if (snapshot.connectionState == ConnectionState.done) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(_status),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _addDataToFirestore,
                    child: const Text('Write to Firestore'),
                  ),
                ],
              ),
            );
          }

          // Otherwise, show something whilst waiting for initialization to complete
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }
}
