import 'dart:convert';
import 'dart:typed_data';

import 'package:cources/src/features/profile/data/repositories/api_profile_repository.dart';
import 'package:cources/src/features/profile/domain/repositories/profile_repository.dart';
import 'package:cources/src/features/profile/presentation/bloc/candidate_profile_cubit.dart';
import 'package:cources/src/services/api/auth_dto.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/utils/async_state.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';

/// The exact `GET /api/v1/me` body the backend returns, verbatim.
const _meResponse = '''
{
  "message": "Profile retrieved successfully.",
  "data": {
    "id": 1,
    "name": "Sara Ali",
    "email": "candidate@example.com",
    "phone": "01000000000",
    "status": "active",
    "password_changed_at": "2026-11-23T18:04:00.000000Z",
    "candidate_profile": {
      "id": 4,
      "address": "8 Tahrir Square",
      "city": "Giza",
      "country": "Egypt"
    }
  }
}
''';

/// Captures what the client actually puts on the wire.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);

  final (int, String) Function(RequestOptions options) respond;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

BackendApiClient _client(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api'))
    ..httpClientAdapter = adapter;
  // The client fails closed unless the runtime is a configured https origin.
  return BackendApiClient(
    dio: dio,
    runtime: ApiRuntime(
      mode: ApiRuntimeMode.real,
      baseUrl: dio.options.baseUrl,
    ),
  );
}

void main() {
  group('GET /v1/me maps every returned field', () {
    late UserDto user;

    setUp(() => user = UserDto.fromJson(jsonDecode(_meResponse)));

    test('top-level scalars, with the integer id the API sends', () {
      expect(user.id, '1');
      expect(user.name, 'Sara Ali');
      expect(user.email, 'candidate@example.com');
      expect(user.phone, '01000000000');
      expect(user.status, 'active');
    });

    test('status is also exposed as the parsed enum', () {
      expect(user.accountStatus, AccountStatus.active);
    });

    test('password_changed_at parses and marks the gate as satisfied', () {
      expect(user.passwordChangedAt, isNotNull);
      expect(user.passwordChangedAt!.toUtc().year, 2026);
      expect(user.passwordChangedAt!.toUtc().month, 11);
      expect(user.hasChangedInitialPassword, isTrue);
    });

    test('the nested candidate_profile', () {
      final location = user.candidateProfile;
      expect(location, isNotNull);
      expect(location!.id, '4');
      expect(location.address, '8 Tahrir Square');
      expect(location.city, 'Giza');
      expect(location.country, 'Egypt');
      expect(location.isEmpty, isFalse);
    });

    test('an absent candidate_profile is null, not a crash', () {
      final bare = UserDto.fromJson({
        'data': {
          'id': 1,
          'name': 'Sara',
          'email': 'a@b.test',
          'status': 'active',
          'password_changed_at': null,
        }
      });
      expect(bare.candidateProfile, isNull);
      expect(bare.phone, isNull);
      expect(bare.hasChangedInitialPassword, isFalse);
    });

    test('a candidate_profile with every field null reads as empty', () {
      final user = UserDto.fromJson({
        'data': {
          'id': 1,
          'name': 'Sara',
          'email': 'a@b.test',
          'status': 'active',
          'candidate_profile': {
            'id': 4,
            'address': null,
            'city': null,
            'country': null,
          },
        }
      });
      expect(user.candidateProfile!.isEmpty, isTrue);
    });
  });

  group('PATCH /v1/me body', () {
    test('omits an unchanged field entirely', () {
      const request = UpdateProfileLocationRequest(
        city: PatchField.set('Alexandria'),
      );
      expect(request.toJson(), {'city': 'Alexandria'});
      expect(request.toJson().containsKey('address'), isFalse);
      expect(request.toJson().containsKey('country'), isFalse);
    });

    test('sends an explicit null to clear a field', () {
      const request = UpdateProfileLocationRequest(
        city: PatchField.set('Alexandria'),
        country: PatchField.set(null),
      );
      // Exactly the body the contract documents.
      expect(request.toJson(), {'city': 'Alexandria', 'country': null});
    });

    test('replaceAll sends all three, mapping blanks to null', () {
      final request = UpdateProfileLocationRequest.replaceAll(
        address: '  8 Tahrir Square  ',
        city: '',
        country: '   ',
      );
      expect(request.toJson(), {
        'address': '8 Tahrir Square',
        'city': null,
        'country': null,
      });
    });

    test('never carries email or phone, whatever the inputs', () {
      final bodies = [
        const UpdateProfileLocationRequest().toJson(),
        const UpdateProfileLocationRequest(city: PatchField.set('Giza'))
            .toJson(),
        UpdateProfileLocationRequest.replaceAll(
          address: 'a',
          city: 'b',
          country: 'c',
        ).toJson(),
      ];
      for (final body in bodies) {
        expect(body.keys, everyElement(isIn(['address', 'city', 'country'])));
        expect(body.containsKey('email'), isFalse);
        expect(body.containsKey('phone'), isFalse);
        expect(body.containsKey('name'), isFalse);
      }
    });

    test('an all-unchanged request is empty', () {
      expect(const UpdateProfileLocationRequest().isEmpty, isTrue);
      expect(
        const UpdateProfileLocationRequest(country: PatchField.set(null))
            .isEmpty,
        isFalse,
      );
    });
  });

  group('ApiProfileRepository', () {
    test('GET hits /v1/me', () async {
      final adapter = _Adapter((_) => (200, _meResponse));
      final result = await ApiProfileRepository(_client(adapter)).profile();

      expect(result.getRight().toNullable()?.name, 'Sara Ali');
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/v1/me');
    });

    test('PATCH hits /v1/me with only the set fields', () async {
      final adapter = _Adapter((_) => (200, _meResponse));
      final result = await ApiProfileRepository(_client(adapter)).updateLocation(
        const UpdateProfileLocationRequest(
          city: PatchField.set('Alexandria'),
          country: PatchField.set(null),
        ),
      );

      expect(result.isRight(), isTrue);
      final sent = adapter.requests.single;
      expect(sent.method, 'PATCH');
      expect(sent.path, '/v1/me');
      expect(sent.data, {'city': 'Alexandria', 'country': null});
    });

    test('refuses an empty body instead of calling the server', () async {
      final adapter = _Adapter((_) => (200, _meResponse));
      final result = await ApiProfileRepository(_client(adapter))
          .updateLocation(const UpdateProfileLocationRequest());

      expect(result.getLeft().toNullable(), isA<ValidationFailure>());
      expect(adapter.requests, isEmpty);
    });

    test('a 405 surfaces as a failure, not a silent success', () async {
      // This is what the deployed server answers today: /v1/me is GET-only.
      final adapter = _Adapter((_) => (
            405,
            '{"message":"The PATCH method is not supported for route '
                'api/v1/me. Supported methods: GET, HEAD.","error":null}'
          ));
      final result = await ApiProfileRepository(_client(adapter)).updateLocation(
        const UpdateProfileLocationRequest(city: PatchField.set('Giza')),
      );

      expect(result.isLeft(), isTrue);
      expect(result.getRight().toNullable(), isNull);
    });
  });

  group('CandidateProfileCubit', () {
    _FakeRepository repository() => _FakeRepository();

    test('load exposes the record', () async {
      final cubit = CandidateProfileCubit(repository());
      await cubit.load();

      expect(cubit.state.profile, isA<RequestSuccess<UserDto>>());
      expect(cubit.state.user?.name, 'Sara Ali');
      await cubit.close();
    });

    test('a successful save adopts the PATCH response for both slots',
        () async {
      final repo = repository()..nextCity = 'Alexandria';
      final cubit = CandidateProfileCubit(repo);
      await cubit.load();

      final saved = await cubit.saveLocation(
        const UpdateProfileLocationRequest(city: PatchField.set('Alexandria')),
      );

      expect(saved, isTrue);
      expect(cubit.state.user?.candidateProfile?.city, 'Alexandria');
      expect(cubit.state.save, isA<RequestSuccess<UserDto>>());
      expect(cubit.state.isSaving, isFalse);
      await cubit.close();
    });

    test('a failed save keeps the loaded profile on screen', () async {
      final repo = repository()..failSave = true;
      final cubit = CandidateProfileCubit(repo);
      await cubit.load();

      final saved = await cubit.saveLocation(
        const UpdateProfileLocationRequest(city: PatchField.set('Giza')),
      );

      expect(saved, isFalse);
      expect(cubit.state.save, isA<RequestFailure<UserDto>>());
      // The record survives, so the editor still shows the current values.
      expect(cubit.state.user?.name, 'Sara Ali');
      await cubit.close();
    });

    test('reset clears the record on sign-out', () async {
      final cubit = CandidateProfileCubit(repository());
      await cubit.load();
      cubit.reset();

      expect(cubit.state.user, isNull);
      expect(cubit.state.profile, isA<RequestInitial<UserDto>>());
      await cubit.close();
    });
  });
}

class _FakeRepository implements ProfileRepository {
  bool failSave = false;
  String? nextCity;

  UserDto _user({String? city}) => UserDto.fromJson({
        'data': {
          'id': 1,
          'name': 'Sara Ali',
          'email': 'candidate@example.com',
          'status': 'active',
          'candidate_profile': {'id': 4, 'city': city},
        }
      });

  @override
  FutureEither<UserDto> profile() async => right(_user(city: 'Giza'));

  @override
  FutureEither<UserDto> updateLocation(
    UpdateProfileLocationRequest request,
  ) async =>
      failSave
          ? left(const ServerFailure('nope'))
          : right(_user(city: nextCity));
}
