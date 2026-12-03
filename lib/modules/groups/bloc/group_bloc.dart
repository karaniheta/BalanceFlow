import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api.dart';
import '../../../demo/demo_config.dart';
import 'group_event.dart';
import 'group_state.dart';

class GroupBloc extends Bloc<GroupEvent, GroupState> {
  GroupBloc() : super(const GroupState()) {
    on<FetchGroupsRequested>(_onFetchGroups);
    on<SearchGroupsRequested>(_onSearchGroups);
    on<CreateGroupRequested>(_onCreateGroup);
    on<FetchGroupDetailsRequested>(_onFetchGroupDetails);
    on<SearchUsersRequested>(_onSearchUsers);
    on<AddGroupMemberRequested>(_onAddMember);
    on<RemoveGroupMemberRequested>(_onRemoveMember);
    on<LeaveGroupRequested>(_onLeaveGroup);
    on<DeleteGroupRequested>(_onDeleteGroup);
    on<CreateExpenseRequested>(_onCreateExpense);
    on<UpdateExpenseRequested>(_onUpdateExpense);
    on<DeleteExpenseRequested>(_onDeleteExpense);
    on<CreateSettlementRequested>(_onCreateSettlement);
  }

  Future<void> _onFetchGroups(
    FetchGroupsRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final response = await Api.getRequest(ApiEndpoints.myGroups);
      emit(state.copyWith(isLoading: false, groups: _asList(response, 'groups')));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onCreateGroup(
    CreateGroupRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(isActionLoading: true, clearFeedback: true));
    try {
      final body = {
        'name': event.name,
        if (event.description.isNotEmpty)
          'description': event.description,
      };
      await Api.postRequest(ApiEndpoints.groups, body: body);
      final response = await Api.getRequest(ApiEndpoints.myGroups);
      emit(
        state.copyWith(
          isActionLoading: false,
          groups: _asList(response, 'groups'),
          message: 'Group created successfully',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isActionLoading: false, error: e.toString()));
    }
  }

  Future<void> _onSearchGroups(
    SearchGroupsRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
    try {
      if (event.query.trim().isEmpty) {
        final response = await Api.getRequest(ApiEndpoints.myGroups);
        emit(state.copyWith(groups: _asList(response, 'groups')));
        return;
      }
      final response = await Api.getRequest(
        ApiEndpoints.searchGroups(event.query.trim()),
      );
      emit(state.copyWith(groups: _asList(response, 'groups')));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onFetchGroupDetails(
    FetchGroupDetailsRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final currentUserEmail = await Api.getCurrentUserEmail();
      final results = await Future.wait([
        Api.getRequest(ApiEndpoints.groupDetails(event.groupId)),
        Api.getRequest(ApiEndpoints.groupMembers(event.groupId)),
        Api.getRequest(ApiEndpoints.groupExpenses(event.groupId)),
        Api.getRequest(ApiEndpoints.groupBalances(event.groupId)),
        Api.getRequest(ApiEndpoints.groupSettlements(event.groupId)),
        Api.getRequest(ApiEndpoints.settlementHistory(event.groupId)),
        Api.getRequest(ApiEndpoints.groupActivities(event.groupId)),
      ]);

      emit(
        state.copyWith(
          isLoading: false,
          groupDetails: _asMap(results[0]),
          members: _asList(results[1], 'members'),
          expenses: _asList(results[2], 'expenses'),
          balances: _parseBalances(results[3]),
          settlements: _asList(results[4], 'settlements'),
          settlementHistory: _asList(results[5], 'history'),
          activities: _asList(results[6], 'activities'),
          currentUserEmail: currentUserEmail,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onAddMember(
    AddGroupMemberRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(isActionLoading: true, clearFeedback: true));
    try {
      await Api.postRequest(
        ApiEndpoints.groupMembers(event.groupId),
        body: {'email': event.email},
      );
      final results = await Future.wait([
        Api.getRequest(ApiEndpoints.groupMembers(event.groupId)),
        Api.getRequest(ApiEndpoints.groupDetails(event.groupId)),
        Api.getRequest(ApiEndpoints.groupActivities(event.groupId)),
      ]);
      emit(
        state.copyWith(
          isActionLoading: false,
          members: _asList(results[0], 'members'),
          groupDetails: _asMap(results[1]),
          activities: _asList(results[2], 'activities'),
          searchedUsers: const [],
          message: 'Member added',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isActionLoading: false, error: e.toString()));
    }
  }

  Future<void> _onSearchUsers(
    SearchUsersRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
    try {
      if (event.query.trim().isEmpty) {
        emit(state.copyWith(searchedUsers: const []));
        return;
      }
      final response = await Api.getRequest(
        ApiEndpoints.searchUsers(event.query.trim()),
      );
      emit(state.copyWith(searchedUsers: _asList(response, 'users')));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onRemoveMember(
    RemoveGroupMemberRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(isActionLoading: true, clearFeedback: true));
    try {
      await Api.deleteRequest(ApiEndpoints.groupMember(event.groupId, event.userId));
      final results = await Future.wait([
        Api.getRequest(ApiEndpoints.groupMembers(event.groupId)),
        Api.getRequest(ApiEndpoints.groupDetails(event.groupId)),
        Api.getRequest(ApiEndpoints.groupActivities(event.groupId)),
      ]);
      emit(
        state.copyWith(
          isActionLoading: false,
          members: _asList(results[0], 'members'),
          groupDetails: _asMap(results[1]),
          activities: _asList(results[2], 'activities'),
          message: 'Member removed',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isActionLoading: false, error: e.toString()));
    }
  }

  Future<void> _onLeaveGroup(
    LeaveGroupRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(isActionLoading: true, clearFeedback: true));
    try {
      await Api.postRequest(ApiEndpoints.leaveGroup(event.groupId));
      emit(
        state.copyWith(
          isActionLoading: false,
          message: 'You left the group',
          didExitGroup: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isActionLoading: false, error: e.toString()));
    }
  }

  Future<void> _onDeleteGroup(
    DeleteGroupRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(isActionLoading: true, clearFeedback: true));
    try {
      await Api.deleteRequest(ApiEndpoints.groupDetails(event.groupId));
      emit(
        state.copyWith(
          isActionLoading: false,
          message: 'Group deleted',
          didExitGroup: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isActionLoading: false, error: e.toString()));
    }
  }

  Future<void> _onCreateExpense(
    CreateExpenseRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
    try {
      await Api.postRequest(
        ApiEndpoints.groupExpenses(event.groupId),
        body: {'title': event.title, 'amount': event.amount},
      );
      final results = await Future.wait([
        Api.getRequest(ApiEndpoints.groupExpenses(event.groupId)),
        Api.getRequest(ApiEndpoints.groupBalances(event.groupId)),
        if (DemoConfig.enabled) ...[
          Api.getRequest(ApiEndpoints.groupSettlements(event.groupId)),
          Api.getRequest(ApiEndpoints.groupActivities(event.groupId)),
        ],
      ]);
      emit(
        state.copyWith(
          expenses: _asList(results[0], 'expenses'),
          balances: _parseBalances(results[1]),
          settlements: DemoConfig.enabled
              ? _asList(results[2], 'settlements')
              : null,
          activities: DemoConfig.enabled
              ? _asList(results[3], 'activities')
              : null,
          message: 'Expense added',
        ),
      );
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onUpdateExpense(
    UpdateExpenseRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
    try {
      await Api.patchRequest(
        ApiEndpoints.groupExpense(event.groupId, event.expenseId),
        body: {'title': event.title, 'amount': event.amount},
      );
      final results = await Future.wait([
        Api.getRequest(ApiEndpoints.groupExpenses(event.groupId)),
        Api.getRequest(ApiEndpoints.groupBalances(event.groupId)),
        if (DemoConfig.enabled) ...[
          Api.getRequest(ApiEndpoints.groupSettlements(event.groupId)),
          Api.getRequest(ApiEndpoints.groupActivities(event.groupId)),
        ],
      ]);
      emit(
        state.copyWith(
          expenses: _asList(results[0], 'expenses'),
          balances: _parseBalances(results[1]),
          settlements: DemoConfig.enabled
              ? _asList(results[2], 'settlements')
              : null,
          activities: DemoConfig.enabled
              ? _asList(results[3], 'activities')
              : null,
          message: 'Expense updated',
        ),
      );
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onDeleteExpense(
    DeleteExpenseRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
    try {
      await Api.deleteRequest(ApiEndpoints.groupExpense(event.groupId, event.expenseId));
      final results = await Future.wait([
        Api.getRequest(ApiEndpoints.groupExpenses(event.groupId)),
        Api.getRequest(ApiEndpoints.groupBalances(event.groupId)),
        if (DemoConfig.enabled) ...[
          Api.getRequest(ApiEndpoints.groupSettlements(event.groupId)),
          Api.getRequest(ApiEndpoints.groupActivities(event.groupId)),
        ],
      ]);
      emit(
        state.copyWith(
          expenses: _asList(results[0], 'expenses'),
          balances: _parseBalances(results[1]),
          settlements: DemoConfig.enabled
              ? _asList(results[2], 'settlements')
              : null,
          activities: DemoConfig.enabled
              ? _asList(results[3], 'activities')
              : null,
          message: 'Expense deleted',
        ),
      );
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onCreateSettlement(
    CreateSettlementRequested event,
    Emitter<GroupState> emit,
  ) async {
    emit(state.copyWith(clearFeedback: true));
    try {
      await Api.postRequest(
        ApiEndpoints.groupSettlements(event.groupId),
        body: {'payerId': event.payerId, 'receiverId': event.receiverId, 'amount': event.amount},
      );

      // Fix Settlement Flow: immediately fetch balances, settlements, history, and activities after settlement
      final results = await Future.wait([
        Api.getRequest(ApiEndpoints.groupBalances(event.groupId)),
        Api.getRequest(ApiEndpoints.groupSettlements(event.groupId)),
        Api.getRequest(ApiEndpoints.settlementHistory(event.groupId)),
        Api.getRequest(ApiEndpoints.groupActivities(event.groupId)),
      ]);

      emit(
        state.copyWith(
          balances: _parseBalances(results[0]),
          settlements: _asList(results[1], 'settlements'),
          settlementHistory: _asList(results[2], 'history'),
          activities: _asList(results[3], 'activities'),
          message: 'Settlement created',
        ),
      );
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }
}

List<dynamic> _asList(dynamic value, String key) {
  if (value is List<dynamic>) return value;
  if (value is Map<String, dynamic> && value[key] is List<dynamic>) {
    return value[key] as List<dynamic>;
  }
  if (value is Map<String, dynamic> && value['data'] is List<dynamic>) {
    return value['data'] as List<dynamic>;
  }
  return <dynamic>[];
}

List<dynamic> _parseBalances(dynamic response) {
  if (response is List<dynamic>) return response;
  if (response is Map<String, dynamic> && response['balances'] is List<dynamic>) {
    return response['balances'] as List<dynamic>;
  }
  if (response is Map<String, dynamic> && response['data'] is List<dynamic>) {
    return response['data'] as List<dynamic>;
  }
  if (response is Map<String, dynamic>) {
    return response.entries.map((entry) {
      final value = entry.value;
      if (value is Map<String, dynamic>) {
        return {'name': entry.key, ...value};
      }
      if (value is Map) {
        return {'name': entry.key, ...Map<String, dynamic>.from(value)};
      }
      return {'name': entry.key, 'net': value};
    }).toList();
  }
  return <dynamic>[];
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}
