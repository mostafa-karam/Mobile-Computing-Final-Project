/// Centralized, non-hardcoded campus configuration.
///
/// Update [campusName], [latitude], [longitude], and related constants here
/// without modifying any weather service or UI business logic.
class CampusConfig {
  CampusConfig._();

  static const String appName = 'Smart Campus';
  static const String universityName = 'University Campus Portal';
  static const String campusName = 'Main Engineering & Science Campus';
  static const String campusCity = 'Cairo, Egypt';

  /// Geographic coordinates used by the Open-Meteo Weather API.
  /// Change these values to target a different campus location.
  static const double latitude = 30.0444;
  static const double longitude = 31.2357;
  static const String timezone = 'auto';

  /// Authorized administrator email addresses allowed to publish, edit, or
  /// delete campus announcements in-app (enforced alongside Firebase RTDB rules).
  static const Set<String> adminEmails = {
    'admin@smartcampus.edu',
    'dean.office@smartcampus.edu',
  };

  /// Helpful campus directory entries displayed in Campus Information.
  static const List<CampusFacilityInfo> facilities = [
    CampusFacilityInfo(
      title: 'Central University Library',
      subtitle: 'Quiet study zones, research desks & digital media lab',
      hours: 'Sun – Thu: 08:00 AM – 09:00 PM | Sat: 10:00 AM – 04:00 PM',
      location: 'Building A, Floors 1–3',
    ),
    CampusFacilityInfo(
      title: 'Student Affairs & Registrar',
      subtitle: 'Enrollment verification, transcripts & academic advising',
      hours: 'Sun – Thu: 09:00 AM – 03:30 PM',
      location: 'Administration Hall, Ground Floor',
    ),
    CampusFacilityInfo(
      title: 'IT Helpdesk & Campus Wi-Fi',
      subtitle: 'Eduroam setup, student portal resets & lab access',
      hours: 'Sun – Thu: 08:30 AM – 04:30 PM',
      location: 'Innovation Hub, Room 104',
    ),
    CampusFacilityInfo(
      title: 'Campus Health & Wellness Center',
      subtitle: 'First aid, general clinic & student counseling',
      hours: 'Daily: 08:00 AM – 08:00 PM (24/7 Emergency On-Call)',
      location: 'Student Services Wing, East Gate',
    ),
  ];

  static const List<CampusContactInfo> emergencyContacts = [
    CampusContactInfo(
      label: 'Campus Security Dispatch',
      value: '+20 2 3567 1000',
      note: '24/7 Emergency & Gate Assistance',
    ),
    CampusContactInfo(
      label: 'Medical Clinic Emergency',
      value: '+20 2 3567 1911',
      note: 'Immediate on-campus medical response',
    ),
    CampusContactInfo(
      label: 'IT Support Desk',
      value: 'helpdesk@smartcampus.edu',
      note: 'Portal & account recovery support',
    ),
  ];
}

/// Describes a campus building or student service facility.
class CampusFacilityInfo {
  const CampusFacilityInfo({
    required this.title,
    required this.subtitle,
    required this.hours,
    required this.location,
  });

  final String title;
  final String subtitle;
  final String hours;
  final String location;
}

/// Describes a campus support or emergency contact entry.
class CampusContactInfo {
  const CampusContactInfo({
    required this.label,
    required this.value,
    required this.note,
  });

  final String label;
  final String value;
  final String note;
}
