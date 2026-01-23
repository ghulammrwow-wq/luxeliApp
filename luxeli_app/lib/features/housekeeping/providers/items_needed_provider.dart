import 'package:flutter/foundation.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import '../../../core/services/api_client.dart';
import '../../../core/constants/app_config.dart';
import '../services/items_needed_service.dart';

class ItemsNeededProvider extends ChangeNotifier {
  late final ItemsNeededService _service;
  final ApiClient _apiClient;

  List<HousekeepingItem> _items = [];
  bool _isLoading = false;
  String? _error;
  String? _partnerId;

  ItemsNeededProvider(AppConfig config) : this._(ApiClient(config));

  ItemsNeededProvider._(this._apiClient)
    : _service = ItemsNeededService(_apiClient);

  List<HousekeepingItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get partnerId => _partnerId;

  void setAccessToken(String? token) {
    if (token != null) {
      _apiClient.setAuthToken(token);
    } else {
      _apiClient.clearAuthToken();
      _items = [];
    }
    notifyListeners();
  }

  void setPartnerId(String? id) {
    _partnerId = id;
    notifyListeners();
  }

  Future<void> fetchItems([String? partnerId]) async {
    final pId = partnerId ?? _partnerId;
    if (pId == null) {
      _error = 'Partner ID is required';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final rawItems = await _service.fetchItemsNeeded(pId);
      _items = rawItems.map((json) => HousekeepingItem.fromJson(json)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createRequest(Map<String, dynamic> requestData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.createRequest(requestData);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
