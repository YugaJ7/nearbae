import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/push/push_route_guard.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';

/// The inbox rows of one calendar day in the user's time zone.
typedef InboxDay = ({DateTime day, List<InboxItem> items});

/// Groups [items] (newest first) by local calendar day.
List<InboxDay> groupInboxByDay(List<InboxItem> items) {
  final days = <DateTime, List<InboxItem>>{};
  for (final item in items) {
    final day = DateUtils.dateOnly(item.createdAt.toLocal());
    days.putIfAbsent(day, () => []).add(item);
  }
  return [
    for (final entry in days.entries) (day: entry.key, items: entry.value),
  ];
}

/// "Today", "Yesterday" or a date.
String inboxDayLabel(BuildContext context, DateTime day, DateTime now) {
  final today = DateUtils.dateOnly(now.toLocal());
  if (!day.isBefore(today)) return context.l10n.inbox_day_today;
  if (day == DateUtils.addDaysToDate(today, -1)) {
    return context.l10n.inbox_day_yesterday;
  }
  return MaterialLocalizations.of(context).formatMediumDate(day);
}

/// "2 min ago" within the last hour, else the local time of day.
String inboxTimeLabel(BuildContext context, DateTime createdAt, DateTime now) {
  final age = now.difference(createdAt);
  if (age.inMinutes < 1) return context.l10n.inbox_time_now;
  if (age.inHours < 1) return context.l10n.inbox_time_minutes(age.inMinutes);
  return MaterialLocalizations.of(context)
      .formatTimeOfDay(TimeOfDay.fromDateTime(createdAt.toLocal()));
}

/// The in-app location an inbox row opens.
///
/// Same allow-list as push taps, except that the one-time match celebration is
/// skipped in favour of the group itself.
String inboxRoute(InboxItem item) {
  const matchPrefix = '/match/';
  final route = guardPushRoute(item.route);
  return route.startsWith(matchPrefix)
      ? AppRoutes.group.replaceFirst(
          ':groupId',
          route.substring(matchPrefix.length),
        )
      : route;
}
