import '../../../../services/api/academy_dto.dart';
import '../../../../services/api/api_dto.dart';
import '../../../../utils/typedefs.dart';

/// Contracts for the features that are built against the proposed API.
///
/// Every method maps to exactly one endpoint in `ApiContract`; see
/// `docs/API_CONTRACT_FOR_LARAVEL.md` for the request/response shapes.

/// First-login flags, password change and profile completion.
abstract interface class AccountRepository {
  FutureEither<AccountFlagsDto> flags();

  /// `POST /v1/auth/password`
  FutureEitherVoid changePassword({
    required String currentPassword,
    required String newPassword,
  });

  FutureEither<CandidateProfileDto> profile();

  /// `PATCH /v1/candidate/profile`. `email` is immutable and is not sent.
  FutureEither<CandidateProfileDto> updateProfile(CandidateProfileDto profile);
}

/// Levels → modules → lectures, with the locked state owned by the server.
abstract interface class LearningCatalogRepository {
  FutureEither<List<LevelDto>> myLearning();

  FutureEither<ModuleDto> module(String moduleId);
}

/// Lecture PDF attachments.
abstract interface class LectureAttachmentsRepository {
  FutureEither<List<LectureAttachmentDto>> attachments(
    String courseId,
    String lectureId,
  );

  /// Short-lived signed URL; never a permanent link.
  FutureEither<AttachmentViewUrlDto> viewUrl(
    String courseId,
    String lectureId,
    String attachmentId,
  );
}

/// Comments on a lecture, module or course.
abstract interface class CommentsRepository {
  FutureEither<ApiPage<CommentDto>> comments(
    String scope,
    String id, {
    int page,
  });

  FutureEither<CommentDto> addComment(String scope, String id, String body);

  FutureEither<CommentDto> reply(
    String scope,
    String id,
    String commentId,
    String body,
  );
}

/// Module discussions, which are separate from lecture comments.
abstract interface class DiscussionsRepository {
  FutureEither<ApiPage<DiscussionThreadDto>> threads(
    String moduleId, {
    int page,
  });

  FutureEither<DiscussionThreadDto> thread(String moduleId, String id);

  FutureEither<DiscussionThreadDto> start(
    String moduleId, {
    required String title,
    required String body,
  });

  FutureEither<CommentDto> reply(String moduleId, String id, String body);
}

/// Lecture quiz, module exam and level final exam.
abstract interface class AssessmentsRepository {
  FutureEither<AssessmentEligibilityDto> eligibility(
    AssessmentScope scope,
    String id,
  );

  FutureEither<List<AssessmentQuestionDto>> questions(
    AssessmentScope scope,
    String id,
  );

  /// `answers` maps question id → chosen option id.
  FutureEither<AssessmentResultDto> submit(
    AssessmentScope scope,
    String id,
    Map<String, String> answers,
  );

  FutureEither<AssessmentResultDto> attempt(
    AssessmentScope scope,
    String id,
    String attemptId,
  );
}

/// Certificates earned by the candidate.
abstract interface class CertificatesRepository {
  FutureEither<List<CertificateDto>> certificates();

  FutureEither<AttachmentViewUrlDto> fileUrl(String certificateId);
}

/// Notification inbox.
abstract interface class NotificationsRepository {
  FutureEither<ApiPage<ApiNotificationDto>> list({int page});

  FutureEither<int> unreadCount();

  FutureEitherVoid markRead(String id);

  FutureEitherVoid markAllRead();
}

/// Single-device enforcement and the change-request flow.
abstract interface class DeviceRepository {
  FutureEither<DeviceSessionDto> session();

  FutureEither<DeviceChangeRequestDto> requestChange(String reason);
}
