import 'package:flutter/foundation.dart';

/// Minimal two-language lookup.
///
/// Deliberately dependency-free so the template stays easy to read. If you
/// need plurals, dates, or more than a couple of languages, move to
/// `flutter_localizations` with ARB files — this is meant as a starting point,
/// not a replacement for proper i18n.
class AppStrings extends ChangeNotifier {
  AppStrings({String locale = 'en'}) : _locale = locale;

  String _locale;
  String get locale => _locale;

  static const supported = ['en', 'hi'];

  void setLocale(String locale) {
    if (!supported.contains(locale) || locale == _locale) return;
    _locale = locale;
    notifyListeners();
  }

  void toggle() => setLocale(_locale == 'en' ? 'hi' : 'en');

  String call(String key) =>
      (_locale == 'hi' ? _hi[key] : _en[key]) ?? _en[key] ?? key;

  static const _en = <String, String>{
    'app_name': 'Delivery Panel',
    'login_title': 'Partner Login',
    'login_subtitle': 'Sign in to see your deliveries',
    'email': 'Email',
    'password': 'Password',
    'sign_in': 'Sign in',
    'sign_out': 'Sign out',
    'my_deliveries': 'My Deliveries',
    'pending': 'Pending',
    'delivered': 'Delivered',
    'total': 'Total',
    'no_pending': 'No pending deliveries',
    'no_pending_sub': 'New orders will appear here.',
    'no_delivered': 'Nothing delivered yet',
    'no_delivered_sub': 'Completed deliveries will appear here.',
    'order_details': 'Order Details',
    'customer': 'Customer',
    'phone': 'Phone',
    'address': 'Address',
    'items': 'Items',
    'amount': 'Amount',
    'call_customer': 'Call customer',
    'collect_cash': 'Collect cash',
    'collect_cash_note': 'Collect {amount} from the customer on delivery.',
    'status_confirmed': 'Confirmed',
    'status_out': 'Out for delivery',
    'status_delivered': 'Delivered',
    'mark_out': 'Mark out for delivery',
    'mark_delivered': 'Mark as delivered',
    'confirm': 'Confirm',
    'cancel': 'Cancel',
    'confirm_out_body': 'Mark this order as out for delivery?',
    'confirm_delivered_body': 'Confirm this order has been delivered?',
    'updated': 'Order updated',
    'something_wrong': 'Something went wrong. Please try again.',
  };

  static const _hi = <String, String>{
    'app_name': 'डिलीवरी पैनल',
    'login_title': 'पार्टनर लॉगिन',
    'login_subtitle': 'अपनी डिलीवरी देखने के लिए साइन इन करें',
    'email': 'ईमेल',
    'password': 'पासवर्ड',
    'sign_in': 'साइन इन',
    'sign_out': 'साइन आउट',
    'my_deliveries': 'मेरी डिलीवरी',
    'pending': 'बाकी',
    'delivered': 'पूरी हुई',
    'total': 'कुल',
    'no_pending': 'कोई बाकी डिलीवरी नहीं',
    'no_pending_sub': 'नए ऑर्डर यहाँ दिखेंगे।',
    'no_delivered': 'अभी कोई डिलीवरी पूरी नहीं हुई',
    'no_delivered_sub': 'पूरी हुई डिलीवरी यहाँ दिखेंगी।',
    'order_details': 'ऑर्डर विवरण',
    'customer': 'ग्राहक',
    'phone': 'फ़ोन',
    'address': 'पता',
    'items': 'सामान',
    'amount': 'राशि',
    'call_customer': 'ग्राहक को कॉल करें',
    'collect_cash': 'नकद लें',
    'collect_cash_note': 'डिलीवरी पर ग्राहक से {amount} लें।',
    'status_confirmed': 'पुष्टि हुई',
    'status_out': 'डिलीवरी के लिए निकला',
    'status_delivered': 'डिलीवर हो गया',
    'mark_out': 'डिलीवरी के लिए निकला चुनें',
    'mark_delivered': 'डिलीवर हो गया चुनें',
    'confirm': 'पुष्टि करें',
    'cancel': 'रद्द करें',
    'confirm_out_body': 'क्या यह ऑर्डर डिलीवरी के लिए निकल गया है?',
    'confirm_delivered_body': 'क्या यह ऑर्डर डिलीवर हो गया है?',
    'updated': 'ऑर्डर अपडेट हुआ',
    'something_wrong': 'कुछ गड़बड़ हुई। दोबारा कोशिश करें।',
  };
}
