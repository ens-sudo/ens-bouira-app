class AppConfig {
  AppConfig._();

  static const String appName = 'ENS Bouira';
  static const String appVersion = '1.0.0';

  /// جذر الموقع
  static const String siteRoot = 'https://site.univ-bouira.dz/ens';

  /// النقل المضمون (يعمل على أي استضافة)
  static const String ajaxBase = '$siteRoot/wp-admin/admin-ajax.php';

  /// واجهة البيانات
  static const String dataAction = 'ensapp';

  /// واجهة الإشعارات
  static const String pushAction = 'enspush';

  /// مواضيع الإشعارات
  static const List<String> topics = <String>[
    'ens_all',
    'ens_news',
    'ens_events',
    'ens_activities',
  ];

  static const String notificationChannel = 'ens_main';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 35);
  static const Duration cacheLifetime = Duration(minutes: 10);
}
