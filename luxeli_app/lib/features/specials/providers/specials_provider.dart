import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:luxeli_app/features/specials/models/special_request_model.dart';
import 'package:luxeli_app/core/services/api_client.dart';
import 'package:luxeli_app/features/specials/services/specials_service.dart';
import 'package:luxeli_app/core/constants/app_config.dart';

class SpecialsProvider extends ChangeNotifier {
  final List<SpecialRequestModel> _specials = [];
  final SpecialsService _service;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;
  String? _partnerId;

  SpecialsProvider(AppConfig config) : this._(ApiClient(config));

  SpecialsProvider._(ApiClient apiClient)
    : _service = SpecialsService(apiClient);

  // Form State
  String _title = '';
  String _description = '';

  String get title => _title;
  String get description => _description;

  List<SpecialRequestModel> get specials => [..._specials];
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;
  String? get partnerId => _partnerId;

  void updateTitle(String value) {
    _title = value;
    notifyListeners();
  }

  void updateDescription(String value) {
    _description = value;
    notifyListeners();
  }

  void clearForm() {
    _title = '';
    _description = '';
    notifyListeners();
  }

  void setAccessToken(String? token) {
    if (token != null) {
      _service.api.setAuthToken(token);
      _isInitialized = false;
    }
  }

  void setPartnerId(String? pid) {
    _partnerId = pid;
    notifyListeners();
  }

  Future<void> fetchRequests({bool forceRefresh = false}) async {
    if (_isInitialized && !forceRefresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Ensure token is set from SharedPreferences if not already there
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) {
        _service.api.setAuthToken(token);
      }

      _partnerId ??= prefs.getString('partner_id');

      final fetched = await _service.fetchRequests(partnerId: _partnerId);
      _specials.clear();
      _specials.addAll(fetched);
      _specials.sort((a, b) => b.requestTime.compareTo(a.requestTime));
    } catch (e) {
      _error = e.toString();
      debugPrint('SpecialsProvider: Error fetching requests: $e');
    } finally {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitRequest({
    required String title,
    required String description,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _service.submitRequest(
        title: title,
        description: description,
        partnerId: _partnerId,
      );

      if (response.success) {
        // Refresh history immediately upon success
        await fetchRequests(forceRefresh: true);
        clearForm();
      } else {
        throw Exception(response.error ?? 'Failed to submit request');
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetInitialization() {
    _isInitialized = false;
    notifyListeners();
  }
}
