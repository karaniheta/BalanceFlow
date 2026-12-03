abstract class ProfileEvent {}

class FetchProfileRequested extends ProfileEvent {}

class UpdateProfileRequested extends ProfileEvent {
  final String fullName;

  UpdateProfileRequested({required this.fullName});
}

class ChangePasswordRequested extends ProfileEvent {
  final String oldPassword;
  final String newPassword;

  ChangePasswordRequested({
    required this.oldPassword,
    required this.newPassword,
  });
}
