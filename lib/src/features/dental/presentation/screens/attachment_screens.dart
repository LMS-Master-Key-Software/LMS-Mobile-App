import 'dart:async';

import 'package:cources/src/imports/imports.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../services/document_source_service.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/lecture_attachments_cubit.dart';
import 'academy_shared.dart';

/// `GET /v1/courses/{course}/lectures/{lecture}/attachments`
class LectureAttachmentsScreen extends StatefulWidget {
  const LectureAttachmentsScreen({
    super.key,
    required this.courseId,
    required this.lectureId,
  });

  final String courseId;
  final String lectureId;

  @override
  State<LectureAttachmentsScreen> createState() =>
      _LectureAttachmentsScreenState();
}

class _LectureAttachmentsScreenState extends State<LectureAttachmentsScreen> {
  void _load() => context
      .read<LectureAttachmentsCubit>()
      .load(widget.courseId, widget.lectureId);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<LectureAttachmentsCubit>();
    return MedicalScreen(
      title: 'dental.attachments'.tr(),
      onRefresh: () async => _load(),
      children: [
        const MockModeBanner(),
        academyState<List<LectureAttachmentDto>>(
          cubit.state,
          onRetry: _load,
          success: (items) => items.isEmpty
              ? MedicalEmpty(
                  icon: Icons.attach_file_outlined,
                  title: 'dental.attachments'.tr(),
                  message: 'dental.noAttachments'.tr(),
                )
              : Column(
                  children: [
                    for (final item in items)
                      AppListTile(
                        title: item.title,
                        subtitle: [
                          if (item.pageCount != null)
                            '${item.pageCount} ${'dental.attachmentPages'.tr()}',
                          if (!item.downloadable)
                            'dental.downloadNotAllowed'.tr(),
                        ].join(' · '),
                        leading: Icon(Icons.picture_as_pdf_outlined,
                            color: context.colors.primary),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.pushNamed(
                          'lectureAttachmentViewer',
                          pathParameters: {
                            'module': widget.courseId,
                            'lecture': widget.lectureId,
                            'attachment': item.id,
                          },
                          extra: item.title,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Renders one attachment from the short-lived signed URL. The bytes are held
/// in memory only; nothing is written to the device.
class AttachmentViewerScreen extends StatefulWidget {
  const AttachmentViewerScreen({
    super.key,
    required this.courseId,
    required this.lectureId,
    required this.attachmentId,
    this.title,
  });

  final String courseId;
  final String lectureId;
  final String attachmentId;
  final String? title;

  @override
  State<AttachmentViewerScreen> createState() => _AttachmentViewerScreenState();
}

class _AttachmentViewerScreenState extends State<AttachmentViewerScreen> {
  RequestState<Uint8List> _document = const RequestInitial<Uint8List>();
  int _pages = 0;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_load());
    });
  }

  Future<void> _load() async {
    setState(() => _document = const RequestLoading<Uint8List>());
    final urlState = await context.read<LectureAttachmentsCubit>().viewUrl(
          widget.courseId,
          widget.lectureId,
          widget.attachmentId,
        );
    if (!mounted) return;
    switch (urlState) {
      case RequestFailure(:final failure):
        setState(() => _document = RequestFailure<Uint8List>(failure));
      case RequestSuccess(:final data):
        final bytes = await DocumentSourceService.instance.bytes(data.url);
        if (!mounted) return;
        setState(() => _document = bytes.fold(
              RequestFailure<Uint8List>.new,
              RequestSuccess<Uint8List>.new,
            ));
      case _:
        setState(() => _document = const RequestInitial<Uint8List>());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: widget.title ?? 'dental.attachments'.tr()),
      body: SafeArea(
        child: switch (_document) {
          RequestInitial() || RequestLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
          RequestFailure(:final failure) => AcademyError(
              failure: failure,
              onRetry: () => unawaited(_load()),
            ),
          RequestSuccess(:final data) => Column(
              children: [
                if (_pages > 0)
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    child: Text('${_page + 1} / $_pages',
                        style: context.textTheme.bodySmall),
                  ),
                Expanded(
                  child: PDFView(
                    pdfData: data,
                    swipeHorizontal: false,
                    onRender: (pages) => setState(() => _pages = pages ?? 0),
                    onPageChanged: (page, _) =>
                        setState(() => _page = page ?? 0),
                  ),
                ),
              ],
            ),
        },
      ),
    );
  }
}
