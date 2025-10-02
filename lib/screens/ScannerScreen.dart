import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_laravel_qr_attendance/screens/AttendanceAlreadyMarkedScreen.dart';
import 'package:provider/provider.dart';

import '../services/Auth.dart';
import 'AttendanceMarkedSuccessfullyScreen.dart';

class ScannerScreen extends StatefulWidget {
  final String title;

  const ScannerScreen({Key? key, required this.title}) : super(key: key);

  @override
  _ScannerScreenState createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  String barcode = 'No data';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Number of tabs
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          bottom: TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.home), // Icon for Home tab
                text: 'Home',
              ),
              Tab(
                icon: Icon(Icons.qr_code), // Icon for QR Scanner tab
                text: 'QR Scanner',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Home Tab
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Home Tab Content'),
                  // Add other content for Home tab
                ],
              ),
            ),
            // QR Scanner Tab
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Scanned Data: $barcode'),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => startScan(),
                    child: Text('Start QR scan'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> startScan() async {
    String barcodeScanResult = await FlutterBarcodeScanner.scanBarcode(
      '#2ecc71', // color of the toolbar
      'Cancel', // text for the cancel button
      true, // show flash icon
      ScanMode.QR, // specify the type of scan
    );

    if (!mounted) return;

    setState(() {
      barcode = barcodeScanResult;
    });

    print("QR Code ${barcodeScanResult.toString()}");

    String inputString = barcodeScanResult;

    List<String> explodedList = inputString.split("&");

    print(explodedList);

    Map<String, dynamic> qrData = {
      "event_id": explodedList[0],
      "event_name": explodedList[1],
      "event_date": explodedList[2],
      "event_location": explodedList[3],
    };

    Map<String, dynamic> requestData = {
      "qr_data": qrData,
    };

    // Await the markAttendance function
    Provider.of<Auth>(context, listen: false)
        .markAttendance(attendance: requestData);

    bool success =
        Provider.of<Auth>(context, listen: false).markAttendanceSuccess;

    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AttendanceMarkedSuccessfullyScreen(
            title: 'Success',
          ),
        ),
      );

      // Reset markAttendanceSuccess to false
      Provider.of<Auth>(context, listen: false).resetMarkAttendanceSuccess();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AttendanceAlreadyMarkedScreen(
            title: 'Warning',
          ),
        ),
      );
    }
  }
}
