abstract class GroupEvent {}

class FetchGroupsRequested extends GroupEvent {}

class SearchGroupsRequested extends GroupEvent {
  final String query;

  SearchGroupsRequested(this.query);
}

class CreateGroupRequested extends GroupEvent {
  final String name;
  final String description;

  CreateGroupRequested({required this.name, required this.description});
}

class FetchGroupDetailsRequested extends GroupEvent {
  final String groupId;

  FetchGroupDetailsRequested(this.groupId);
}

class AddGroupMemberRequested extends GroupEvent {
  final String groupId;
  final String email;

  AddGroupMemberRequested({required this.groupId, required this.email});
}

class SearchUsersRequested extends GroupEvent {
  final String query;

  SearchUsersRequested(this.query);
}

class RemoveGroupMemberRequested extends GroupEvent {
  final String groupId;
  final String userId;

  RemoveGroupMemberRequested({required this.groupId, required this.userId});
}

class LeaveGroupRequested extends GroupEvent {
  final String groupId;

  LeaveGroupRequested(this.groupId);
}

class DeleteGroupRequested extends GroupEvent {
  final String groupId;

  DeleteGroupRequested(this.groupId);
}

class CreateExpenseRequested extends GroupEvent {
  final String groupId;
  final String title;
  final num amount;

  CreateExpenseRequested({
    required this.groupId,
    required this.title,
    required this.amount,
  });
}

class UpdateExpenseRequested extends GroupEvent {
  final String groupId;
  final String expenseId;
  final String title;
  final num amount;

  UpdateExpenseRequested({
    required this.groupId,
    required this.expenseId,
    required this.title,
    required this.amount,
  });
}

class DeleteExpenseRequested extends GroupEvent {
  final String groupId;
  final String expenseId;

  DeleteExpenseRequested({required this.groupId, required this.expenseId});
}

class CreateSettlementRequested extends GroupEvent {
  final String groupId;
  final String payerId;
  final String receiverId;
  final String payerName;
  final String receiverName;
  final num amount;

  CreateSettlementRequested({
    required this.groupId,
    required this.payerId,
    required this.receiverId,
    required this.payerName,
    required this.receiverName,
    required this.amount,
  });
}
