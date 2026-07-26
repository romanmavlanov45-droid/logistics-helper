import 'package:flutter/material.dart';

import 'app_localizations_delegate.dart';
import 'arb/app_ru.arb.dart';
import 'arb/app_kk.arb.dart';
import 'arb/app_ky.arb.dart';
import 'arb/app_uz.arb.dart';
import 'arb/app_tg.arb.dart';
import 'arb/app_ka.arb.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const delegate = AppLocalizationsDelegate();

  static const supportedLocales = [
    Locale('ru'),
    Locale('kk'),
    Locale('ky'),
    Locale('uz'),
    Locale('tg'),
    Locale('ka'),
  ];

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static const _maps = {
    'ru': appRuArb,
    'kk': appKkArb,
    'ky': appKyArb,
    'uz': appUzArb,
    'tg': appTgArb,
    'ka': appKaArb,
  };

  Map<String, String> get _strings =>
      _maps[locale.languageCode] ?? appRuArb;

  String _t(String key) => _strings[key] ?? appRuArb[key] ?? key;

  String get appTitle => _t('appTitle');
  String get login => _t('login');
  String get phone => _t('phone');
  String get sendCode => _t('sendCode');
  String get enterOtp => _t('enterOtp');
  String get verify => _t('verify');
  String get cargo => _t('cargo');
  String get profile => _t('profile');
  String get map => _t('map');
  String get settings => _t('settings');
  String get payments => _t('payments');
  String get aiChat => _t('aiChat');
  String get scanDocument => _t('scanDocument');
  String get contracts => _t('contracts');
  String get subscription => _t('subscription');
  String get referrals => _t('referrals');
  String get acceptOrder => _t('acceptOrder');
  String get orderDetails => _t('orderDetails');
  String get filters => _t('filters');
  String get loading => _t('loading');
  String get error => _t('error');
  String get retry => _t('retry');
  String get language => _t('language');
  String get notifications => _t('notifications');
  String get logout => _t('logout');
  String get adLabel => _t('adLabel');
  String get aiGenerated => _t('aiGenerated');
  String get from => _t('from');
  String get to => _t('to');
  String get weight => _t('weight');
  String get price => _t('price');
  String get bodyType => _t('bodyType');
  String get gasStation => _t('gasStation');
  String get parking => _t('parking');
  String get weighStation => _t('weighStation');
  String get border => _t('border');
  String get referralCode => _t('referralCode');
  String get copyCode => _t('copyCode');
  String get shareCode => _t('shareCode');
  String get basicTier => _t('basicTier');
  String get proTier => _t('proTier');
  String get premiumTier => _t('premiumTier');
  String get subscribe => _t('subscribe');
  String get noOrders => _t('noOrders');
  String get applyFilters => _t('applyFilters');
  String get resetFilters => _t('resetFilters');
  String get balance => _t('balance');
  String get rating => _t('rating');
  String get fullName => _t('fullName');
  String get save => _t('save');
  String get typeMessage => _t('typeMessage');
  String get send => _t('send');
  String get takePhoto => _t('takePhoto');
  String get uploadFile => _t('uploadFile');
  String get home => _t('home');
  String get settingsMapType => _t('settings.map_type');
  String get settingsMapTypeMaplibre => _t('settings.map_type_maplibre');
  String get settingsMapTypeOsm => _t('settings.map_type_osm');
  String get offlineNoLocalMaps => _t('offline.no_local_maps');
  String get paymentTitle => _t('payment.title');
  String get paymentPay => _t('payment.pay');
  String get paymentGoToPay => _t('payment.go_to_pay');
  String get paymentRequired => _t('payment.required');
  String get paymentPending => _t('payment.pending');
  String get paymentHeld => _t('payment.held');
  String get paymentCaptured => _t('payment.captured');
  String get paymentRefunded => _t('payment.refunded');
  String get confirmDelivery => _t('confirmDelivery');
  String get cancelOrder => _t('cancelOrder');
  String get cancel => _t('cancel');
}
