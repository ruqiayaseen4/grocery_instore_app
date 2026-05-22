class Validators {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name is too short';
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
      return 'Invalid email';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone is required';
    if (value.trim().length < 10) return 'Invalid phone number';
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) return 'Price is required';
    final price = double.tryParse(value.trim());
    if (price == null || price <= 0) return 'Enter valid price';
    return null;
  }

  static String? validateStock(String? value) {
    if (value == null || value.trim().isEmpty) return 'Stock is required';
    final stock = int.tryParse(value.trim());
    if (stock == null || stock < 0) return 'Enter valid stock quantity';
    return null;
  }

  static String? validateBarcode(String? value) {
    if (value == null || value.trim().isEmpty) return 'Barcode is required';
    return null;
  }
}