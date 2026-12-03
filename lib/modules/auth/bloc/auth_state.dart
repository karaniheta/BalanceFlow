abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final String message;
  AuthSuccess({required this.message});
}

class AuthFailure extends AuthState {
  final String error;
  AuthFailure({required this.error});
}

class AuthOtpSent extends AuthState {
  final String email;
  AuthOtpSent({required this.email});
}

class AuthOtpVerified extends AuthState {
  final String email;
  AuthOtpVerified({required this.email});
}
