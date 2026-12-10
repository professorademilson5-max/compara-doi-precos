import 'package:flutter/foundation.dart';

class AppProvider extends ChangeNotifier {
  int _selectedIndex = 0;
  String? _prefilledBarcode;
  String? _prefilledStore;

  int get selectedIndex => _selectedIndex;
  String? get prefilledBarcode => _prefilledBarcode;
  String? get prefilledStore => _prefilledStore;

  void setIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  void navigateToProdutosWithBarcode(String barcode) {
    _prefilledBarcode = barcode;
    _selectedIndex = 0; // Tab 0: Cadastro Global de Produtos
    notifyListeners();
  }

  void clearPrefilledBarcode() {
    _prefilledBarcode = null;
  }
}
