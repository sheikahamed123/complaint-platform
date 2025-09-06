import 'package:complaintplatform/public/USERSIGNUP.dart';
import 'package:complaintplatform/public/tc.dart';
import 'package:complaintplatform/services/auth_services.dart';
import 'package:complaintplatform/utills/auth_gate.dart';
import 'package:complaintplatform/utills/auth_gate2.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Initialize Firebase


  runApp(GovernmentComplaintPlatform());
}
class GovernmentComplaintPlatform extends StatefulWidget {
  @override
  State<GovernmentComplaintPlatform> createState() => _GovernmentComplaintPlatformState();
}

class _GovernmentComplaintPlatformState extends State<GovernmentComplaintPlatform> {
  late String userId;

  @override
  void initState() {
    super.initState();

  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Government Complaint Platform',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: LandingPage(),
    );
  }
}

class LandingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade200, Colors.blue.shade800],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Welcome to the Government Complaint Platform',
              style: GoogleFonts.poppins(
                textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white70),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            ModuleCard(
              title: 'Public',
              icon: Icons.supervised_user_circle_outlined,
              color: Colors.orange,
              onTap: () {
                // Navigate to Register Complaint Page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AuthGate()),
                );
              },
            ),


           ModuleCard(
              title: 'Government',
              icon: Icons.verified_user_rounded,
              color: Colors.redAccent,
              onTap: () {
                // Navigate to Register Complaint Page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AuthGate2()),
                );
              },
            ),

            ModuleCard(
              title: 'Track Complaint',
              icon: Icons.track_changes,
              color: Colors.green,
              onTap: () {
                // Navigate to Track Complaint Page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TrackComplaintPage()),
                );
              },
            ),


          ],
        ),
      ),
    );
  }
}

class ModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final void Function()? onTap;

  ModuleCard({required this.title, required this.icon, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: Colors.white.withOpacity(0.8),  // Semi-transparent background
        margin: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),
              SizedBox(width: 20),
              Text(
                title,
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
