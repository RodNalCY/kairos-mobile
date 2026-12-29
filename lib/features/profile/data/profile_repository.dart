import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kairos_app/core/network/api_exception.dart';
import 'package:kairos_app/core/network/dio_provider.dart';
import 'package:kairos_app/shared/models/kairos_user.dart';

abstract interface class ProfileRepository {
  Future<KairosUser> updateProfile({
    required String name,
    String? bio,
    required KairosIntent intent,
    required List<String> interests,
    required SocialLinks socialLinks,
  });

  Future<KairosUser> uploadAvatar({
    required Uint8List bytes,
    required String filename,
  });
}

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._dio);

  final Dio _dio;

  @override
  Future<KairosUser> updateProfile({
    required String name,
    String? bio,
    required KairosIntent intent,
    required List<String> interests,
    required SocialLinks socialLinks,
  }) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/profile',
        data: {
          'name': name.trim(),
          'bio': bio?.trim(),
          'intent': intent.apiValue,
          'interests': interests,
          'social_links': socialLinks.toJson(),
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      return KairosUser.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<KairosUser> uploadAvatar({
    required Uint8List bytes,
    required String filename,
  }) async {
    try {
      final safeName = filename.trim().isNotEmpty ? filename.trim() : 'avatar.jpg';
      final ext = safeName.split('.').last.toLowerCase();
      final mimeSubtype = switch (ext) {
        'png' => 'png',
        'webp' => 'webp',
        _ => 'jpeg',
      };

      final formData = FormData.fromMap({
        'avatar': MultipartFile.fromBytes(
          bytes,
          filename: safeName,
          contentType: DioMediaType('image', mimeSubtype),
        ),
      });

      final response = await _dio.post<Map<String, dynamic>>(
        '/profile/avatar',
        data: formData,
      );
      final data = response.data ?? const <String, dynamic>{};
      return KairosUser.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ApiProfileRepository(ref.watch(dioProvider));
});
