// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetRoutineModelCollection on Isar {
  IsarCollection<RoutineModel> get routineModels => this.collection();
}

const RoutineModelSchema = CollectionSchema(
  name: r'RoutineModel',
  id: -1626869750065799181,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'description': PropertySchema(
      id: 1,
      name: r'description',
      type: IsarType.string,
    ),
    r'exerciseConfigsJson': PropertySchema(
      id: 2,
      name: r'exerciseConfigsJson',
      type: IsarType.string,
    ),
    r'exerciseIds': PropertySchema(
      id: 3,
      name: r'exerciseIds',
      type: IsarType.longList,
    ),
    r'exerciseNames': PropertySchema(
      id: 4,
      name: r'exerciseNames',
      type: IsarType.stringList,
    ),
    r'name': PropertySchema(
      id: 5,
      name: r'name',
      type: IsarType.string,
    ),
    r'restDurationSeconds': PropertySchema(
      id: 6,
      name: r'restDurationSeconds',
      type: IsarType.long,
    ),
  },
  estimateSize: _routineModelEstimateSize,
  serialize: _routineModelSerialize,
  deserialize: _routineModelDeserialize,
  deserializeProp: _routineModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'name': IndexSchema(
      id: 879695947855722453,
      name: r'name',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'name',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},
  getId: _routineModelGetId,
  getLinks: _routineModelGetLinks,
  attach: _routineModelAttach,
  version: '3.1.0+1',
);

int _routineModelEstimateSize(
  RoutineModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.description.length * 3;
  bytesCount += 3 + object.exerciseConfigsJson.length * 3;
  bytesCount += 3 + object.exerciseIds.length * 8;
  bytesCount += 3 + object.exerciseNames.length * 3;
  for (var i = 0; i < object.exerciseNames.length; i++) {
    bytesCount += object.exerciseNames[i].length * 3;
  }
  bytesCount += 3 + object.name.length * 3;
  return bytesCount;
}

void _routineModelSerialize(
  RoutineModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeString(offsets[1], object.description);
  writer.writeString(offsets[2], object.exerciseConfigsJson);
  writer.writeLongList(offsets[3], object.exerciseIds);
  writer.writeStringList(offsets[4], object.exerciseNames);
  writer.writeString(offsets[5], object.name);
  writer.writeLong(offsets[6], object.restDurationSeconds);
}

RoutineModel _routineModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final rawRest = reader.readLongOrNull(offsets[6]);
  final object = RoutineModel(
    id: id,
    createdAt: reader.readDateTime(offsets[0]),
    description: reader.readString(offsets[1]),
    exerciseConfigsJson: reader.readString(offsets[2]),
    exerciseIds: reader.readLongList(offsets[3]) ?? const [],
    exerciseNames: reader.readStringList(offsets[4]) ?? const [],
    name: reader.readString(offsets[5]),
    restDurationSeconds: (rawRest != null && rawRest > 0)
        ? rawRest
        : RoutineModel.defaultRestDurationSeconds,
  );
  return object;
}

P _routineModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readLongList(offset) ?? const <int>[]) as P;
    case 4:
      return (reader.readStringList(offset) ?? const <String>[]) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readLongOrNull(offset) ??
          RoutineModel.defaultRestDurationSeconds) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _routineModelGetId(RoutineModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _routineModelGetLinks(RoutineModel object) {
  return [];
}

void _routineModelAttach(
  IsarCollection<dynamic> col,
  Id id,
  RoutineModel object,
) {
  object.id = id;
}

extension RoutineModelQuerySortBy
    on QueryBuilder<RoutineModel, RoutineModel, QSortBy> {
  QueryBuilder<RoutineModel, RoutineModel, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }
}
