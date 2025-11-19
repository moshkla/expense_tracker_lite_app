import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamController<bool>? _connectivityController;

  Stream<bool> get connectivityStream {
    _connectivityController ??= StreamController<bool>.broadcast(
      onListen: _startListening,
      onCancel: _stopListening,
    );
    return _connectivityController!.stream;
  }

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  void _startListening() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final isConnected = results.isNotEmpty && 
          results.any((result) => result != ConnectivityResult.none);
      _connectivityController?.add(isConnected);
    });
    
    // Check initial connectivity
    _checkInitialConnectivity();
  }

  void _stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final isConnected = results.isNotEmpty && 
          results.any((result) => result != ConnectivityResult.none);
      _connectivityController?.add(isConnected);
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
      _connectivityController?.add(false);
    }
  }

  Future<bool> isConnected() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.isNotEmpty && 
          results.any((result) => result != ConnectivityResult.none);
    } catch (e) {
      return false;
    }
  }

  void dispose() {
    _subscription?.cancel();
    _connectivityController?.close();
  }
}
