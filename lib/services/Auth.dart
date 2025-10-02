import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'package:dio/dio.dart' as Dio;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_laravel_qr_attendance/services/dio.dart';

import '../models/User.dart';
import '../utils/Constants.dart';

class Auth extends ChangeNotifier {

  bool _isLoggedIn = false;

  User? _user;

  String? _token;

  bool get authenticated => _isLoggedIn;

  User? get user => _user;

  // Flutter Secure Storage
  // Create storage
  final storage = new FlutterSecureStorage();

  void login({required Map creds}) async {
    print(creds);

    try {

      Dio.Response response = await dio().post(Constants.LOGIN_ROUTE, data: creds);

      print(response.data);

      String token = response.data.toString();

      this.tryToken(token: token);

      _isLoggedIn = true;
      notifyListeners();

    } catch (e) {
      if (e is DioError) {
        // Handle DioError
        print('DioError: $e');
        if (e.response != null) {
          print('Response data: ${e.response?.data}');
          print('Response status: ${e.response?.statusCode}');
        }
      } else {
        // Handle other errors
        print('Login Error: $e ${Constants.BASE_URL} ${Constants.LOGIN_ROUTE}');
      }
      // Handle the error appropriately (show a message, etc.)
    }
  }

  void tryToken({required String token}) async {

    if(token == null) {
      return;
    }
    else {

      try {

        Dio.Response response = await dio().get(
            '/user',
            options: Dio.Options(headers: {'Authorization' : 'Bearer $token'})
        );

        _isLoggedIn = true;

        this._user = User.fromJson(response.data);

        this._token = token;

        this.storeToken(token: token);

        notifyListeners();

        print(this._user);


      } catch (e) {

      }


    }

  }

  void storeToken({required String token}) async {

    this.storage.write(key: 'token', value: token);

  }

  void logout() async {

    dynamic token = await this.storage.read(key: 'token');

    try {
      print('logout started');

      Dio.Response response = await dio().get(
          Constants.LOGOUT_ROUTE,
          options: Dio.Options(headers: {'Authorization' : 'Bearer $token'})
      );

      print(response.data);

      cleanUp();
      notifyListeners();

      print('logout ended');

    }
    catch (e) {
      print(e);
    }

    notifyListeners();
  }

  void cleanUp() async {

    this._user = null;
    this._isLoggedIn = false;
    this._token = null;

    await storage.delete(key: 'token');

  }

  bool _markAttendanceSuccess = false;

  bool get markAttendanceSuccess => _markAttendanceSuccess;

  int _attendanceStatusCode = 200;

  int get attendanceStatusCode => _attendanceStatusCode;

  void markAttendance({required Map attendance}) async {

    try {
      // Get the user's token
      String? token = await storage.read(key: 'token');

      if (token == null) {
        // Handle case where user is not authenticated
        print('User not authenticated');
        return;
      }

      String eventId = attendance['qr_data']['event_id'];

      Dio.Response response = await dio().post(
          Constants.MARK_ATTENDANCE + eventId.toString(),
          data: attendance,
          options: Dio.Options(headers: {'Authorization' : 'Bearer $token'})
      );

      print(response.data);

      // Handle the response accordingly
      if (response.statusCode == 201) {
        // Profile picture uploaded successfully
        print('Attendance marked successfully ${response.statusCode}');

        // You can handle the successful upload response here
        // If marking attendance is successful, set markAttendanceSuccess to true
        _markAttendanceSuccess = true;

        _attendanceStatusCode = response.statusCode!;

        // Notify listeners to update the UI
        notifyListeners();

      }
      else if(response.statusCode == 200)
      {
        print('Attendance Already marked ${response.statusCode}');

        _markAttendanceSuccess = false;

        _attendanceStatusCode = response.statusCode!;

        // Notify listeners to update the UI
        notifyListeners();
      }
      else
      {
        // Profile picture upload failed
        print('Attendance marked failed: ${response.statusCode} ${response.data}');
        // You can handle the upload failure here

        _markAttendanceSuccess = false;

        // Notify listeners to update the UI
        notifyListeners();
      }
    } catch (e) {
      print('Error during Attendance: $e');
      if (e is DioError) {
        // Handle Dio errors, which include more information about the response
        print('DioError during profile picture upload: ${e.response?.statusCode} ${e.response?.data}');
      } else {
        // Handle other types of errors
        print('Error during Attendance marked: $e');
      }
      // Handle network errors or other exceptions here
    }
  }

  void resetMarkAttendanceSuccess() {
    _markAttendanceSuccess = false;
  }


}
