import 'dart:ui' show Color;

import 'notification_model.dart';

class DataInit {
  final List<VideoGuide> videoGuide;
  final List<MobileService> mobileService;
  final List<Resource> resource;
  final List<BookAppointment> bookAppointment;
  final List<Notification> notifications;

  DataInit({
    required this.videoGuide,
    required this.mobileService,
    required this.resource,
    required this.bookAppointment,
    required this.notifications,
  });

  factory DataInit.fromJson(Map<String, dynamic> json) {
    return DataInit(
      videoGuide: (json['video_guide'] as List<dynamic>?)
              ?.map((item) => VideoGuide.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      mobileService: (json['mobile_service'] as List<dynamic>?)
              ?.map((item) => MobileService.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      resource: (json['resource'] as List<dynamic>?)
              ?.map((item) => Resource.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      bookAppointment: (json['book_appointment'] as List<dynamic>?)
              ?.map((item) => BookAppointment.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      notifications: (json['notifications'] as List<dynamic>?)
              ?.map((item) => Notification.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'video_guide': videoGuide.map((item) => item.toJson()).toList(),
      'mobile_service': mobileService.map((item) => item.toJson()).toList(),
      'resource': resource.map((item) => item.toJson()).toList(),
      'book_appointment': bookAppointment.map((item) => item.toJson()).toList(),
      'notifications': notifications.map((item) => item.toJson()).toList(),
    };
  }
}

class VideoGuide {
  final String title;
  final dynamic featuredImage; // Can be String or false
  final String video;
  final int order;

  VideoGuide({
    required this.title,
    required this.featuredImage,
    required this.video,
    required this.order,
  });

  factory VideoGuide.fromJson(Map<String, dynamic> json) {
    return VideoGuide(
      title: json['title'] as String? ?? '',
      featuredImage: json['featured_image'],
      video: json['video'] as String? ?? '',
      order: json['order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'featured_image': featuredImage,
      'video': video,
      'order': order,
    };
  }
}

/// How cards are laid out within a [groupType] section.
enum ServiceGroupLayout {
  /// One full-width card per row (e.g. Auto & Home).
  fullWidth,
  /// Two cards per row (e.g. Health / Travel).
  twoColumn,
}

class MobileService {
  final String title;
  final dynamic featuredImage; // Can be String or false
  final int order;
  final String link;
  final String shortDescription;
  /// Warna strip kiri kartu layanan. Dari API: `accent_color`, `card_accent_color`, atau `color`.
  /// String hex (`#RRGGBB`, `RRGGBB`, `#AARRGGBB`) atau int ARGB (contoh `0xFF6DA544`).
  final Color? accentColor;
  /// Dari API: `group_type` — header section di halaman Services.
  final String groupType;
  /// Dari API: `group_layout` — mis. `two_column` vs full width.
  final String groupLayout;

  MobileService({
    required this.title,
    required this.featuredImage,
    required this.order,
    required this.link,
    required this.shortDescription,
    this.accentColor,
    this.groupType = '',
    this.groupLayout = '',
  });

  static Color? _parseAccentColor(dynamic value) {
    if (value == null) return null;
    if (value is int) return Color(value);
    if (value is String) {
      var s = value.trim();
      if (s.isEmpty) return null;
      if (s.startsWith('#')) s = s.substring(1);
      try {
        if (s.length == 6) {
          return Color(int.parse('FF$s', radix: 16));
        }
        if (s.length == 8) {
          return Color(int.parse(s, radix: 16));
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  factory MobileService.fromJson(Map<String, dynamic> json) {
    return MobileService(
      title: json['title'] as String? ?? '',
      featuredImage: json['featured_image'],
      order: json['order'] as int? ?? 0,
      link: json['link'] as String? ?? '',
      shortDescription: json['short_description'] as String? ?? '',
      accentColor: _parseAccentColor(
        json['accent_color'] ??
            json['card_accent_color'] ??
            json['color'],
      ),
      groupType: json['group_type'] as String? ?? '',
      groupLayout: json['group_layout'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'featured_image': featuredImage,
      'order': order,
      'link': link,
      'short_description': shortDescription,
      if (accentColor != null)
        'accent_color':
            '#${(accentColor!.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
      'group_type': groupType,
      'group_layout': groupLayout,
    };
  }
}

class Resource {
  final String title;
  final dynamic featuredImage; // Can be String or false
  final int order;
  final String link;
  final String shortDescription;

  Resource({
    required this.title,
    required this.featuredImage,
    required this.order,
    required this.link,
    required this.shortDescription,
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    return Resource(
      title: json['title'] as String? ?? '',
      featuredImage: json['featured_image'],
      order: json['order'] as int? ?? 0,
      link: json['link'] as String? ?? '',
      shortDescription: json['short_description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'featured_image': featuredImage,
      'order': order,
      'link': link,
      'short_description': shortDescription,
    };
  }
}

class BookAppointment {
  final String typeOfInsurance;
  final String appointmentType;
  final String agent;
  final String location;
  final String timeNeeded;
  final String appointmentLink;

  BookAppointment({
    required this.typeOfInsurance,
    required this.appointmentType,
    required this.agent,
    required this.location,
    required this.timeNeeded,
    required this.appointmentLink,
  });

  factory BookAppointment.fromJson(Map<String, dynamic> json) {
    return BookAppointment(
      typeOfInsurance: _str(json['type_of_insurance']),
      appointmentType: _str(json['appointment_type']),
      agent: _str(json['agent']),
      location: _str(json['location']),
      timeNeeded: _str(json['time_needed']),
      appointmentLink: _str(json['appointment_link']),
    );
  }

  /// Accepts strings or numbers from the API and decodes HTML entities
  /// WordPress may emit (e.g. "&#038;" -> "&").
  static String _str(dynamic v) {
    if (v == null || v == false) return '';
    return v
        .toString()
        .trim()
        .replaceAll('&#038;', '&')
        .replaceAll('&amp;', '&')
        .replaceAll('&#8211;', '-')
        .replaceAll('&#8217;', "'");
  }

  Map<String, dynamic> toJson() {
    return {
      'type_of_insurance': typeOfInsurance,
      'appointment_type': appointmentType,
      'agent': agent,
      'location': location,
      'time_needed': timeNeeded,
      'appointment_link': appointmentLink,
    };
  }
}










