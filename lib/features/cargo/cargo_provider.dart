import 'package:flutter/foundation.dart';



import '../../core/api/api_client.dart';

import '../../core/models/cargo_order.dart';

import 'cargo_filters.dart';



class CargoProvider extends ChangeNotifier {

  final List<CargoOrder> _orders = [];

  CargoFilters _filters = const CargoFilters();

  bool _isLoading = false;

  String? _error;



  List<CargoOrder> get orders => List.unmodifiable(_orders);

  CargoFilters get filters => _filters;

  bool get isLoading => _isLoading;

  String? get error => _error;



  Future<void> fetchOrders() async {

    _isLoading = true;

    _error = null;

    notifyListeners();

    try {

      final params = _filters.toQueryParams();

      final list = await ApiClient.instance.getOrders(

        minPrice: params['minPrice'] as num?,

      );

      _orders

        ..clear()

        ..addAll(list);

    } catch (e) {

      _error = e.toString();

    } finally {

      _isLoading = false;

      notifyListeners();

    }

  }



  Future<CargoOrder?> fetchOrder(String id) async {

    try {

      return await ApiClient.instance.getOrder(id);

    } catch (e) {

      _error = e.toString();

      notifyListeners();

      return null;

    }

  }



  Future<bool> acceptOrder(String id) async {

    try {

      await ApiClient.instance.post('/cargo/orders/$id/accept');

      await fetchOrders();

      return true;

    } catch (e) {

      _error = e.toString();

      notifyListeners();

      return false;

    }

  }



  Future<CargoOrder?> releaseOrder(String id) async {

    try {

      return await ApiClient.instance.releaseOrder(id);

    } catch (e) {

      _error = e.toString();

      notifyListeners();

      return null;

    }

  }



  Future<CargoOrder?> refundOrder(String id) async {

    try {

      return await ApiClient.instance.refundOrder(id);

    } catch (e) {

      _error = e.toString();

      notifyListeners();

      return null;

    }

  }



  void setFilters(CargoFilters filters) {

    _filters = filters;

    notifyListeners();

  }

}


