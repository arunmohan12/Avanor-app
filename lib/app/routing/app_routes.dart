abstract final class AppRoutes {
  static const String login = '/login';
  static const String home = '/';
  static const String leads = '/leads';

  static String leadDetail(int leadId) {
    return '$leads/$leadId';
  }
}
