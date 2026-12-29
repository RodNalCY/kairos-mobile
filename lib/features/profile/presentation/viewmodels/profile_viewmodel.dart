import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kairos_app/core/network/api_exception.dart';
import 'package:kairos_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:kairos_app/features/profile/data/profile_repository.dart';
import 'package:kairos_app/shared/models/kairos_user.dart';

class ProfileFormState {
  const ProfileFormState({
    this.isSaving = false,
    this.isUploadingAvatar = false,
    this.errorMessage,
    this.successMessage,
    this.fieldErrors = const {},
  });

  final bool isSaving;
  final bool isUploadingAvatar;
  final String? errorMessage;
  final String? successMessage;
  final Map<String, List<String>> fieldErrors;

  ProfileFormState copyWith({
    bool? isSaving,
    bool? isUploadingAvatar,
    String? errorMessage,
    String? successMessage,
    bool clearMessages = false,
    Map<String, List<String>>? fieldErrors,
  }) {
    return ProfileFormState(
      isSaving: isSaving ?? this.isSaving,
      isUploadingAvatar: isUploadingAvatar ?? this.isUploadingAvatar,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearMessages ? null : (successMessage ?? this.successMessage),
      fieldErrors:
          clearMessages ? const {} : (fieldErrors ?? this.fieldErrors),
    );
  }
}

class ProfileViewModel extends Notifier<ProfileFormState> {
  @override
  ProfileFormState build() => const ProfileFormState();

  ProfileRepository get _repository => ref.read(profileRepositoryProvider);

  Future<bool> saveProfile({
    required String name,
    String? bio,
    required KairosIntent intent,
    required List<String> interests,
    required SocialLinks socialLinks,
  }) async {
    state = state.copyWith(isSaving: true, clearMessages: true);
    try {
      final updatedUser = await _repository.updateProfile(
        name: name,
        bio: bio,
        intent: intent,
        interests: interests,
        socialLinks: socialLinks,
      );
      ref
          .read(authViewModelProvider.notifier)
          .updateAuthenticatedUser(updatedUser);
      state = const ProfileFormState(
        successMessage: 'Perfil guardado correctamente.',
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: e.message,
        fieldErrors: e.fieldErrors,
      );
      return false;
    }
  }

  Future<bool> uploadAvatar({
    required Uint8List bytes,
    required String filename,
  }) async {
    state = state.copyWith(isUploadingAvatar: true, clearMessages: true);
    try {
      final updatedUser = await _repository.uploadAvatar(
        bytes: bytes,
        filename: filename,
      );
      ref
          .read(authViewModelProvider.notifier)
          .updateAuthenticatedUser(updatedUser);
      state = const ProfileFormState(
        successMessage: 'Foto principal actualizada.',
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isUploadingAvatar: false,
        errorMessage: e.message,
        fieldErrors: e.fieldErrors,
      );
      return false;
    }
  }

  void clearFeedback() {
    state = state.copyWith(clearMessages: true);
  }
}

final profileViewModelProvider =
    NotifierProvider<ProfileViewModel, ProfileFormState>(
      ProfileViewModel.new,
    );
