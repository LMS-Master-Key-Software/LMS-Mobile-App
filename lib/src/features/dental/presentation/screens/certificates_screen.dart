import 'dart:async';

import 'package:cources/src/imports/imports.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../services/document_source_service.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/certificates_cubit.dart';
import 'academy_shared.dart';

/// `GET /v1/candidate/certificates`
class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({super.key});

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  void _load() => context.read<CertificatesCubit>().load();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  (String, Color) _status(BuildContext context, CertificateStatus status) =>
      switch (status) {
        CertificateStatus.issued => (
            'dental.certificateIssued'.tr(),
            context.appColors.success
          ),
        CertificateStatus.pending => (
            'dental.certificatePending'.tr(),
            context.colors.tertiary
          ),
        CertificateStatus.notEarned => (
            'dental.certificateNotEarned'.tr(),
            context.colors.outline
          ),
        CertificateStatus.revoked => (
            'dental.certificateRevoked'.tr(),
            context.colors.error
          ),
        CertificateStatus.unknown => (
            'status.server'.tr(),
            context.colors.outline
          ),
      };

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CertificatesCubit>();
    return MedicalScreen(
      title: 'dental.certificates'.tr(),
      onRefresh: () async => _load(),
      children: [
        const MockModeBanner(),
        academyState<List<CertificateDto>>(
          cubit.state,
          onRetry: _load,
          success: (items) => items.isEmpty
              ? MedicalEmpty(
                  icon: Icons.workspace_premium_outlined,
                  title: 'dental.certificates'.tr(),
                  message: 'dental.noCertificates'.tr(),
                )
              : Column(
                  children: [
                    for (final certificate in items)
                      Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                        child: MedicalPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(certificate.title,
                                        style: context.textTheme.titleSmall),
                                  ),
                                  Builder(builder: (context) {
                                    final (label, tone) =
                                        _status(context, certificate.status);
                                    return AcademyBadge(
                                        label: label, tone: tone);
                                  }),
                                ],
                              ),
                              if (certificate.scopeLabel != null) ...[
                                SizedBox(height: AppSpacing.xs),
                                Text(certificate.scopeLabel!,
                                    style: context.textTheme.bodySmall),
                              ],
                              if (certificate.serial != null) ...[
                                SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${'dental.certificateSerial'.tr()}: '
                                  '${certificate.serial}',
                                  style: context.textTheme.labelSmall,
                                ),
                              ],
                              if (certificate.status ==
                                  CertificateStatus.issued) ...[
                                SizedBox(height: AppSpacing.sm),
                                AppButton(
                                  label: 'dental.viewCertificate'.tr(),
                                  variant: ButtonVariant.outline,
                                  onPressed: () => context.pushNamed(
                                    'certificateViewer',
                                    pathParameters: {'id': certificate.id},
                                    extra: certificate.title,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Renders the certificate PDF from its short-lived signed URL.
class CertificateViewerScreen extends StatefulWidget {
  const CertificateViewerScreen({
    super.key,
    required this.certificateId,
    this.title,
  });

  final String certificateId;
  final String? title;

  @override
  State<CertificateViewerScreen> createState() =>
      _CertificateViewerScreenState();
}

class _CertificateViewerScreenState extends State<CertificateViewerScreen> {
  RequestState<Uint8List> _document = const RequestInitial<Uint8List>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_load());
    });
  }

  Future<void> _load() async {
    setState(() => _document = const RequestLoading<Uint8List>());
    final urlState =
        await context.read<CertificatesCubit>().fileUrl(widget.certificateId);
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppTopBar(title: widget.title ?? 'dental.certificates'.tr()),
        body: SafeArea(
          child: switch (_document) {
            RequestInitial() ||
            RequestLoading() =>
              const Center(child: CircularProgressIndicator()),
            RequestFailure(:final failure) =>
              AcademyError(failure: failure, onRetry: () => unawaited(_load())),
            RequestSuccess(:final data) => PDFView(pdfData: data),
          },
        ),
      );
}
