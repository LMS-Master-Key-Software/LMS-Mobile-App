import 'package:cources/src/imports/core_imports.dart';

enum LegalDocument { terms, privacy }

class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final isTerms = document == LegalDocument.terms;
    final sections = isTerms
        ? const [
            'legal.terms_account',
            'legal.terms_content',
            'legal.terms_access',
            'legal.terms_contact',
          ]
        : const [
            'legal.privacy_collect',
            'legal.privacy_use',
            'legal.privacy_security',
            'legal.privacy_choices',
          ];

    return Scaffold(
      appBar: AppTopBar(
        title: isTerms ? 'legal.terms_title'.tr() : 'legal.privacy_title'.tr(),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'legal.last_updated'.tr(),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    isTerms
                        ? 'legal.terms_intro'.tr()
                        : 'legal.privacy_intro'.tr(),
                    style: context.textTheme.bodyLarge?.copyWith(height: 1.55),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  for (final key in sections) ...[
                    Text(
                      key.tr(),
                      style:
                          context.textTheme.bodyMedium?.copyWith(height: 1.6),
                    ),
                    SizedBox(height: AppSpacing.md),
                  ],
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerHigh,
                      borderRadius: AppBorders.md,
                      border: Border.all(color: context.colors.outlineVariant),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: AppSpacing.ml,
                          color: context.colors.onSurfaceVariant,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'legal.review_notice'.tr(),
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
