import { PLATFORM_LABELS } from '../app-config/app-config.defaults';
import type { Platform } from '../app-config/app-config.dto';

/**
 * Server-rendered English push copy (realtime-events §7). Keys match the app's ARB keys; the app
 * renders the same text for foreground notifications. Bodies are capped (§6: ≤ 200 chars).
 */
export const PUSH_TITLE = 'Nearbae';
const MAX_BODY = 200;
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
  notif_request_incoming_body: (name: string | undefined, amountInr: number) =>
    clip(`${firstName(name)} wants to add 1 item (${inr(amountInr)}) to your order`, MAX_BODY),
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
} as const;
