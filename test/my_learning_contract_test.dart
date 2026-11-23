import 'dart:convert';

import 'package:cources/src/features/dental/presentation/screens/my_learning_screen.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/api/api_dto.dart';
import 'package:cources/src/utils/async_state.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';

/// The exact `GET /v1/my-levels` body the backend returns, verbatim.
///
/// Every field the contract names is asserted against it, so a renamed or
/// dropped key fails here rather than silently rendering a placeholder.
const _myLevelsResponse = '''
{
  "message": "Levels retrieved successfully.",
  "data": [
    {
      "id": 1,
      "program_id": 1,
      "title": "Backend Development",
      "slug": "backend-development",
      "sort_order": 1,
      "program": { "id": 1, "title": "Software Engineering" },
      "modules": [
        { "id": 1, "title": "Laravel Fundamentals", "sort_order": 1, "lectures_count": 5 },
        { "id": 2, "title": "Laravel APIs", "sort_order": 2, "lectures_count": 3 }
      ]
    },
    {
      "id": 2,
      "program_id": 1,
      "title": "Advanced Backend Development",
      "slug": "advanced-backend-development",
      "sort_order": 2,
      "program": { "id": 1, "title": "Software Engineering" },
      "modules": [
        { "id": 3, "title": "Queues and Background Jobs", "sort_order": 1, "lectures_count": 4 }
      ]
    }
  ]
}
''';

List<LevelDto> _parse(String body) =>
    apiList(jsonDecode(body), LevelDto.fromJson);

void main() {
  group('GET /v1/my-levels maps every field in the contract', () {
    late List<LevelDto> levels;

    setUp(() => levels = _parse(_myLevelsResponse));

    test('parses both levels', () => expect(levels, hasLength(2)));

    test('level scalars, including the integer ids the API sends', () {
      final level = levels.first;
      expect(level.id, '1');
      expect(level.programId, '1');
      expect(level.title, 'Backend Development');
      expect(level.slug, 'backend-development');
      expect(level.sortOrder, 1);
    });

    test('the embedded program', () {
      expect(levels.first.program?.id, '1');
      expect(levels.first.program?.title, 'Software Engineering');
    });

    test('module scalars and lectures_count', () {
      final modules = levels.first.modules;
      expect(modules, hasLength(2));

      expect(modules[0].id, '1');
      expect(modules[0].title, 'Laravel Fundamentals');
      expect(modules[0].sortOrder, 1);
      expect(modules[0].lecturesCount, 5);

      expect(modules[1].id, '2');
      expect(modules[1].title, 'Laravel APIs');
      expect(modules[1].sortOrder, 2);
      expect(modules[1].lecturesCount, 3);

      expect(levels[1].modules.single.lecturesCount, 4);
    });

    test('a payload with no lectures array yields an empty lecture list', () {
      // The level tree carries counts only; the lectures come from
      // `GET /v1/modules/{module}`.
      expect(levels.first.modules.first.lectures, isEmpty);
    });

    test('the API serves no completion, so the pair stays zero', () {
      // This is why the card shows `lectures_count`, not `completed/total`.
      final module = levels.first.modules.first;
      expect(module.completedLectures, 0);
      expect(module.totalLectures, 0);
      expect(module.lecturesCount, 5);
    });
  });

  group('sort_order ordering', () {
    test('modules are ordered by sort_order, not payload order', () {
      final level = LevelDto.fromJson({
        'id': 1,
        'title': 'Level',
        'modules': [
          {'id': 9, 'title': 'Third', 'sort_order': 3},
          {'id': 7, 'title': 'First', 'sort_order': 1},
          {'id': 8, 'title': 'Second', 'sort_order': 2},
        ],
      });

      expect(
        level.modules.map((module) => module.title),
        ['First', 'Second', 'Third'],
      );
    });

    test('ties keep the payload order', () {
      final level = LevelDto.fromJson({
        'id': 1,
        'title': 'Level',
        'modules': [
          {'id': 1, 'title': 'A', 'sort_order': 1},
          {'id': 2, 'title': 'B', 'sort_order': 1},
          {'id': 3, 'title': 'C', 'sort_order': 1},
        ],
      });

      expect(level.modules.map((module) => module.title), ['A', 'B', 'C']);
    });

    test('sortedBySortOrder orders levels the same way', () {
      final unordered = _parse(_myLevelsResponse).reversed.toList();
      final ordered = sortedBySortOrder(unordered, (level) => level.sortOrder);

      expect(ordered.map((level) => level.sortOrder), [1, 2]);
      expect(ordered.first.title, 'Backend Development');
    });
  });

  group('tolerance', () {
    test('accepts `number` as the older spelling of sort_order', () {
      final level = LevelDto.fromJson({
        'id': 'lvl_1',
        'number': 4,
        'title': 'Legacy',
      });
      expect(level.sortOrder, 4);
    });

    test('a level without sort_order or number defaults to 1', () {
      final level = LevelDto.fromJson({'id': 'lvl_1', 'title': 'Bare'});
      expect(level.sortOrder, 1);
    });

    test('an absent program is null, not a crash', () {
      final level = LevelDto.fromJson({'id': 'lvl_1', 'title': 'Bare'});
      expect(level.program, isNull);
      expect(level.programId, isNull);
      expect(level.slug, isNull);
    });

    test('a program missing its title is a ServerFailure', () {
      expect(
        () => LevelDto.fromJson({
          'id': 1,
          'title': 'Level',
          'program': {'id': 1},
        }),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('a module fetched on its own counts its embedded lectures', () {
      // `GET /v1/modules/{module}` returns the lectures but may omit the
      // count; the list length then stands in for it.
      final module = ModuleDto.fromJson({
        'id': 2,
        'title': 'Module Two',
        'lectures': [
          {'id': 1, 'title': 'One'},
          {'id': 2, 'title': 'Two'},
        ],
      });
      expect(module.lecturesCount, 2);
      expect(module.sortOrder, 0);
    });

    test('an explicit lectures_count wins over the embedded list', () {
      final module = ModuleDto.fromJson({
        'id': 2,
        'title': 'Module Two',
        'lectures_count': 9,
        'lectures': [
          {'id': 1, 'title': 'One'}
        ],
      });
      expect(module.lecturesCount, 9);
    });
  });

  group('header title', () {
    test('is data[0].program.title', () {
      final state = RequestSuccess(_parse(_myLevelsResponse));
      expect(programTitleOf(state), 'Software Engineering');
    });

    test('falls back while loading, on failure and before any load', () {
      expect(programTitleOf(const RequestInitial<List<LevelDto>>()), isNull);
      expect(programTitleOf(const RequestLoading<List<LevelDto>>()), isNull);
      expect(
        programTitleOf(
          const RequestFailure<List<LevelDto>>(ServerFailure('boom')),
        ),
        isNull,
      );
    });

    test('falls back on an empty list', () {
      expect(programTitleOf(const RequestSuccess(<LevelDto>[])), isNull);
    });

    test('falls back when the program is absent or its title is blank', () {
      final noProgram = _parse('{"data":[{"id":1,"title":"L"}]}');
      expect(programTitleOf(RequestSuccess(noProgram)), isNull);

      final blank = _parse(
        '{"data":[{"id":1,"title":"L","program":{"id":1,"title":"   "}}]}',
      );
      expect(programTitleOf(RequestSuccess(blank)), isNull);
    });

    test('takes the first level only, ignoring later programs', () {
      final levels = _parse('''
        {"data":[
          {"id":1,"title":"A","sort_order":1,
           "program":{"id":1,"title":"Chosen"}},
          {"id":2,"title":"B","sort_order":2,
           "program":{"id":2,"title":"Ignored"}}
        ]}
      ''');
      expect(programTitleOf(RequestSuccess(levels)), 'Chosen');
    });
  });
}
