import 'package:material_ui/material_ui.dart';

enum KairosIntent {
  amistad(
    apiValue: 'amistad',
    label: 'Nuevas amistades',
    subtitle: 'Ampliar tu círculo social cerca de ti',
    icon: Icons.people_alt_outlined,
  ),
  charlar(
    apiValue: 'charlar',
    label: 'Charlar en el momento',
    subtitle: 'Conversación casual sin presiones',
    icon: Icons.local_cafe_outlined,
  ),
  networking(
    apiValue: 'networking',
    label: 'Networking / Estudio',
    subtitle: 'Conectar por carrera, campus o proyectos',
    icon: Icons.lightbulb_outline,
  ),
  evento(
    apiValue: 'evento',
    label: 'Compartir evento',
    subtitle: 'Conciertos, actividades o espacios en común',
    icon: Icons.celebration_outlined,
  );

  const KairosIntent({
    required this.apiValue,
    required this.label,
    required this.subtitle,
    required this.icon,
  });

  final String apiValue;
  final String label;
  final String subtitle;
  final IconData icon;

  static KairosIntent? fromApi(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    for (final item in KairosIntent.values) {
      if (item.apiValue == raw) {
        return item;
      }
    }
    return null;
  }
}

class SocialLinks {
  const SocialLinks({
    this.instagram,
    this.whatsapp,
  });

  final String? instagram;
  final String? whatsapp;

  bool get hasAny =>
      (instagram != null && instagram!.trim().isNotEmpty) ||
      (whatsapp != null && whatsapp!.trim().isNotEmpty);

  factory SocialLinks.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const SocialLinks();
    }
    return SocialLinks(
      instagram: json['instagram']?.toString(),
      whatsapp: json['whatsapp']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'instagram': instagram?.trim(),
      'whatsapp': whatsapp?.trim(),
    };
  }
}

class KairosUser {
  const KairosUser({
    required this.id,
    required this.name,
    required this.email,
    required this.isVerified,
    this.verifiedAt,
    this.bio,
    this.avatarUrl,
    this.intent,
    this.interests = const [],
    this.socialLinks = const SocialLinks(),
    this.isProfileComplete = false,
    this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final bool isVerified;
  final DateTime? verifiedAt;
  final String? bio;
  final String? avatarUrl;
  final KairosIntent? intent;
  final List<String> interests;
  final SocialLinks socialLinks;
  final bool isProfileComplete;
  final DateTime? createdAt;

  factory KairosUser.fromJson(Map<String, dynamic> json) {
    final rawInterests = json['interests'];
    final interestsList = rawInterests is List
        ? rawInterests.map((e) => e.toString()).toList()
        : const <String>[];

    final rawSocial = json['social_links'];
    final socialMap = rawSocial is Map<String, dynamic>
        ? rawSocial
        : (rawSocial is Map
              ? rawSocial.map((k, v) => MapEntry(k.toString(), v))
              : null);

    final parsedIntent = KairosIntent.fromApi(json['intent']?.toString());
    final explicitComplete = json['is_profile_complete'];
    final computedComplete = explicitComplete is bool
        ? explicitComplete
        : (parsedIntent != null && interestsList.isNotEmpty);

    return KairosUser(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      isVerified: json['is_verified'] == true,
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'].toString())
          : null,
      bio: json['bio']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      intent: parsedIntent,
      interests: interestsList,
      socialLinks: SocialLinks.fromJson(socialMap),
      isProfileComplete: computedComplete,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  KairosUser copyWith({
    String? name,
    bool? isVerified,
    DateTime? verifiedAt,
    String? bio,
    String? avatarUrl,
    KairosIntent? intent,
    List<String>? interests,
    SocialLinks? socialLinks,
    bool? isProfileComplete,
  }) {
    final nextIntent = intent ?? this.intent;
    final nextInterests = interests ?? this.interests;
    return KairosUser(
      id: id,
      name: name ?? this.name,
      email: email,
      isVerified: isVerified ?? this.isVerified,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      intent: nextIntent,
      interests: nextInterests,
      socialLinks: socialLinks ?? this.socialLinks,
      isProfileComplete:
          isProfileComplete ??
          (nextIntent != null && nextInterests.isNotEmpty),
      createdAt: createdAt,
    );
  }
}
