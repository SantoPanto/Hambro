// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'body_metric_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetBodyMetricModelCollection on Isar {
  IsarCollection<BodyMetricModel> get bodyMetricModels => this.collection();
}

const BodyMetricModelSchema = CollectionSchema(
  name: r'BodyMetricModel',
  id: -4944497039782937235,
  properties: {
    r'date': PropertySchema(
      id: 0,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'note': PropertySchema(
      id: 1,
      name: r'note',
      type: IsarType.string,
    ),
    r'weightKg': PropertySchema(
      id: 2,
      name: r'weightKg',
      type: IsarType.double,
    ),
  },
  estimateSize: _bodyMetricModelEstimateSize,
  serialize: _bodyMetricModelSerialize,
  deserialize: _bodyMetricModelDeserialize,
  deserializeProp: _bodyMetricModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'date': IndexSchema(
      id: -7552997827385218417,
      name: r'date',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'date',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},
  getId: _bodyMetricModelGetId,
  getLinks: _bodyMetricModelGetLinks,
  attach: _bodyMetricModelAttach,
  version: '3.1.0+1',
);

int _bodyMetricModelEstimateSize(
  BodyMetricModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  final note = object.note;
  if (note != null) {
    bytesCount += 3 + note.length * 3;
  }
  return bytesCount;
}

void _bodyMetricModelSerialize(
  BodyMetricModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeString(offsets[1], object.note);
  writer.writeDouble(offsets[2], object.weightKg);
}

BodyMetricModel _bodyMetricModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = BodyMetricModel(
    id: id,
    date: reader.readDateTime(offsets[0]),
    note: reader.readStringOrNull(offsets[1]),
    weightKg: reader.readDouble(offsets[2]),
  );
  return object;
}

P _bodyMetricModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _bodyMetricModelGetId(BodyMetricModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _bodyMetricModelGetLinks(BodyMetricModel object) {
  return [];
}

void _bodyMetricModelAttach(
  IsarCollection<dynamic> col,
  Id id,
  BodyMetricModel object,
) {
  object.id = id;
}

extension BodyMetricModelQuerySortBy
    on QueryBuilder<BodyMetricModel, BodyMetricModel, QSortBy> {
  QueryBuilder<BodyMetricModel, BodyMetricModel, QAfterSortBy> sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<BodyMetricModel, BodyMetricModel, QAfterSortBy>
      sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }
}
