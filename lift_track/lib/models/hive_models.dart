import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  double? bodyWeight;
  @HiveField(3)
  DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    this.bodyWeight,
    required this.createdAt,
  });
}

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      name: fields[1] as String,
      bodyWeight: fields[2] as double?,
      createdAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.bodyWeight)
      ..writeByte(3)
      ..write(obj.createdAt);
  }
}

@HiveType(typeId: 1)
class WorkoutSplitModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String userId;
  @HiveField(2)
  String name;
  @HiveField(3)
  DateTime createdAt;
  @HiveField(4)
  bool isActive;

  WorkoutSplitModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.createdAt,
    this.isActive = true,
  });
}

class WorkoutSplitModelAdapter extends TypeAdapter<WorkoutSplitModel> {
  @override
  final int typeId = 1;

  @override
  WorkoutSplitModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return WorkoutSplitModel(
      id: f[0] as String,
      userId: f[1] as String,
      name: f[2] as String,
      createdAt: f[3] as DateTime,
      isActive: f[4] as bool? ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutSplitModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.isActive);
  }
}

@HiveType(typeId: 2)
class WorkoutDayTemplateModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String splitId;
  @HiveField(2)
  String name;
  @HiveField(3)
  int orderIndex;

  WorkoutDayTemplateModel({
    required this.id,
    required this.splitId,
    required this.name,
    required this.orderIndex,
  });
}

class WorkoutDayTemplateModelAdapter
    extends TypeAdapter<WorkoutDayTemplateModel> {
  @override
  final int typeId = 2;

  @override
  WorkoutDayTemplateModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return WorkoutDayTemplateModel(
      id: f[0] as String,
      splitId: f[1] as String,
      name: f[2] as String,
      orderIndex: f[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutDayTemplateModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.splitId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.orderIndex);
  }
}

@HiveType(typeId: 3)
class ExerciseModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String muscleGroup;
  @HiveField(3)
  bool isCustom;
  @HiveField(4)
  String? notes;
  // Future: superset support
  @HiveField(5)
  String? supersetGroupId;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.muscleGroup,
    this.isCustom = false,
    this.notes,
    this.supersetGroupId,
  });
}

class ExerciseModelAdapter extends TypeAdapter<ExerciseModel> {
  @override
  final int typeId = 3;

  @override
  ExerciseModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return ExerciseModel(
      id: f[0] as String,
      name: f[1] as String,
      muscleGroup: f[2] as String,
      isCustom: f[3] as bool? ?? false,
      notes: f[4] as String?,
      supersetGroupId: f[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ExerciseModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.muscleGroup)
      ..writeByte(3)
      ..write(obj.isCustom)
      ..writeByte(4)
      ..write(obj.notes)
      ..writeByte(5)
      ..write(obj.supersetGroupId);
  }
}

@HiveType(typeId: 4)
class WorkoutDayExerciseModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String workoutDayTemplateId;
  @HiveField(2)
  String exerciseId;
  @HiveField(3)
  int orderIndex;

  WorkoutDayExerciseModel({
    required this.id,
    required this.workoutDayTemplateId,
    required this.exerciseId,
    required this.orderIndex,
  });
}

class WorkoutDayExerciseModelAdapter
    extends TypeAdapter<WorkoutDayExerciseModel> {
  @override
  final int typeId = 4;

  @override
  WorkoutDayExerciseModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return WorkoutDayExerciseModel(
      id: f[0] as String,
      workoutDayTemplateId: f[1] as String,
      exerciseId: f[2] as String,
      orderIndex: f[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutDayExerciseModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.workoutDayTemplateId)
      ..writeByte(2)
      ..write(obj.exerciseId)
      ..writeByte(3)
      ..write(obj.orderIndex);
  }
}

@HiveType(typeId: 5)
class WorkoutSessionModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String userId;
  @HiveField(2)
  String? workoutDayTemplateId;
  @HiveField(3)
  DateTime date;
  @HiveField(4)
  String? notes;
  @HiveField(5)
  int? durationMinutes;
  // Future: rest timer, deload flag
  @HiveField(6)
  bool isDeload;

  WorkoutSessionModel({
    required this.id,
    required this.userId,
    this.workoutDayTemplateId,
    required this.date,
    this.notes,
    this.durationMinutes,
    this.isDeload = false,
  });
}

class WorkoutSessionModelAdapter extends TypeAdapter<WorkoutSessionModel> {
  @override
  final int typeId = 5;

  @override
  WorkoutSessionModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return WorkoutSessionModel(
      id: f[0] as String,
      userId: f[1] as String,
      workoutDayTemplateId: f[2] as String?,
      date: f[3] as DateTime,
      notes: f[4] as String?,
      durationMinutes: f[5] as int?,
      isDeload: f[6] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutSessionModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.workoutDayTemplateId)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.notes)
      ..writeByte(5)
      ..write(obj.durationMinutes)
      ..writeByte(6)
      ..write(obj.isDeload);
  }
}

@HiveType(typeId: 6)
class ExerciseEntryModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String workoutSessionId;
  @HiveField(2)
  String exerciseId;
  @HiveField(3)
  int orderIndex;
  // Future: superset partner
  @HiveField(4)
  String? supersetPartnerId;

  ExerciseEntryModel({
    required this.id,
    required this.workoutSessionId,
    required this.exerciseId,
    required this.orderIndex,
    this.supersetPartnerId,
  });
}

class ExerciseEntryModelAdapter extends TypeAdapter<ExerciseEntryModel> {
  @override
  final int typeId = 6;

  @override
  ExerciseEntryModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return ExerciseEntryModel(
      id: f[0] as String,
      workoutSessionId: f[1] as String,
      exerciseId: f[2] as String,
      orderIndex: f[3] as int,
      supersetPartnerId: f[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ExerciseEntryModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.workoutSessionId)
      ..writeByte(2)
      ..write(obj.exerciseId)
      ..writeByte(3)
      ..write(obj.orderIndex)
      ..writeByte(4)
      ..write(obj.supersetPartnerId);
  }
}

@HiveType(typeId: 7)
class SetEntryModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String exerciseEntryId;
  @HiveField(2)
  double weight;
  @HiveField(3)
  int reps;
  @HiveField(4)
  bool isDropSet;
  @HiveField(5)
  double? rpe;
  @HiveField(6)
  DateTime createdAt;

  SetEntryModel({
    required this.id,
    required this.exerciseEntryId,
    required this.weight,
    required this.reps,
    this.isDropSet = false,
    this.rpe,
    required this.createdAt,
  });

  double get volume => weight * reps;

  /// Epley formula: 1RM = weight × (1 + reps/30)
  double get estimated1RM => reps == 1 ? weight : weight * (1 + reps / 30);
}

class SetEntryModelAdapter extends TypeAdapter<SetEntryModel> {
  @override
  final int typeId = 7;

  @override
  SetEntryModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return SetEntryModel(
      id: f[0] as String,
      exerciseEntryId: f[1] as String,
      weight: (f[2] as num).toDouble(),
      reps: f[3] as int,
      isDropSet: f[4] as bool? ?? false,
      rpe: (f[5] as num?)?.toDouble(),
      createdAt: f[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SetEntryModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.exerciseEntryId)
      ..writeByte(2)
      ..write(obj.weight)
      ..writeByte(3)
      ..write(obj.reps)
      ..writeByte(4)
      ..write(obj.isDropSet)
      ..writeByte(5)
      ..write(obj.rpe)
      ..writeByte(6)
      ..write(obj.createdAt);
  }
}

@HiveType(typeId: 8)
class BodyWeightEntryModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String userId;
  @HiveField(2)
  double weight;
  @HiveField(3)
  DateTime date;
  @HiveField(4)
  String? notes;

  BodyWeightEntryModel({
    required this.id,
    required this.userId,
    required this.weight,
    required this.date,
    this.notes,
  });
}

class BodyWeightEntryModelAdapter extends TypeAdapter<BodyWeightEntryModel> {
  @override
  final int typeId = 8;

  @override
  BodyWeightEntryModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return BodyWeightEntryModel(
      id: f[0] as String,
      userId: f[1] as String,
      weight: (f[2] as num).toDouble(),
      date: f[3] as DateTime,
      notes: f[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, BodyWeightEntryModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.weight)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.notes);
  }
}
