import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/core/analytics/analytics_event.dart';

abstract interface class AnalyticsService {
  void log(AnalyticsEvent event, [Map<String, Object?> parameters = const {}]);
}

class NoopAnalyticsService implements AnalyticsService {
  const NoopAnalyticsService();

  @override
  void log(
    AnalyticsEvent event, [
    Map<String, Object?> parameters = const {},
  ]) {}
}

final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => const NoopAnalyticsService(),
);
