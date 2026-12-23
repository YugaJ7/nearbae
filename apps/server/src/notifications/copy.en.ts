import { PLATFORM_LABELS } from '../app-config/app-config.defaults';
import type { Platform } from '../app-config/app-config.dto';

/**
 * Server-rendered English push copy (realtime-events §7). Keys match the app's ARB keys; the app
 * renders the same text for foreground notifications. Bodies are capped (§6: ≤ 200 chars).
 */
export const PUSH_TITLE = 'Nearbae';
const MAX_BODY = 200;
const MAX_CHAT_BODY = 100;
const MAX_NAME = 40;

function clip(text: string, max: number): string {
  return text.length <= max ? text : `${text.slice(0, max - 1)}…`;
}

export function inr(amount: number): string {
  return `₹${amount.toLocaleString('en-IN')}`;
}

export function platformLabel(platform: Platform): string {
  return PLATFORM_LABELS.find((p) => p.id === platform)?.label ?? platform;
}

function firstName(name: string | undefined): string {
  return clip((name ?? 'Someone').trim().split(/\s+/)[0] ?? 'Someone', MAX_NAME);
}

export const copy = {
  notif_request_incoming_together_body: (name: string | undefined, platform: Platform) =>
    clip(`${firstName(name)} wants to order together on ${platformLabel(platform)}`, MAX_BODY),
  notif_request_accepted_body: (name: string | undefined) =>
    clip(`Match found! Chat with ${firstName(name)} now`, MAX_BODY),
  notif_request_declined_body: (name: string | undefined) =>
    clip(`${firstName(name)} couldn't take it. Still searching nearby…`, MAX_BODY),
  notif_nearby_ordering_body: (name: string | undefined, platform: Platform, distanceM: number) =>
    clip(
      `${firstName(name)} is ordering on ${platformLabel(platform)}, ~${distanceM} m away. Need anything?`,
      MAX_BODY,
    ),
  notif_intent_expiring_body: (minutes: number) =>
    `Your search ends in ${minutes} minutes. Renew to keep looking`,
  notif_intent_expired_body: () => 'Your search expired. Tap to renew',
  notif_payment_sent_body: (name: string | undefined, amountInr: number) =>
    clip(`${firstName(name)} paid ${inr(amountInr)}`, MAX_BODY),
  notif_payment_confirmed_body: (host: string | undefined, amountInr: number) =>
    clip(`${firstName(host)} confirmed your payment of ${inr(amountInr)}`, MAX_BODY),
  notif_payment_rejected_body: (host: string | undefined) =>
    clip(
      `${firstName(host)} hasn't received your payment yet. Please check and try again`,
      MAX_BODY,
    ),
  notif_order_placed_body: (host: string | undefined) =>
    clip(`${firstName(host)} placed the order`, MAX_BODY),
  notif_item_unavailable_body: (item: string | undefined) => {
    const label = (item ?? '').trim() || 'Your item';
    return clip(`${label} is out of stock. Choose what to do`, MAX_BODY);
  },
  notif_member_left_body: (name: string | undefined) =>
    clip(`${firstName(name)} left the order`, MAX_BODY),
  notif_host_needed_body: () => 'The host left. Become host or the group closes in 10 minutes',
  notif_host_nudge_body: () => 'Pick a host to keep your order going',
  notif_delivery_reminder_body: () => 'Has your order arrived? Tap to mark received',
  notif_payment_reminder_body: (host: string | undefined) =>
    clip(`${firstName(host)} is waiting for your payment`, MAX_BODY),
  notif_refund_due_body: (
    payers: readonly { readonly name: string | undefined; readonly amountInr: number }[],
  ) =>
    clip(
      `Outside the app, please refund ${payers.map((p) => `${firstName(p.name)} ${inr(p.amountInr)}`).join(', ')}`,
      MAX_BODY,
    ),
  notif_rate_order_body: () => 'Order complete. Rate the people you pooled with',
  notif_group_closed_body: () => 'Your order group was closed',
  notif_message_body: (name: string | undefined, message: string) =>
    clip(`${firstName(name)}: ${message.trim()}`, MAX_CHAT_BODY),
} as const;
