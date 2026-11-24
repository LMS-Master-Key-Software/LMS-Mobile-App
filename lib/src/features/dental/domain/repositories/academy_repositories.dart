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

  /// `GET /v1/modules/{module}` — one module with its lectures.
  FutureEither<ModuleDto> module(String moduleId);

  /// `GET /v1/lectures/{lecture}` — one lecture.
  FutureEither<LectureSummaryDto> lecture(String lectureId);

  /// `GET /v1/resources/{resource}/download` — a short-lived signed URL.
  FutureEither<ResourceDownloadDto> resourceDownload(String resourceId);

  /// `GET /v1/levels/{level}` — one level with its modules.
  FutureEither<LevelDto> level(String levelId);

  /// `POST /v1/levels/{level}/start` — idempotent. Called whenever the
  /// candidate opens a level; repeating it returns the same progress.
  FutureEither<LevelProgressDto> startLevel(String levelId);

  /// `GET /v1/levels/{level}/progress`.
  ///
  /// `null` means the level has not been started — a valid state, not an
  /// error. Completion is read from here and never computed locally.
  FutureEither<LevelProgressDto?> levelProgress(String levelId);
}

/// Academy announcements, read-only for the candidate.
abstract interface class AnnouncementsRepository {
  /// Newest first. An empty list is a valid answer, not an error.
  FutureEither<List<AnnouncementDto>> announcements();
}

/// Lecture asks: the questions candidates posted on one lecture.
abstract interface class LectureAskRepository {
  /// `GET /v1/lectures/{lecture}/asks?page={page}` — one page of asks, 20 per
  /// page, newest first. [page] is 1-based.
  FutureEither<ApiPage<LectureQuestionDto>> asks(
    String lectureId, {
    int page,
  });

  /// `POST /v1/lectures/{lecture}/asks` — returns the created ask so the
  /// caller can show it without refetching. The failure comes back as a value;
  /// the caller shows it rather than throwing.
  FutureEither<LectureQuestionDto> submitAsk(String lectureId, String body);

  /// Longest body the endpoint accepts (`max:2000`).
  static const int maxBodyLength = 2000;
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
