import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

/// PDF attachments for one lecture.
class LectureAttachmentsCubit
    extends Cubit<RequestState<List<LectureAttachmentDto>>> {
  LectureAttachmentsCubit(this._repository)
      : super(const RequestInitial<List<LectureAttachmentDto>>());

  final LectureAttachmentsRepository _repository;

  Future<void> load(String courseId, String lectureId) async {
    emit(const RequestLoading());
    final result = await _repository.attachments(courseId, lectureId);
    if (isClosed) return;
    emit(result.fold(RequestFailure.new, RequestSuccess.new));
  }

  /// Resolves a short-lived signed URL for one attachment.
  Future<RequestState<AttachmentViewUrlDto>> viewUrl(
    String courseId,
    String lectureId,
    String attachmentId,
  ) async {
    final result = await _repository.viewUrl(courseId, lectureId, attachmentId);
    return result.fold(
      RequestFailure<AttachmentViewUrlDto>.new,
      RequestSuccess<AttachmentViewUrlDto>.new,
    );
  }
}
