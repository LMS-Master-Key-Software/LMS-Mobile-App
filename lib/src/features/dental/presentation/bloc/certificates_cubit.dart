import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

class CertificatesCubit extends Cubit<RequestState<List<CertificateDto>>> {
  CertificatesCubit(this._repository)
      : super(const RequestInitial<List<CertificateDto>>());

  final CertificatesRepository _repository;

  Future<void> load() async {
    emit(const RequestLoading());
    final result = await _repository.certificates();
    if (isClosed) return;
    emit(result.fold(RequestFailure.new, RequestSuccess.new));
  }

  /// Signed, short-lived URL for viewing or downloading the certificate.
  Future<RequestState<AttachmentViewUrlDto>> fileUrl(String id) async {
    final result = await _repository.fileUrl(id);
    return result.fold(
      RequestFailure<AttachmentViewUrlDto>.new,
      RequestSuccess<AttachmentViewUrlDto>.new,
    );
  }
}
