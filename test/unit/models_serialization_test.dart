import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus/models/announcement.dart';
import 'package:smart_campus/models/schedule_item.dart';
import 'package:smart_campus/models/user_profile.dart';
import 'package:smart_campus/models/weather_info.dart';

void main() {
  group('UserProfile serialization & initials', () {
    test('serializes and deserializes Firestore fields', () {
      final created = DateTime.utc(2026, 10, 1, 9, 30);
      final profile = UserProfile(
        uid: 'uid_123',
        name: 'Mostafa Karam',
        email: 'mostafa@university.edu',
        photoUrl: 'https://example.com/me.png',
        createdAt: created,
      );

      final firestoreMap = profile.toFirestoreMap();
      expect(firestoreMap['name'], 'Mostafa Karam');
      expect(firestoreMap['email'], 'mostafa@university.edu');
      expect(firestoreMap['photoUrl'], 'https://example.com/me.png');
      expect(firestoreMap['createdAt'], isA<Timestamp>());

      final roundTrip = UserProfile.fromMap('uid_123', firestoreMap);
      expect(roundTrip.uid, 'uid_123');
      expect(roundTrip.name, 'Mostafa Karam');
      expect(roundTrip.email, 'mostafa@university.edu');
      expect(roundTrip.photoUrl, 'https://example.com/me.png');
      expect(roundTrip.createdAt.toUtc(), created);
    });

    test('computes initials accurately with fallbacks', () {
      final twoWords = UserProfile(
        uid: '1',
        name: 'Mostafa Karam',
        email: 'm@u.edu',
        photoUrl: '',
        createdAt: DateTime.now(),
      );
      expect(twoWords.initials, 'MK');

      final oneWord = twoWords.copyWith(name: 'Sara');
      expect(oneWord.initials, 'S');

      final emptyName = twoWords.copyWith(name: '   ', email: 'student@u.edu');
      expect(emptyName.initials, 'S');

      final emptyBoth = twoWords.copyWith(name: '', email: '');
      expect(emptyBoth.initials, '?');
    });
  });

  group('Announcement serialization', () {
    test('serializes and deserializes RTDB format with millisecond timestamp', () {
      final ts = DateTime.fromMillisecondsSinceEpoch(1796630400000);
      final announcement = Announcement(
        id: '-abc123',
        title: 'Campus Event',
        body: 'Join us in Hall A at 2 PM.',
        timestamp: ts,
      );

      final map = announcement.toMap();
      expect(map['title'], 'Campus Event');
      expect(map['body'], 'Join us in Hall A at 2 PM.');
      expect(map['timestamp'], ts.millisecondsSinceEpoch);

      final parsed = Announcement.fromMap('-abc123', map);
      expect(parsed, announcement);
    });

    test('parses second-precision epoch timestamps safely', () {
      final parsed = Announcement.fromMap('a1', {
        'title': 'Notice',
        'body': 'Body text',
        'timestamp': 1700000000,
      });
      expect(parsed.timestamp.millisecondsSinceEpoch, 1700000000000);
    });
  });

  group('ScheduleItem serialization', () {
    test('round-trips map serialization and copyWith', () {
      const item = ScheduleItem(
        id: 'cls_1',
        courseName: 'Mobile Computing',
        day: 'Sunday',
        time: '10:00 AM',
        room: 'Lab 201',
      );
      final map = item.toMap();
      final decoded = ScheduleItem.fromMap(map);
      expect(decoded, item);

      final updated = item.copyWith(room: 'Hall 405');
      expect(updated.room, 'Hall 405');
      expect(updated.courseName, 'Mobile Computing');
    });
  });

  group('WeatherInfo Open-Meteo JSON parsing', () {
    test('parses current and daily forecast JSON', () {
      final json = <String, dynamic>{
        'current': {
          'time': '2026-12-07T11:00',
          'temperature_2m': 23.4,
          'relative_humidity_2m': 48,
          'apparent_temperature': 22.8,
          'is_day': 1,
          'precipitation': 0.0,
          'weather_code': 2,
          'wind_speed_10m': 14.5,
        },
        'daily': {
          'time': ['2026-12-07', '2026-12-08'],
          'weather_code': [2, 0],
          'temperature_2m_max': [25.0, 26.5],
          'temperature_2m_min': [14.0, 15.2],
        },
      };

      final info = WeatherInfo.fromOpenMeteoJson(json);
      expect(info.temperatureC, 23.4);
      expect(info.apparentTemperatureC, 22.8);
      expect(info.humidityPercent, 48);
      expect(info.windSpeedKmh, 14.5);
      expect(info.weatherCode, 2);
      expect(info.conditionLabel, 'Partly Cloudy');
      expect(info.forecast.length, 2);
      expect(info.forecast[1].conditionLabel, 'Clear Sky');
    });

    test('throws FormatException when current block is missing', () {
      expect(
        () => WeatherInfo.fromOpenMeteoJson(<String, dynamic>{}),
        throwsFormatException,
      );
    });
  });
}
