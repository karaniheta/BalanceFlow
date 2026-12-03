abstract class AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested(this.email, this.password);
}

class RegisterRequested extends AuthEvent {
  final String fullName;
  final String email;
  final String password;
  RegisterRequested(this.fullName, this.email, this.password);
}

class ForgotPasswordRequested extends AuthEvent {
  final String email;
  ForgotPasswordRequested(this.email);
}

class VerifyOtpRequested extends AuthEvent {
  final String email;
  final String otp;
  VerifyOtpRequested(this.email, this.otp);
}

class ResetPasswordRequested extends AuthEvent {
  final String email;
  final String newPassword;
  ResetPasswordRequested(this.email, this.newPassword);
}

class LogoutRequested extends AuthEvent {}
