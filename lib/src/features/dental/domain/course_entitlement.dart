/// Candidate-to-course access granted by an administrator.
/// Local demo records mirror the future server contract; they are not security.
enum CourseEntitlementStatus { active, expired, revoked, suspended }

class CourseEntitlement {
  const CourseEntitlement({
    required this.courseId,
    required this.activatedAt,
    this.expiresAt,
    this.status = CourseEntitlementStatus.active,
  });

  final String courseId;
  final DateTime activatedAt;
  final DateTime? expiresAt;
  final CourseEntitlementStatus status;

  CourseEntitlementStatus effectiveStatus(DateTime now) {
    if (status != CourseEntitlementStatus.active) return status;
    if (now.isBefore(activatedAt)) return CourseEntitlementStatus.suspended;
    final expiry = expiresAt;
    if (expiry != null && !now.isBefore(expiry)) {
      return CourseEntitlementStatus.expired;
    }
    return CourseEntitlementStatus.active;
  }

  CourseEntitlement copyWith({CourseEntitlementStatus? status}) =>
      CourseEntitlement(
          courseId: courseId,
          activatedAt: activatedAt,
          expiresAt: expiresAt,
          status: status ?? this.status);
}
