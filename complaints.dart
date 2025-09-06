import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';

import 'description.dart';
import 'gboard.dart';

class Complaints extends StatefulWidget {
  @override
  _GuideListViewState createState() => _GuideListViewState();
}

class _GuideListViewState extends State<Complaints> {
  late StreamController<DatabaseEvent> _guideStreamController;
  final DatabaseReference _guidesRef = FirebaseDatabase.instance.ref('complaint');

  @override
  void initState() {
    super.initState();
    _guideStreamController = StreamController<DatabaseEvent>();
    _guidesRef.onValue.listen((event) {
      _guideStreamController.add(event);
    });
  }

  @override
  void dispose() {
    _guideStreamController.close();
    super.dispose();
  }

  void _updateStatusToAction(String complaintId) {
    _guidesRef.child(complaintId).update({'status1': 'action'}).then((_) {
      setState(() {});
    }).catchError((error) {
      print("Error updating status: $error");
    });
  }

  Widget _buildGuideListView() {
    return StreamBuilder<DatabaseEvent>(
      stream: _guideStreamController.stream,
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data?.snapshot.value != null) {
          Map<String, dynamic> data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);

          List<Map<String, dynamic>> complaints = data.entries.map((entry) => {
            'id': entry.key,
            ...Map<String, dynamic>.from(entry.value as Map)
          }).toList();

          List<Map<String, dynamic>> prioritizedComplaints = complaints
              .where((complaint) => complaint['status1'] == 'request')
              .toList();

          prioritizedComplaints.sort((a, b) {
            if (a['urgency'] == 'Emergency' && b['urgency'] != 'Emergency') return -1;
            if (a['urgency'] != 'Emergency' && b['urgency'] == 'Emergency') return 1;
            return 0;
          });

          if (prioritizedComplaints.isEmpty) {
            return Center(child: Text('No complaints found'));
          }

          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/image/img.png',
                  fit: BoxFit.cover,
                ),
              ),
              ListView.builder(
                itemCount: prioritizedComplaints.length,
                itemBuilder: (context, index) {
                  final itemData = prioritizedComplaints[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    elevation: 6,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.0),
                        gradient: LinearGradient(
                          colors: itemData['urgency'] == 'yes'
                              ? [Colors.redAccent, Colors.deepOrange]
                              : [Colors.blueAccent, Colors.teal],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: ListTile(
                        leading: itemData['imageUrl'] != null
                            ? CircleAvatar(
                          backgroundImage: NetworkImage(itemData['imageUrl']),
                          radius: 40,
                        )
                            : Icon(
                          Icons.location_on,
                          size: 50,
                          color: Colors.white,
                        ),
                        title: Text(
                          '${itemData['department'] ?? 'Unknown'} - ${itemData['location'] ?? 'Unknown'}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 8.0),
                            Text(
                              'Timestamp: ${itemData['timestamp'] ?? 'Unknown'}',
                              style: TextStyle(fontSize: 16, color: Colors.white70),
                            ),
                            Text(
                              'Date: ${itemData['date'] ?? 'Unknown'}',
                              style: TextStyle(fontSize: 16, color: Colors.white70),
                            ),
                            Text(
                              'Description: ${itemData['description'] ?? 'Unknown'}',
                              style: TextStyle(fontSize: 16, color: Colors.white70),
                            ),
                            SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                _updateStatusToAction(itemData['id']);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => GovernmentActionsScreen(datakey: itemData['datakey']),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green[700],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text('Take action'),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          return Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => GovernmentDashboard(),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.purple,
          automaticallyImplyLeading: false,
          title: Center(
            child: Text(
              'Complaints',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
        ),
        body: _buildGuideListView(),
      ),
    );
  }
}
