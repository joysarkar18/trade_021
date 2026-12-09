abstract class Routes {
  static const orders = _Paths.orders;
  static const portfolio = _Paths.portfolio;
  static const watchlist = _Paths.watchlist;
  static const login = _Paths.login;
  static const signUp = _Paths.signUp;
  static const home = _Paths.home;
  static const stockDetail = _Paths.stockDetail;
  Routes._();
}

abstract class _Paths {
  static const orders = '/orders';
  static const portfolio = '/portfolio';
  static const watchlist = '/watchlist';
  static const login = '/login';
  static const signUp = '/signup';
  static const home = '/home';
  static const stockDetail = '/stock/:symbol';
  _Paths._();
}

abstract class _Names {
  static const orders = 'orders';
  static const portfolio = 'portfolio';
  static const watchlist = 'watchlist';
  static const login = 'login';
  static const signUp = 'signup';
  static const home = 'home';
  static const stockDetail = 'stockDetail';
  _Names._();
}

abstract class Names {
  static const orders = _Names.orders;
  static const portfolio = _Names.portfolio;
  static const watchlist = _Names.watchlist;
  static const login = _Names.login;
  static const signUp = _Names.signUp;
  static const home = _Names.home;
  static const stockDetail = _Names.stockDetail;
  Names._();
}
