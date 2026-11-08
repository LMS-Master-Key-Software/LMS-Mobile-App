import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../../services/api/api_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/notifications_cubit.dart';
import 'academy_shared.dart';

/// `GET /v1/candidate/notifications` plus unread count and read actions.
class NotificationsInboxScreen extends StatefulWidget {
  const NotificationsInboxScreen({super.key});

  @override
  State<NotificationsInboxScreen> createState() =>
      _NotificationsInboxScreenState();
}

class _NotificationsInboxScreenState extends State<NotificationsInboxScreen> {
  void _load() => context.read<NotificationsCubit>().load();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<NotificationsCubit>();
    final state = cubit.state;
    return MedicalScreen(
      title: 'dental.notificationsTitle'.tr(),
      onRefresh: () async => _load(),
      children: [
        const MockModeBanner(),
        if (state.unreadCount > 0)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${state.unreadCount} ${'dental.unreadCount'.tr()}',
                    style: context.textTheme.titleSmall,
                  ),
                ),
                AppTextButton(
                  label: 'dental.markAllRead'.tr(),
                  onPressed: () => unawaited(cubit.markAllRead()),
                ),
              ],
            ),
          ),
        academyState<List<ApiNotificationDto>>(
          state.items,
          onRetry: _load,
          success: (items) => items.isEmpty
              ? MedicalEmpty(
                  icon: Icons.notifications_none_outlined,
                  title: 'dental.notificationsTitle'.tr(),
                  message: 'dental.noNotifications'.tr(),
                )
              : Column(
                  children: [
                    for (final item in items)
                      Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          onTap: item.read
                              ? null
                              : () => unawaited(cubit.markRead(item.id)),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                item.read
                                    ? Icons.drafts_outlined
                                    : Icons.mark_email_unread_outlined,
                                color: item.read
                                    ? context.colors.outline
                                    : context.colors.primary,
                              ),
                              SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title,
                                        style: context.textTheme.titleSmall),
                                    SizedBox(height: AppSpacing.xs),
                                    Text(item.body,
                                        style: context.textTheme.bodySmall),
                                    if (item.category != null) ...[
                                      SizedBox(height: AppSpacing.xs),
                                      AcademyBadge(label: item.category!),
                                    ],
                                  ],
                                ),
                              ),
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
