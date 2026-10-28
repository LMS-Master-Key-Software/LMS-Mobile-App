import '../../../../utils/typedefs.dart';
import '../course_entitlement.dart';

/// Server-owned candidate state. Level is descriptive; only active course
/// entitlements grant access to protected course resources.
class CandidateBackendSnapshot {
  const CandidateBackendSnapshot(
      {required this.name,
      required this.email,
      required this.verificationStatus,
      required this.entitlements,
      this.phone = '',
      this.education = '',
      this.assignedLevel,
      this.documentName,
      this.rejectionReason});

  final String name;
  final String email;
  final String phone;
  final String education;
  final String verificationStatus;
  final int? assignedLevel;
  final String? documentName;
  final String? rejectionReason;
  final Map<String, CourseEntitlement> entitlements;
}

abstract interface class CandidateBackendRepository {
  FutureEither<CandidateBackendSnapshot> loadCandidate();
  FutureEither<CandidateBackendSnapshot> updateProfile(
      {required String name, required String phone, required String education});
}
