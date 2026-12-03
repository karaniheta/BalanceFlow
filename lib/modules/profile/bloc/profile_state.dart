class ProfileState {
  final bool isLoading;
  final bool isSaving;
  final Map<String, dynamic>? profile;
  final String? message;
  final String? error;

  const ProfileState({
    this.isLoading = false,
    this.isSaving = false,
    this.profile,
    this.message,
    this.error,
  });

  ProfileState copyWith({
    bool? isLoading,
    bool? isSaving,
    Map<String, dynamic>? profile,
    String? message,
    String? error,
    bool clearFeedback = false,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      profile: profile ?? this.profile,
      message: clearFeedback ? null : message,
      error: clearFeedback ? null : error,
    );
  }
}
