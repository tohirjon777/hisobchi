// Purpose: Formats monetary values consistently based on the chosen currency.
library;

import 'package:intl/intl.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static const Map<String, String> _symbols = <String, String>{
    'UZS': "so'm",
    'USD': r'$',
    'EUR': '€',
  };

  static String format(num amount, String currencyCode) {
    final String symbol = _symbols[currencyCode] ?? currencyCode;
    final NumberFormat formatter = NumberFormat.currency(
      locale: currencyCode == 'UZS' ? 'uz_UZ' : 'en_US',
      symbol: '$symbol ',
      decimalDigits: currencyCode == 'UZS' ? 0 : 2,
    );
    return formatter.format(amount);
  }
}
