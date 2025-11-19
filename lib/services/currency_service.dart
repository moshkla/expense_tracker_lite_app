import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CurrencyService {
  // Using exchangerate-api.com free tier (no API key required)
  static const String _baseUrl = 'https://api.exchangerate-api.com/v4/latest';
  
  // Convert EUR to USD
  Future<double?> convertEurToUsd(double eurAmount) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/EUR'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;
        final usdRate = rates['USD'] as num;
        
        return eurAmount * usdRate.toDouble();
      } else {
        throw Exception('Failed to fetch exchange rate: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Currency conversion error: $e');
      return null;
    }
  }

  // Get current EUR to USD rate
  Future<double?> getEurToUsdRate() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/EUR'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;
        return (rates['USD'] as num).toDouble();
      } else {
        return null;
      }
    } catch (e) {
      debugPrint('Failed to get exchange rate: $e');
      return null;
    }
  }

  // Check if API is available
  Future<bool> isApiAvailable() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/EUR'),
      ).timeout(
        const Duration(seconds: 5),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
