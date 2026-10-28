import 'package:fpdart/fpdart.dart';

import '../../../../services/api/api_contract.dart';
import '../../../../services/api/api_dto.dart';
import '../../../../services/api/backend_api_client.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/course_entitlement.dart';
import '../../domain/repositories/candidate_backend_repository.dart';

class ApiCandidateBackendRepository implements CandidateBackendRepository {
  const ApiCandidateBackendRepository(this.client);

  final BackendApiClient client;

  @override
  FutureEither<CandidateBackendSnapshot> loadCandidate() async {
    final profile =
        await client.request('GET', ApiContract.profile, decode: apiData);
    final profileFailure = profile.getLeft().toNullable();
    if (profileFailure != null) return left(profileFailure);
    final verification = await client.request('GET', ApiContract.verification,
        decode: (body) => ApiVerificationDto.fromJson(apiData(body)));
    final verificationFailure = verification.getLeft().toNullable();
    if (verificationFailure != null) return left(verificationFailure);
    final allEntitlements = <ApiCourseEntitlementDto>[];
    var page = 1;
    while (true) {
      final entitlements = await client.request(
        'GET',
        ApiContract.entitlements,
        decode: (body) => ApiPage.parse(body, ApiCourseEntitlementDto.fromJson),
        query: {'page': page, 'per_page': 100},
      );
      final failure = entitlements.getLeft().toNullable();
      if (failure != null) return left(failure);
      final result = entitlements.getRight().toNullable()!;
      if (result.currentPage != page || result.lastPage < page) {
        return left(const ServerFailure('Invalid entitlement pagination.'));
      }
      allEntitlements.addAll(result.items);
      if (page >= result.lastPage) break;
      page++;
    }
    try {
      return right(_snapshot(profile.getRight().toNullable()!,
          verification.getRight().toNullable()!, allEntitlements));
    } catch (error, stack) {
      return left(Failure.fromException(error, stack));
    }
  }

  @override
  FutureEither<CandidateBackendSnapshot> updateProfile(
      {required String name,
      required String phone,
      required String education}) async {
    final updated = await client.request('PATCH', ApiContract.profile,
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'education': education.trim()
        },
        decode: apiData);
    final failure = updated.getLeft().toNullable();
    if (failure != null) return left(failure);
    return loadCandidate();
  }

  CandidateBackendSnapshot _snapshot(Map<String, Object?> profile,
      ApiVerificationDto verification, List<ApiCourseEntitlementDto> records) {
    final name = profile['name'];
    final email = profile['email'];
    if (name is! String || email is! String) {
      throw const ServerFailure('Invalid candidate profile response.');
    }
    final entitlements = <String, CourseEntitlement>{};
    for (final record in records) {
      final status = switch (record.status) {
        'active' => CourseEntitlementStatus.active,
        'expired' => CourseEntitlementStatus.expired,
        'revoked' => CourseEntitlementStatus.revoked,
        'suspended' => CourseEntitlementStatus.suspended,
        _ => throw const ServerFailure('Unknown course entitlement status.'),
      };
      entitlements[record.courseId] = CourseEntitlement(
        courseId: record.courseId,
        activatedAt: record.activatedAt,
        expiresAt: record.expiresAt,
        status: status,
      );
    }
    return CandidateBackendSnapshot(
      name: name,
      email: email,
      phone: profile['phone'] is String ? profile['phone'] as String : '',
      education:
          profile['education'] is String ? profile['education'] as String : '',
      verificationStatus: verification.status,
      assignedLevel: verification.assignedLevel,
      rejectionReason: verification.rejectionReason,
      documentName: verification.documentName,
      entitlements: entitlements,
    );
  }
}
