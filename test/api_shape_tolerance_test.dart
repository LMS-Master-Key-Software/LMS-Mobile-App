import 'package:cources/src/features/auth/data/repositories/account_state_repository.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/api/auth_dto.dart';
import 'package:flutter_test/flutter_test.dart';

/// The published OpenAPI document carries no response schemas — every payload
/// is an empty placeholder — while declaring every path id as `integer`.
/// These tests pin the shapes the client must survive.
void main() {
  group('ids arrive as numbers, not strings', () {
    test('a level tree with integer ids parses', () {
      final level = LevelDto.fromJson(const {
        'id': 1,
        'number': 1,
        'title': 'Level 1',
        'modules': [
          {
            'id': 10,
            'title': 'Foundations',
            'lectures': [
              {'id': 100, 'title': 'Anatomy'},
            ],
          },
        ],
      });

      // Ids are kept as their digits so routes and comparisons keep working.
      expect(level.id, '1');
      expect(level.modules.single.id, '10');
      expect(level.modules.single.lectures.single.id, '100');
    });

    test('a lecture with integer ids and integer resources parses', () {
      final lecture = LectureSummaryDto.fromJson(const {
        'id': 100,
        'title': 'Anatomy',
        'resources': [
          {'id': 7, 'title': 'Slides.pdf'},
        ],
      });

      expect(lecture.id, '100');
      expect(lecture.resources.single.id, '7');
    });
  });

  group('flags arrive as tinyints', () {
    test('locked: 1 locks the lecture', () {
      final lecture = LectureSummaryDto.fromJson(const {
        'id': 1,
        'title': 'Anatomy',
        'locked': 1,
      });

      // A silent fallback here would show locked content as open.
      expect(lecture.locked, isTrue);
    });

    test('locked: 0 leaves it open', () {
      final lecture = LectureSummaryDto.fromJson(const {
        'id': 1,
        'title': 'Anatomy',
        'locked': 0,
      });

      expect(lecture.locked, isFalse);
    });

    test('an absent flag still falls back', () {
      final lecture = LectureSummaryDto.fromJson(const {
        'id': 1,
        'title': 'Anatomy',
      });

      expect(lecture.locked, isFalse);
      expect(lecture.hasVideo, isTrue);
    });
  });

  group('GET /v1/me reports account status', () {
    AccountFlags parse(String status) => AccountFlags.fromJson({
          'data': {
            'id': 1,
            'name': 'Candidate',
            'email': 'c@example.com',
            'phone': null,
            'status': status,
            'password_changed_at': '2026-11-01T10:00:00Z',
          }
        });

    test('an active account is readable and not newly registered', () {
      final flags = parse('active');
      expect(flags.status, AccountStatus.active);
      expect(flags.isNewlyRegistered, isFalse);
    });

    test('a suspended account is recognised', () {
      expect(parse('suspended').status, AccountStatus.suspended);
    });

    test('a never-changed password still drives the first-login gate', () {
      final flags = AccountFlags.fromJson(const {
        'data': {
          'id': 1,
          'name': 'Candidate',
          'email': 'c@example.com',
          'phone': null,
          'status': 'pending',
          'password_changed_at': null,
        }
      });

      expect(flags.isNewlyRegistered, isTrue);
      expect(flags.status, AccountStatus.pending);
    });
  });
}
