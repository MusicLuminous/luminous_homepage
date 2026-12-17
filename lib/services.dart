import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;

import 'package:flutter/foundation.dart';

/// 每秒走一次的时钟，驱动顶栏时间与问候语。
class TimeService extends ChangeNotifier {
  DateTime _currentTime = DateTime.now();
  Timer? _timer;

  DateTime get currentTime => _currentTime;

  void start() {
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _updateTime() {
    _currentTime = DateTime.now();
    notifyListeners();
  }

  String getGreeting() {
    final hour = _currentTime.hour;
    if (hour >= 6 && hour < 12) return '早上好';
    if (hour >= 12 && hour < 14) return '中午好';
    if (hour >= 14 && hour < 18) return '下午好';
    if (hour >= 18 && hour < 22) return '晚上好';
    if (hour >= 22 || hour < 2) return '夜深了';
    return '晚安';
  }

  String formatTime() {
    return '${_currentTime.hour.toString().padLeft(2, '0')}:'
        '${_currentTime.minute.toString().padLeft(2, '0')}';
  }

  String formatDate() {
    const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return '${_currentTime.month}月${_currentTime.day}日 '
        '${weekdays[_currentTime.weekday - 1]}';
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}

/// 天气：优先 IP 定位，失败则回退到默认城市。
class WeatherService extends ChangeNotifier {
  static const _apiUrl = 'https://uapis.cn/api/v1/misc/weather';
  static const _defaultCity = '绥化';

  String weatherText = '加载中...';
  String weatherIcon = '☀';
  String temperature = '';

  String get displayText =>
      temperature.isNotEmpty ? '$weatherText $temperature' : weatherText;

  Future<void> loadWeather() async {
    try {
      final response = await html.HttpRequest.request(
        _apiUrl,
        method: 'GET',
        requestHeaders: {'Accept': 'application/json'},
      );
      if (response.status == 200 && _applyJson(response.responseText)) return;
    } catch (_) {
      // IP 定位失败，走城市回退
    }
    await _loadByCity(_defaultCity);
  }

  Future<void> _loadByCity(String city) async {
    try {
      final url = '$_apiUrl?city=${Uri.encodeComponent(city)}';
      final response = await html.HttpRequest.request(
        url,
        method: 'GET',
        requestHeaders: {'Accept': 'application/json'},
      );
      if (response.status != 200 || !_applyJson(response.responseText)) {
        _applyDefault();
      }
    } catch (_) {
      _applyDefault();
    }
    notifyListeners();
  }

  bool _applyJson(String? body) {
    final data = json.decode(body ?? '{}');
    if (data is! Map || data['weather'] == null) return false;
    weatherText = data['weather'];
    temperature = data['temp']?.toString() ?? '';
    weatherIcon = _iconFor(weatherText, data['weather_icon']);
    notifyListeners();
    return true;
  }

  void _applyDefault() {
    weatherText = '阵雨';
    temperature = '9';
    weatherIcon = '🌧';
  }

  String _iconFor(String weather, dynamic code) {
    if (weather.isEmpty && code == null) return '☀';

    final w = weather.toLowerCase();
    if (w.contains('晴')) return '☀';
    if (w.contains('多云')) return '⛅';
    if (w.contains('阴')) return '☁';
    if (w.contains('雨') && w.contains('雷')) return '⛈';
    if (w.contains('雨') && w.contains('小')) return '🌦';
    if (w.contains('雨')) return '🌧';
    if (w.contains('雪')) return '❄';
    if (w.contains('雾') || w.contains('霾')) return '🌫';
    if (w.contains('风')) return '💨';

    if (code != null) {
      final c = code.toString();
      if (c.startsWith('0')) return '☀';
      if (c.startsWith('1')) return '⛅';
      if (c.startsWith('2')) return '☁';
      if (c.startsWith('3') || c.startsWith('4')) return '🌧';
      if (c.startsWith('5')) return '⛈';
      if (c.startsWith('6')) return '❄';
      if (c.startsWith('7')) return '🌫';
    }
    return '☀';
  }
}

/// 随机插画图源。
class ImageService extends ChangeNotifier {
  static const _apiUrl = 'https://uapis.cn/api/v1/random/image';

  String imageUrl = '';

  void loadImage() {
    // ts 防缓存，保证每次刷新都拿到新图
    imageUrl = '$_apiUrl?category=acg&type=pc&ts=${DateTime.now().millisecondsSinceEpoch}';
    notifyListeners();
  }
}

/// 一言。
class HitokotoService extends ChangeNotifier {
  static const _apiUrl = 'https://v1.hitokoto.cn/?encode=text';
  static const _fallback = '但尽人事，莫问前程。';

  String text = _fallback;

  Future<void> load() async {
    try {
      final response = await html.HttpRequest.request(_apiUrl, method: 'GET');
      if (response.status == 200) {
        final t = response.responseText?.trim() ?? '';
        if (t.isNotEmpty) text = t;
      }
    } catch (_) {
      text = _fallback;
    }
    notifyListeners();
  }
}
