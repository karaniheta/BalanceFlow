class DashboardState {
  final bool isLoading;
  final Map<String, dynamic> summary;
  final Map<String, dynamic> stats;
  final List<dynamic> notifications;
  final String? message;
  final String? error;

  const DashboardState({
    this.isLoading = false,
    this.summary = const {},
    this.stats = const {},
    this.notifications = const [],
    this.message,
    this.error,
  });

  DashboardState copyWith({
    bool? isLoading,
    Map<String, dynamic>? summary,
    Map<String, dynamic>? stats,
    List<dynamic>? notifications,
    String? message,
    String? error,
    bool clearFeedback = false,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      summary: summary ?? this.summary,
      stats: stats ?? this.stats,
      notifications: notifications ?? this.notifications,
      message: clearFeedback ? null : message,
      error: clearFeedback ? null : error,
    );
  }
}
