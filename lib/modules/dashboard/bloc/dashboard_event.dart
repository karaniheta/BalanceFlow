abstract class DashboardEvent {}

class FetchDashboardRequested extends DashboardEvent {}

class MarkNotificationReadRequested extends DashboardEvent {
  final String notificationId;

  MarkNotificationReadRequested(this.notificationId);
}

class MarkAllNotificationsReadRequested extends DashboardEvent {}
