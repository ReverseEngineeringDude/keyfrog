// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'keystroke_event.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetKeystrokeEventCollection on Isar {
  IsarCollection<KeystrokeEvent> get keystrokeEvents => this.collection();
}

const KeystrokeEventSchema = CollectionSchema(
  name: r'KeystrokeEvent',
  id: -1102424215390221869,
  properties: {
    r'actualKey': PropertySchema(
      id: 0,
      name: r'actualKey',
      type: IsarType.string,
    ),
    r'expectedKey': PropertySchema(
      id: 1,
      name: r'expectedKey',
      type: IsarType.string,
    ),
    r'isCapital': PropertySchema(
      id: 2,
      name: r'isCapital',
      type: IsarType.bool,
    ),
    r'isCorrect': PropertySchema(
      id: 3,
      name: r'isCorrect',
      type: IsarType.bool,
    ),
    r'reactionTimeMs': PropertySchema(
      id: 4,
      name: r'reactionTimeMs',
      type: IsarType.long,
    ),
    r'requiresShift': PropertySchema(
      id: 5,
      name: r'requiresShift',
      type: IsarType.bool,
    ),
    r'sessionId': PropertySchema(
      id: 6,
      name: r'sessionId',
      type: IsarType.string,
    ),
    r'timestamp': PropertySchema(
      id: 7,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _keystrokeEventEstimateSize,
  serialize: _keystrokeEventSerialize,
  deserialize: _keystrokeEventDeserialize,
  deserializeProp: _keystrokeEventDeserializeProp,
  idName: r'id',
  indexes: {
    r'sessionId': IndexSchema(
      id: 6949518585047923839,
      name: r'sessionId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'sessionId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'isCapital': IndexSchema(
      id: 4170239007693927399,
      name: r'isCapital',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'isCapital',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'requiresShift': IndexSchema(
      id: -2666881223783109584,
      name: r'requiresShift',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'requiresShift',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _keystrokeEventGetId,
  getLinks: _keystrokeEventGetLinks,
  attach: _keystrokeEventAttach,
  version: '3.1.0+1',
);

int _keystrokeEventEstimateSize(
  KeystrokeEvent object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.actualKey.length * 3;
  bytesCount += 3 + object.expectedKey.length * 3;
  bytesCount += 3 + object.sessionId.length * 3;
  return bytesCount;
}

void _keystrokeEventSerialize(
  KeystrokeEvent object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.actualKey);
  writer.writeString(offsets[1], object.expectedKey);
  writer.writeBool(offsets[2], object.isCapital);
  writer.writeBool(offsets[3], object.isCorrect);
  writer.writeLong(offsets[4], object.reactionTimeMs);
  writer.writeBool(offsets[5], object.requiresShift);
  writer.writeString(offsets[6], object.sessionId);
  writer.writeDateTime(offsets[7], object.timestamp);
}

KeystrokeEvent _keystrokeEventDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = KeystrokeEvent();
  object.actualKey = reader.readString(offsets[0]);
  object.expectedKey = reader.readString(offsets[1]);
  object.id = id;
  object.isCapital = reader.readBool(offsets[2]);
  object.isCorrect = reader.readBool(offsets[3]);
  object.reactionTimeMs = reader.readLong(offsets[4]);
  object.requiresShift = reader.readBool(offsets[5]);
  object.sessionId = reader.readString(offsets[6]);
  object.timestamp = reader.readDateTime(offsets[7]);
  return object;
}

P _keystrokeEventDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readBool(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _keystrokeEventGetId(KeystrokeEvent object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _keystrokeEventGetLinks(KeystrokeEvent object) {
  return [];
}

void _keystrokeEventAttach(
    IsarCollection<dynamic> col, Id id, KeystrokeEvent object) {
  object.id = id;
}

extension KeystrokeEventQueryWhereSort
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QWhere> {
  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhere> anyIsCapital() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'isCapital'),
      );
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhere> anyRequiresShift() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'requiresShift'),
      );
    });
  }
}

extension KeystrokeEventQueryWhere
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QWhereClause> {
  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause>
      sessionIdEqualTo(String sessionId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sessionId',
        value: [sessionId],
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause>
      sessionIdNotEqualTo(String sessionId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [],
              upper: [sessionId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [sessionId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [sessionId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [],
              upper: [sessionId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause>
      isCapitalEqualTo(bool isCapital) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'isCapital',
        value: [isCapital],
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause>
      isCapitalNotEqualTo(bool isCapital) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'isCapital',
              lower: [],
              upper: [isCapital],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'isCapital',
              lower: [isCapital],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'isCapital',
              lower: [isCapital],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'isCapital',
              lower: [],
              upper: [isCapital],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause>
      requiresShiftEqualTo(bool requiresShift) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'requiresShift',
        value: [requiresShift],
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterWhereClause>
      requiresShiftNotEqualTo(bool requiresShift) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'requiresShift',
              lower: [],
              upper: [requiresShift],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'requiresShift',
              lower: [requiresShift],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'requiresShift',
              lower: [requiresShift],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'requiresShift',
              lower: [],
              upper: [requiresShift],
              includeUpper: false,
            ));
      }
    });
  }
}

extension KeystrokeEventQueryFilter
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QFilterCondition> {
  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'actualKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'actualKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'actualKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'actualKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'actualKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'actualKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'actualKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actualKey',
        value: '',
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      actualKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'actualKey',
        value: '',
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'expectedKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'expectedKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'expectedKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'expectedKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'expectedKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'expectedKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'expectedKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'expectedKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'expectedKey',
        value: '',
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      expectedKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'expectedKey',
        value: '',
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      isCapitalEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isCapital',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      isCorrectEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isCorrect',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      reactionTimeMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'reactionTimeMs',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      reactionTimeMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'reactionTimeMs',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      reactionTimeMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'reactionTimeMs',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      reactionTimeMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'reactionTimeMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      requiresShiftEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'requiresShift',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sessionId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sessionId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      sessionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension KeystrokeEventQueryObject
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QFilterCondition> {}

extension KeystrokeEventQueryLinks
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QFilterCondition> {}

extension KeystrokeEventQuerySortBy
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QSortBy> {
  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> sortByActualKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualKey', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByActualKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualKey', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByExpectedKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedKey', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByExpectedKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedKey', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> sortByIsCapital() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCapital', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByIsCapitalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCapital', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> sortByIsCorrect() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCorrect', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByIsCorrectDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCorrect', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByReactionTimeMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reactionTimeMs', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByReactionTimeMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reactionTimeMs', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByRequiresShift() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiresShift', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByRequiresShiftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiresShift', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> sortBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension KeystrokeEventQuerySortThenBy
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QSortThenBy> {
  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> thenByActualKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualKey', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByActualKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualKey', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByExpectedKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedKey', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByExpectedKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedKey', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> thenByIsCapital() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCapital', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByIsCapitalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCapital', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> thenByIsCorrect() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCorrect', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByIsCorrectDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCorrect', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByReactionTimeMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reactionTimeMs', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByReactionTimeMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reactionTimeMs', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByRequiresShift() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiresShift', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByRequiresShiftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiresShift', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> thenBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy> thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension KeystrokeEventQueryWhereDistinct
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct> {
  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct> distinctByActualKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actualKey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct> distinctByExpectedKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'expectedKey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct>
      distinctByIsCapital() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isCapital');
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct>
      distinctByIsCorrect() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isCorrect');
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct>
      distinctByReactionTimeMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reactionTimeMs');
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct>
      distinctByRequiresShift() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'requiresShift');
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct> distinctBySessionId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sessionId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<KeystrokeEvent, KeystrokeEvent, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension KeystrokeEventQueryProperty
    on QueryBuilder<KeystrokeEvent, KeystrokeEvent, QQueryProperty> {
  QueryBuilder<KeystrokeEvent, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<KeystrokeEvent, String, QQueryOperations> actualKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actualKey');
    });
  }

  QueryBuilder<KeystrokeEvent, String, QQueryOperations> expectedKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'expectedKey');
    });
  }

  QueryBuilder<KeystrokeEvent, bool, QQueryOperations> isCapitalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isCapital');
    });
  }

  QueryBuilder<KeystrokeEvent, bool, QQueryOperations> isCorrectProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isCorrect');
    });
  }

  QueryBuilder<KeystrokeEvent, int, QQueryOperations> reactionTimeMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reactionTimeMs');
    });
  }

  QueryBuilder<KeystrokeEvent, bool, QQueryOperations> requiresShiftProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'requiresShift');
    });
  }

  QueryBuilder<KeystrokeEvent, String, QQueryOperations> sessionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sessionId');
    });
  }

  QueryBuilder<KeystrokeEvent, DateTime, QQueryOperations> timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}
