import 'package:flutter/material.dart';
import '../models/request_model.dart';

class RequestUIProvider with ChangeNotifier {
  RequestType? _selectedService;
  RequestStatus? _selectedStatus;
  DateTime? _selectedDate;

  RequestType? get selectedService => _selectedService;
  RequestStatus? get selectedStatus => _selectedStatus;
  DateTime? get selectedDate => _selectedDate;

  void initialize(RequestFilter filter) {
    _selectedService = filter.serviceType;
    _selectedStatus = filter.status;
    _selectedDate = filter.date;
  }

  void setService(RequestType? type) {
    _selectedService = type;
    notifyListeners();
  }

  void setStatus(RequestStatus? status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setDate(DateTime? date) {
    _selectedDate = date;
    notifyListeners();
  }

  void reset() {
    _selectedService = null;
    _selectedStatus = null;
    _selectedDate = null;
    notifyListeners();
  }
}
