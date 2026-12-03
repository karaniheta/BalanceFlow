import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../api.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<ForgotPasswordRequested>(_onForgotPassword);
    on<VerifyOtpRequested>(_onVerifyOtp);
    on<ResetPasswordRequested>(_onResetPassword);
    on<LogoutRequested>(_onLogout);
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await Api.postRequest(
        ApiEndpoints.login,
        body: {'email': event.email, 'password': event.password},
      );
      if (response is Map<String, dynamic> && response['token'] != null) {
        await Api.saveToken(response['token']);
      }
      emit(AuthSuccess(message: 'Login successful'));
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
    }
  }

  Future<void> _onRegister(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await Api.postRequest(
        ApiEndpoints.register,
        body: {
          'fullName': event.fullName,
          'email': event.email,
          'password': event.password,
        },
      );
      emit(AuthSuccess(message: 'Registration successful. Please login.'));
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
    }
  }

  Future<void> _onForgotPassword(ForgotPasswordRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await Api.postRequest(
        ApiEndpoints.sendOtp,
        body: {'email': event.email},
      );
      emit(AuthOtpSent(email: event.email));
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
    }
  }

  Future<void> _onVerifyOtp(VerifyOtpRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await Api.postRequest(
        ApiEndpoints.verifyOtp,
        body: {'email': event.email, 'otp': event.otp},
      );
      emit(AuthOtpVerified(email: event.email));
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
    }
  }

  Future<void> _onResetPassword(ResetPasswordRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await Api.postRequest(
        ApiEndpoints.resetPassword,
        body: {'email': event.email, 'newPassword': event.newPassword},
      );
      emit(AuthSuccess(message: 'Password reset successful. Please login.'));
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await Api.clearToken();
    emit(AuthInitial());
  }
}
