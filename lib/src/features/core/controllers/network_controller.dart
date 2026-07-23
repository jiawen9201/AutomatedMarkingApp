// File: network_controller.dart
// Description: Handles real-time monitoring of internet connectivity using GetX
// and InternetConnectionChecker. Tracks current and previous network states
// and throws custom exceptions when offline.

import 'package:automark/src/exceptions/exceptions.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class NetworkController extends GetxController {
  var isOnline = true.obs; // Observable boolean for current online status
  var wasOnline = true.obs; // Observable for previous online status

  @override
  void onInit() {
    super.onInit();
    _initializeConnection(); // Start monitoring internet connection
  }

  // Initialize the network connection state
  Future<void> _initializeConnection() async {
    bool isConnected = await InternetConnectionChecker.instance.hasConnection;
    isOnline.value = isConnected;
    wasOnline.value = isConnected;

    // Start real-time status updates
    _checkConnection();
  }

  // Subscribes to network status changes and updates observables
  void _checkConnection() {
    InternetConnectionChecker.instance.onStatusChange.listen((status) {
      bool previousState = isOnline.value;
      isOnline.value = (status == InternetConnectionStatus.connected);

      // Update previous state only if status changed
      if (previousState != isOnline.value) {
        wasOnline.value = previousState;
      }
    });
  }

  // Throws a network error if offline before API calls
  void checkConnectionBeforeAPICall() {
    if (!isOnline.value) {
      throw TExceptions.fromCode('network_error');
    }
  }
}
