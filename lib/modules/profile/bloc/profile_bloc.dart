import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(const ProfileState()) {
    on<FetchProfileRequested>(_onFetchProfile);
    on<UpdateProfileRequested>(_onUpdateProfile);
    on<ChangePasswordRequested>(_onChangePassword);
  }

  Future<void> _onFetchProfile(
    FetchProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final response = await Api.getRequest(ApiEndpoints.userProfile);
      emit(
        state.copyWith(
          isLoading: false,
          profile: _asMap(response),
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearFeedback: true));
    try {
      final response = await Api.putRequest(
        ApiEndpoints.userProfile,
        body: {'fullName': event.fullName},
      );
      final updated = {
        ...?state.profile,
        ..._asMap(response),
        'fullName': event.fullName,
      };
      emit(
        state.copyWith(
          isSaving: false,
          profile: updated,
          message: 'Profile updated',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString()));
    }
  }

  Future<void> _onChangePassword(
    ChangePasswordRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearFeedback: true));
    try {
      await Api.postRequest(
        ApiEndpoints.changePassword,
        body: {
          'oldPassword': event.oldPassword,
          'newPassword': event.newPassword,
        },
      );
      emit(
        state.copyWith(
          isSaving: false,
          message: 'Password changed successfully',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString()));
    }
  }
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}
