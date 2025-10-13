import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationFilterProvider with ChangeNotifier {
  String? _country;
  String? _state;
  String? _district;
  String? _taluka;

  String? get country => _country;
  String? get state => _state;
  String? get district => _district;
  String? get taluka => _taluka;

  bool get hasAnyFilter =>
      _country != null ||
      _state != null ||
      _district != null ||
      _taluka != null;

  Future<void> loadFilters() async {
    //log('========in load filters');
    final prefs = await SharedPreferences.getInstance();
    _country = prefs.getString('location_country');
    _state = prefs.getString('location_state');
    _district = prefs.getString('location_district');
    _taluka = prefs.getString('location_taluka');
    notifyListeners();
  }

  Future<void> setFilters({
    String? country,
    String? state,
    String? district,
    String? taluka,
  }) async {
    //log('========in SET filters');

    final prefs = await SharedPreferences.getInstance();
    _country = country;
    _state = state;
    _district = district;
    _taluka = taluka;

    if (country != null) {
      prefs.setString('location_country', country);
    } else {
      prefs.remove('location_country');
    }

    if (state != null) {
      prefs.setString('location_state', state);
    } else {
      prefs.remove('location_state');
    }

    if (district != null) {
      prefs.setString('location_district', district);
    } else {
      prefs.remove('location_district');
    }

    if (taluka != null) {
      prefs.setString('location_taluka', taluka);
    } else {
      prefs.remove('location_taluka');
    }
    notifyListeners();
  }

  Future<void> clearFilters() async {
    //log('========in clear filters');

    final prefs = await SharedPreferences.getInstance();
    _country = null;
    _state = null;
    _district = null;
    _taluka = null;

    await prefs.remove('location_country');
    await prefs.remove('location_state');
    await prefs.remove('location_district');
    await prefs.remove('location_taluka');

    notifyListeners();
  }
}
