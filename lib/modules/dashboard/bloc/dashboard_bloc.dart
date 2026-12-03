import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(const DashboardState()) {
    on<FetchDashboardRequested>(_onFetchDashboard);
    on<MarkNotificationReadRequested>(_onMarkNotificationRead);
    on<MarkAllNotificationsReadRequested>(_onMarkAllNotificationsRead);
  }

  Future<void> _onFetchDashboard(
    FetchDashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final results = await Future.wait([
        Api.getRequest(ApiEndpoints.dashboard),
        Api.getRequest(ApiEndpoints.dashboardStats),
        Api.getRequest(ApiEndpoints.notifications),
      ]);
      emit(
        state.copyWith(
          isLoading: false,
          summary: _asMap(results[0]),
          stats: _asMap(results[1]),
          notifications: _asList(results[2]),
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onMarkNotificationRead(
    MarkNotificationReadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
    try {
      await Api.patchRequest(
        ApiEndpoints.notificationRead(event.notificationId),
      );
      final updated = state.notifications.map((notification) {
        final item = _asMap(notification);
        if (_text(item, ['id', '_id']) == event.notificationId) {
          return {...item, 'isRead': true};
        }
        return notification;
      }).toList();
      emit(state.copyWith(notifications: updated));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onMarkAllNotificationsRead(
    MarkAllNotificationsReadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
    try {
      await Api.patchRequest(ApiEndpoints.notificationsReadAll);
      final updated = state.notifications
          .map((notification) => {..._asMap(notification), 'isRead': true})
          .toList();
      emit(
        state.copyWith(
          notifications: updated,
          message: 'Notifications marked read',
        ),
      );
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<dynamic> _asList(dynamic value) {
  if (value is List<dynamic>) return value;
  if (value is Map<String, dynamic> && value['data'] is List<dynamic>) {
    return value['data'] as List<dynamic>;
  }
  if (value is Map<String, dynamic> &&
      value['notifications'] is List<dynamic>) {
    return value['notifications'] as List<dynamic>;
  }
  return <dynamic>[];
}

String _text(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value != null && value.toString().isNotEmpty) return value.toString();
  }
  return '';
}
