import 'package:cources/src/features/dental/domain/repositories/academy_repositories.dart';
import 'package:cources/src/features/dental/presentation/bloc/lecture_details_cubit.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/utils/async_state.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

/// Serves one lecture and one scripted download answer.
class _FakeCatalog implements LearningCatalogRepository {
  _FakeCatalog({required this.lectureDto, this.download, this.failure});

  final LectureSummaryDto lectureDto;
  final ResourceDownloadDto? download;
  final Failure? failure;

  int downloadCalls = 0;

  @override
  FutureEither<LectureSummaryDto> lecture(String lectureId) async =>
      right(lectureDto);

  @override
  FutureEither<ResourceDownloadDto> resourceDownload(String resourceId) async {
    downloadCalls++;
    final current = failure;
    if (current != null) return left(current);
    return right(download!);
  }

  @override
  FutureEither<List<LevelDto>> myLearning() async => right(const []);
  @override
  FutureEither<ModuleDto> module(String moduleId) async =>
      left(const NotFoundFailure('not used'));
  @override
  FutureEither<LevelDto> level(String levelId) async =>
      left(const NotFoundFailure('not used'));
  @override
  FutureEither<LevelProgressDto> startLevel(String levelId) async =>
      left(const NotFoundFailure('not used'));
  @override
  FutureEither<LevelProgressDto?> levelProgress(String levelId) async =>
      right(null);
}

LectureSummaryDto _lecture({List<LectureResourceDto> resources = const []}) =>
    LectureSummaryDto(
      id: 'lec_1',
      title: 'Oral anatomy',
      locked: false,
      lockReason: LockReason.none,
      completed: false,
      resources: resources,
    );

void main() {
  group('lecture resources parsing', () {
    test('reads the resources list from the lecture payload', () {
      final dto = LectureSummaryDto.fromJson(const {
        'id': '7',
        'title': 'Oral anatomy',
        'resources': [
          {
            'id': '21',
            'title': 'Slides.pdf',
            'mime_type': 'application/pdf',
            'size_bytes': 2048,
          },
        ],
      });

      expect(dto.resources, hasLength(1));
      expect(dto.resources.single.id, '21');
      expect(dto.resources.single.isPdf, isTrue);
      expect(dto.resources.single.sizeBytes, 2048);
    });

    test('a lecture with no resources key parses to an empty list', () {
      final dto = LectureSummaryDto.fromJson(const {
        'id': '7',
        'title': 'Oral anatomy',
      });

      // Absent is normal on a list payload; it must not be an error.
      expect(dto.resources, isEmpty);
    });
  });

  group('opening a resource', () {
    test('returns the signed URL the server handed back', () async {
      final repository = _FakeCatalog(
        lectureDto: _lecture(),
        download: ResourceDownloadDto(
          url: Uri.parse('https://files.example.com/signed/21'),
          fileName: 'Slides.pdf',
        ),
      );
      final cubit = LectureDetailsCubit(repository);
      addTearDown(cubit.close);

      final url = await cubit.openResource('21');

      expect(url.toString(), 'https://files.example.com/signed/21');
      expect(cubit.state.openingResourceId, isNull);
      expect(cubit.state.resourceFailure, isNull);
    });

    test('a refusal surfaces the failure instead of a null URL in silence',
        () async {
      final repository = _FakeCatalog(
        lectureDto: _lecture(),
        failure: const ForbiddenFailure('This file is not yours.'),
      );
      final cubit = LectureDetailsCubit(repository);
      addTearDown(cubit.close);

      final url = await cubit.openResource('21');

      expect(url, isNull);
      expect(cubit.state.resourceFailure, isA<ForbiddenFailure>());
      expect(cubit.state.openingResourceId, isNull);
    });

    test('a second tap while one is in flight is ignored', () async {
      final repository = _FakeCatalog(
        lectureDto: _lecture(),
        download: ResourceDownloadDto(url: Uri.parse('https://x.test/a')),
      );
      final cubit = LectureDetailsCubit(repository);
      addTearDown(cubit.close);

      final first = cubit.openResource('21');
      final second = await cubit.openResource('21');
      await first;

      // One signed URL per tap: a double tap must not burn a second link.
      expect(second, isNull);
      expect(repository.downloadCalls, 1);
    });

    test('loading the lecture exposes its resources to the screen', () async {
      final repository = _FakeCatalog(
        lectureDto: _lecture(resources: const [
          LectureResourceDto(id: '21', title: 'Slides.pdf'),
        ]),
      );
      final cubit = LectureDetailsCubit(repository);
      addTearDown(cubit.close);

      await cubit.load('lec_1');

      expect(cubit.state.lecture, isA<RequestSuccess<LectureSummaryDto>>());
      expect(
        (cubit.state.lecture as RequestSuccess<LectureSummaryDto>)
            .data
            .resources,
        hasLength(1),
      );
    });
  });
}
