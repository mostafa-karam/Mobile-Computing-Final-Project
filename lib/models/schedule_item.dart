import 'package:hive/hive.dart';

/// Represents a locally persisted class session stored in Hive for offline use.
class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.courseName,
    required this.day,
    required this.time,
    required this.room,
  });

  final String id;
  final String courseName;
  final String day;
  final String time;
  final String room;

  ScheduleItem copyWith({
    String? id,
    String? courseName,
    String? day,
    String? time,
    String? room,
  }) {
    return ScheduleItem(
      id: id ?? this.id,
      courseName: courseName ?? this.courseName,
      day: day ?? this.day,
      time: time ?? this.time,
      room: room ?? this.room,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseName': courseName,
      'day': day,
      'time': time,
      'room': room,
    };
  }

  factory ScheduleItem.fromMap(Map<String, dynamic> map) {
    return ScheduleItem(
      id: (map['id'] as String?) ?? '',
      courseName: (map['courseName'] as String?) ?? '',
      day: (map['day'] as String?) ?? '',
      time: (map['time'] as String?) ?? '',
      room: (map['room'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScheduleItem &&
        other.id == id &&
        other.courseName == courseName &&
        other.day == day &&
        other.time == time &&
        other.room == room;
  }

  @override
  int get hashCode => Object.hash(id, courseName, day, time, room);
}

/// Manual Hive [TypeAdapter] for [ScheduleItem] so offline storage requires no
/// code-generation step and remains fully deterministic.
class ScheduleItemAdapter extends TypeAdapter<ScheduleItem> {
  @override
  final int typeId = 0;

  @override
  ScheduleItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScheduleItem(
      id: fields[0] as String,
      courseName: fields[1] as String,
      day: fields[2] as String,
      time: fields[3] as String,
      room: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ScheduleItem obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.courseName)
      ..writeByte(2)
      ..write(obj.day)
      ..writeByte(3)
      ..write(obj.time)
      ..writeByte(4)
      ..write(obj.room);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduleItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
