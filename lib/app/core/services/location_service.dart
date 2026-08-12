import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  static LocationService get instance => _instance;

  bool _isLoaded = false;
  bool _isLoading = false;
  List<dynamic>? _rawCountries;

  final Map<String, List<String>> _stateCache = {};
  final Map<String, List<String>> _districtCache = {};

  Future<void> init() async {
    if (_isLoaded || _isLoading) return;
    _isLoading = true;
    try {
      final jsonText = await rootBundle.loadString(
        'packages/country_state_city_picker/lib/assets/country.json',
      );
      _rawCountries = jsonDecode(jsonText) as List<dynamic>;
      _isLoaded = true;
    } catch (e) {
      debugPrint('LocationService initialization error: $e');
    } finally {
      _isLoading = false;
    }
  }

  Future<List<String>> getCountries() async {
    await init();
    if (_rawCountries == null) return ['India'];
    final countries = _rawCountries!
        .map((item) => (item['name'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    countries.sort();
    return countries;
  }

  Future<List<String>> getStates(String country) async {
    await init();
    if (_rawCountries == null) return [];
    
    // Normalize country search
    final normalizedCountry = country.trim().toLowerCase();
    if (_stateCache.containsKey(normalizedCountry)) {
      return _stateCache[normalizedCountry]!;
    }

    final countryObj = _rawCountries!.firstWhere(
      (item) => (item['name'] ?? '').toString().trim().toLowerCase() == normalizedCountry,
      orElse: () => null,
    );

    if (countryObj == null) return [];

    final stateList = (countryObj['state'] as List<dynamic>? ?? []);
    final states = stateList
        .map((stateObj) {
          var name = (stateObj['name'] ?? '').toString().trim();
          if (name.toLowerCase() == 'maharaja') {
            name = 'Maharashtra';
          }
          return name;
        })
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    states.sort();
    _stateCache[normalizedCountry] = states;
    return states;
  }

  Future<List<String>> getDistricts(String country, String state) async {
    await init();
    if (_rawCountries == null || state.isEmpty) return [];

    final normalizedKey = '${country.trim().toLowerCase()}_${state.trim().toLowerCase()}';
    if (_districtCache.containsKey(normalizedKey)) {
      return _districtCache[normalizedKey]!;
    }

    final normalizedCountry = country.trim().toLowerCase();
    final normalizedState = state.trim().toLowerCase() == 'maharaja'
        ? 'maharashtra'
        : state.trim().toLowerCase();

    final countryObj = _rawCountries!.firstWhere(
      (item) => (item['name'] ?? '').toString().trim().toLowerCase() == normalizedCountry,
      orElse: () => null,
    );

    if (countryObj == null) return [];

    final stateList = (countryObj['state'] as List<dynamic>? ?? []);
    final stateObj = stateList.firstWhere(
      (s) {
        var sName = (s['name'] ?? '').toString().trim().toLowerCase();
        if (sName == 'maharaja') sName = 'maharashtra';
        return sName == normalizedState;
      },
      orElse: () => null,
    );

    if (stateObj == null) return [];

    final cityList = (stateObj['city'] as List<dynamic>? ?? []);
    final districts = cityList
        .map((cityObj) => (cityObj['name'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    districts.sort();
    _districtCache[normalizedKey] = districts;
    return districts;
  }
}
