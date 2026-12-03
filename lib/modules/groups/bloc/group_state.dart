class GroupState {
  final bool isLoading;
  final bool isActionLoading;
  final List<dynamic> groups;
  final Map<String, dynamic>? groupDetails;
  final List<dynamic> members;
  final List<dynamic> expenses;
  final List<dynamic> balances;
  final List<dynamic> settlements;
  final List<dynamic> settlementHistory;
  final List<dynamic> activities;
  final List<dynamic> searchedUsers;
  final String? currentUserEmail;
  final String? error;
  final String? message;
  final bool didExitGroup;

  const GroupState({
    this.isLoading = false,
    this.isActionLoading = false,
    this.groups = const [],
    this.groupDetails,
    this.members = const [],
    this.expenses = const [],
    this.balances = const [],
    this.settlements = const [],
    this.settlementHistory = const [],
    this.activities = const [],
    this.searchedUsers = const [],
    this.currentUserEmail,
    this.error,
    this.message,
    this.didExitGroup = false,
  });

  GroupState copyWith({
    bool? isLoading,
    bool? isActionLoading,
    List<dynamic>? groups,
    Map<String, dynamic>? groupDetails,
    List<dynamic>? members,
    List<dynamic>? expenses,
    List<dynamic>? balances,
    List<dynamic>? settlements,
    List<dynamic>? settlementHistory,
    List<dynamic>? activities,
    List<dynamic>? searchedUsers,
    String? currentUserEmail,
    String? error,
    String? message,
    bool? didExitGroup,
    bool clearFeedback = false,
  }) {
    return GroupState(
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      groups: groups ?? this.groups,
      groupDetails: groupDetails ?? this.groupDetails,
      members: members ?? this.members,
      expenses: expenses ?? this.expenses,
      balances: balances ?? this.balances,
      settlements: settlements ?? this.settlements,
      settlementHistory: settlementHistory ?? this.settlementHistory,
      activities: activities ?? this.activities,
      searchedUsers: searchedUsers ?? this.searchedUsers,
      currentUserEmail: currentUserEmail ?? this.currentUserEmail,
      error: clearFeedback ? null : error,
      message: clearFeedback ? null : message,
      didExitGroup: didExitGroup ?? false,
    );
  }
}
