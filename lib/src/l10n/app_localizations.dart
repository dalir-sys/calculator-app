import 'package:flutter/material.dart';

/// Lightweight, dependency-free localization. Supports English and Persian
/// (Farsi); Persian triggers right-to-left layout automatically via Flutter's
/// locale-aware [Directionality].
class AppLocalizations {
  AppLocalizations(this.locale);
  final Locale locale;

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static const LocalizationsDelegate<AppLocalizations> delegate = _Delegate();

  static const _values = <String, Map<String, String>>{
    'appTitle': {'en': 'Calc Suite', 'fa': 'ماشین‌حساب'},
    'calculator': {'en': 'Calculator', 'fa': 'ماشین‌حساب'},
    'scientific': {'en': 'Scientific', 'fa': 'علمی'},
    'programmer': {'en': 'Programmer', 'fa': 'برنامه‌نویس'},
    'graphing': {'en': 'Graphing', 'fa': 'رسم نمودار'},
    'units': {'en': 'Unit Converter', 'fa': 'تبدیل واحد'},
    'currency': {'en': 'Currency', 'fa': 'ارز'},
    'finance': {'en': 'Financial', 'fa': 'مالی'},
    'date': {'en': 'Date', 'fa': 'تاریخ'},
    'percentage': {'en': 'Percentage', 'fa': 'درصد'},
    'health': {'en': 'Health / BMI', 'fa': 'سلامت'},
    'history': {'en': 'History', 'fa': 'تاریخچه'},
    'favorites': {'en': 'Favorites', 'fa': 'علاقه‌مندی‌ها'},
    'tools': {'en': 'All tools', 'fa': 'همه ابزارها'},
    'settings': {'en': 'Settings', 'fa': 'تنظیمات'},
    'theme': {'en': 'Theme', 'fa': 'پوسته'},
    'language': {'en': 'Language', 'fa': 'زبان'},
    'light': {'en': 'Light', 'fa': 'روشن'},
    'dark': {'en': 'Dark', 'fa': 'تیره'},
    'system': {'en': 'System', 'fa': 'سیستم'},
    'search': {'en': 'Search', 'fa': 'جستجو'},
    'clear': {'en': 'Clear', 'fa': 'پاک کردن'},
    'export': {'en': 'Export', 'fa': 'خروجی'},
    'copy': {'en': 'Copy', 'fa': 'کپی'},
    'edit': {'en': 'Edit', 'fa': 'ویرایش'},
    'delete': {'en': 'Delete', 'fa': 'حذف'},
    'pin': {'en': 'Pin', 'fa': 'سنجاق'},
    'reuse': {'en': 'Reuse', 'fa': 'استفاده مجدد'},
    'noHistory': {'en': 'No calculations yet', 'fa': 'هنوز محاسبه‌ای نیست'},
    'result': {'en': 'Result', 'fa': 'نتیجه'},
    'from': {'en': 'From', 'fa': 'از'},
    'to': {'en': 'To', 'fa': 'به'},
    'amount': {'en': 'Amount', 'fa': 'مقدار'},
    'loan': {'en': 'Loan / Mortgage', 'fa': 'وام'},
    'compound': {'en': 'Compound Interest', 'fa': 'بهره مرکب'},
    'margin': {'en': 'Profit Margin', 'fa': 'حاشیه سود'},
    'discountTax': {'en': 'Discount & Tax', 'fa': 'تخفیف و مالیات'},
    'savings': {'en': 'Savings Goal', 'fa': 'هدف پس‌انداز'},
    'refresh': {'en': 'Refresh rates', 'fa': 'به‌روزرسانی نرخ‌ها'},
    'offlineRates': {
      'en': 'Live rates unavailable — using saved/offline rates.',
      'fa': 'نرخ زنده در دسترس نیست — استفاده از نرخ ذخیره‌شده.'
    },
  };

  String t(String key) {
    final entry = _values[key];
    if (entry == null) return key;
    return entry[locale.languageCode] ?? entry['en'] ?? key;
  }
}

class _Delegate extends LocalizationsDelegate<AppLocalizations> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) => ['en', 'fa'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_Delegate old) => false;
}
