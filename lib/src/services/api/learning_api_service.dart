import 'package:fpdart/fpdart.dart';

import '../../utils/failure.dart';
import '../../utils/typedefs.dart';
import 'academy_dto.dart';
import 'api_contract.dart';
import 'api_dto.dart';
import 'backend_api_client.dart';

class LearningApiService {
  const LearningApiService(this._client);

  final BackendApiClient _client;

  /// `GET /v1/my-levels` — ordered by the server's `sort_order`.
  ///
  /// The order is applied here rather than trusted from the payload: the
  /// screen presents the levels as a sequence, and `sort_order` is what
  /// defines it.
  FutureEither<List<LevelDto>> getMyLevels() => _client.request(
        'GET',
        ApiContract.myLevels,
        decode: (body) => sortedBySortOrder(
          apiList(body, LevelDto.fromJson),
          (level) => level.sortOrder,
        ),
      );

  FutureEither<LevelDto> getLevelDetails(String levelId) {
    if (!_validId(levelId)) return _invalidId('level');
    return _client.request(
      'GET',
      ApiContract.level(levelId),
      decode: (body) => LevelDto.fromJson(apiData(body)),
    );
  }

  /// `POST /v1/levels/{level}/start` — strictly idempotent.
  ///
  /// The backend answers `200 OK` (never `201`) and repeats the same progress
  /// for every call, so the app may call it every time a level is opened.
  FutureEither<LevelProgressDto> startLevel(String levelId) {
    if (!_validId(levelId)) return _invalidId('level');
    return _client.request(
      'POST',
      ApiContract.levelStart(levelId),
      decode: LevelProgressDto.fromJson,
    );
  }

  /// `GET /v1/levels/{level}/progress`.
  ///
  /// Resolves to `null` when the response carries `data: null`, which means
  /// the level has not been started yet. That is a valid answer, not an error.
  FutureEither<LevelProgressDto?> getLevelProgress(String levelId) {
    if (!_validId(levelId)) return _invalidId('level');
    return _client.request(
      'GET',
      ApiContract.levelProgress(levelId),
      decode: LevelProgressDto.fromEnvelope,
    );
  }

  FutureEither<ModuleDto> getModule(String moduleId) {
    if (!_validId(moduleId)) return _invalidId('module');
    return _client.request(
      'GET',
      ApiContract.module(moduleId),
      decode: (body) => ModuleDto.fromJson(apiData(body)),
    );
  }

  FutureEither<LectureSummaryDto> getLecture(String lectureId) {
    if (!_validId(lectureId)) return _invalidId('lecture');
    return _client.request(
      'GET',
      ApiContract.lectureById(lectureId),
      decode: (body) => LectureSummaryDto.fromJson(apiData(body)),
    );
  }

  FutureEither<ResourceDownloadDto> downloadResource(String resourceId) {
    if (!_validId(resourceId)) return _invalidId('resource');
    return _client.request(
      'GET',
      ApiContract.resourceDownload(resourceId),
      decode: (body) => ResourceDownloadDto.fromJson(body),
    );
  }

  static bool _validId(String value) => ApiContract.isValidResourceId(value);

  static FutureEither<T> _invalidId<T>(String resource) async => left(
        ValidationFailure('The $resource identifier is not valid.'),
      );
}
