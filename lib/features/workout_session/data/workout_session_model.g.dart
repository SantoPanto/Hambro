// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_session_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetWorkoutSessionModelCollection on Isar {
  IsarCollection<WorkoutSessionModel> get workoutSessionModels =>
      this.collection();
}

const WorkoutSetModelSchema = Schema(
  name: r'WorkoutSetModel',
  id: -3704114633859064905,
  properties: {
    r'category': PropertySchema(
      id: 0,
      name: r'category',
      type: IsarType.string,
    ),
    r'exerciseId': PropertySchema(
      id: 1,
      name: r'exerciseId',
      type: IsarType.long,
    ),
    r'exerciseName': PropertySchema(
      id: 2,
      name: r'exerciseName',
      type: IsarType.string,
    ),
    r'isCompleted': PropertySchema(
      id: 3,
      name: r'isCompleted',
      type: IsarType.bool,
    ),
    r'muscleGroup': PropertySchema(
      id: 4,
      name: r'muscleGroup',
      type: IsarType.string,
    ),
    r'reps': PropertySchema(
      id: 5,
      name: r'reps',
      type: IsarType.long,
    ),
    r'rpe': PropertySchema(
      id: 6,
      name: r'rpe',
      type: IsarType.double,
    ),
    r'setNumber': PropertySchema(
      id: 7,
      name: r'setNumber',
      type: IsarType.long,
    ),
    r'weight': PropertySchema(
      id: 8,
      name: r'weight',
      type: IsarType.double,
    ),
  },
  estimateSize: _workoutSetModelEstimateSize,
  serialize: _workoutSetModelSerialize,
  deserialize: _workoutSetModelDeserialize,
  deserializeProp: _workoutSetModelDeserializeProp,
);

int _workoutSetModelEstimateSize(
  WorkoutSetModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.category.length * 3;
  bytesCount += 3 + object.exerciseName.length * 3;
  bytesCount += 3 + object.muscleGroup.length * 3;
  return bytesCount;
}

void _workoutSetModelSerialize(
  WorkoutSetModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.category);
  writer.writeLong(offsets[1], object.exerciseId);
  writer.writeString(offsets[2], object.exerciseName);
  writer.writeBool(offsets[3], object.isCompleted);
  writer.writeString(offsets[4], object.muscleGroup);
  writer.writeLong(offsets[5], object.reps);
  writer.writeDouble(offsets[6], object.rpe);
  writer.writeLong(offsets[7], object.setNumber);
  writer.writeDouble(offsets[8], object.weight);
}

WorkoutSetModel _workoutSetModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = WorkoutSetModel(
    category: reader.readString(offsets[0]),
    exerciseId: reader.readLong(offsets[1]),
    exerciseName: reader.readString(offsets[2]),
    isCompleted: reader.readBool(offsets[3]),
    muscleGroup: reader.readString(offsets[4]),
    reps: reader.readLong(offsets[5]),
    rpe: reader.readDoubleOrNull(offsets[6]),
    setNumber: reader.readLong(offsets[7]),
    weight: reader.readDouble(offsets[8]),
  );
  return object;
}

P _workoutSetModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (reader.readDoubleOrNull(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const WorkoutSessionModelSchema = CollectionSchema(
  name: r'WorkoutSessionModel',
  id: -8663853471533367136,
  properties: {
    r'durationSeconds': PropertySchema(
      id: 0,
      name: r'durationSeconds',
      type: IsarType.long,
    ),
    r'endTime': PropertySchema(
      id: 1,
      name: r'endTime',
      type: IsarType.dateTime,
    ),
    r'sets': PropertySchema(
      id: 2,
      name: r'sets',
      type: IsarType.objectList,
      target: r'WorkoutSetModel',
    ),
    r'startTime': PropertySchema(
      id: 3,
      name: r'startTime',
      type: IsarType.dateTime,
    ),
    r'title': PropertySchema(
      id: 4,
      name: r'title',
      type: IsarType.string,
    ),
    r'totalVolume': PropertySchema(
      id: 5,
      name: r'totalVolume',
      type: IsarType.double,
    ),
  },
  estimateSize: _workoutSessionModelEstimateSize,
  serialize: _workoutSessionModelSerialize,
  deserialize: _workoutSessionModelDeserialize,
  deserializeProp: _workoutSessionModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'startTime': IndexSchema(
      id: -3870335341264752872,
      name: r'startTime',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'startTime',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {
    r'WorkoutSetModel': WorkoutSetModelSchema,
  },
  getId: _workoutSessionModelGetId,
  getLinks: _workoutSessionModelGetLinks,
  attach: _workoutSessionModelAttach,
  version: '3.1.0+1',
);

int _workoutSessionModelEstimateSize(
  WorkoutSessionModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.sets.length * 3;
  final setOffsets = allOffsets[WorkoutSetModel]!;
  for (var i = 0; i < object.sets.length; i++) {
    final value = object.sets[i];
    bytesCount += _workoutSetModelEstimateSize(value, setOffsets, allOffsets);
  }
  bytesCount += 3 + object.title.length * 3;
  return bytesCount;
}

void _workoutSessionModelSerialize(
  WorkoutSessionModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.durationSeconds);
  writer.writeDateTime(offsets[1], object.endTime);
  writer.writeObjectList<WorkoutSetModel>(
    offsets[2],
    allOffsets,
    _workoutSetModelSerialize,
    object.sets,
  );
  writer.writeDateTime(offsets[3], object.startTime);
  writer.writeString(offsets[4], object.title);
  writer.writeDouble(offsets[5], object.totalVolume);
}

WorkoutSessionModel _workoutSessionModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = WorkoutSessionModel(
    id: id,
    durationSeconds: reader.readLong(offsets[0]),
    endTime: reader.readDateTimeOrNull(offsets[1]),
    sets: reader.readObjectList<WorkoutSetModel>(
          offsets[2],
          _workoutSetModelDeserialize,
          allOffsets,
          WorkoutSetModel(),
        ) ??
        [],
    startTime: reader.readDateTime(offsets[3]),
    title: reader.readString(offsets[4]),
    totalVolume: reader.readDouble(offsets[5]),
  );
  return object;
}

P _workoutSessionModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 2:
      return (reader.readObjectList<WorkoutSetModel>(
        offset,
        _workoutSetModelDeserialize,
        allOffsets,
        WorkoutSetModel(),
      )) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _workoutSessionModelGetId(WorkoutSessionModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _workoutSessionModelGetLinks(
  WorkoutSessionModel object,
) {
  return [];
}

void _workoutSessionModelAttach(
  IsarCollection<dynamic> col,
  Id id,
  WorkoutSessionModel object,
) {
  object.id = id;
}

extension WorkoutSessionModelQueryFilter
    on QueryBuilder<WorkoutSessionModel, WorkoutSessionModel, QFilterCondition> {
  QueryBuilder<WorkoutSessionModel, WorkoutSessionModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WorkoutSessionModel, WorkoutSessionModel, QAfterFilterCondition>
      startTimeLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          property: r'startTime',
          value: value,
          include: include,
        ),
      );
    });
  }

  QueryBuilder<WorkoutSessionModel, WorkoutSessionModel, QAfterFilterCondition>
      startTimeBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'startTime',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension WorkoutSessionModelQuerySortBy
    on QueryBuilder<WorkoutSessionModel, WorkoutSessionModel, QSortBy> {
  QueryBuilder<WorkoutSessionModel, WorkoutSessionModel, QAfterSortBy>
      sortByStartTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTime', Sort.desc);
    });
  }

  QueryBuilder<WorkoutSessionModel, WorkoutSessionModel, QAfterSortBy>
      sortByStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTime', Sort.asc);
    });
  }
}
