import type { Platform } from '../app-config/app-config.dto';
import { copy, inr, platformLabel, PUSH_TITLE } from './copy.en';

describe('copy.en', () => {
  it('exports the canonical push title', () => {
    expect(PUSH_TITLE).toBe('Nearbae');
  });

  it('formats INR amounts with en-IN grouping', () => {
    expect(inr(80)).toBe('₹80');
    expect(inr(1250)).toBe('₹1,250');
    expect(inr(100000)).toBe('₹1,00,000');
  });

  it('maps known platforms to display labels and falls back to the raw id for unknown ones', () => {
    expect(platformLabel('blinkit')).toBe('Blinkit');
    expect(platformLabel('swiggy_instamart')).toBe('Swiggy Instamart');
    expect(platformLabel('unknown_market' as unknown as Platform)).toBe('unknown_market');
  });

  it('uses first name, defaults undefined to Someone, and clips long first names to 40 chars', () => {
    expect(copy.notif_request_incoming_together_body('  Asha  Sharma ', 'blinkit')).toBe(
      'Asha wants to order together on Blinkit',
    );
    expect(copy.notif_request_accepted_body(undefined)).toBe('Match found! Chat with Someone now');

    const longFirstName = 'A'.repeat(50);
    const body = copy.notif_request_accepted_body(`${longFirstName} Last`);
    expect(body).toBe(`Match found! Chat with ${'A'.repeat(39)}… now`);
  });

  it('renders all notification copy helpers', () => {
    expect(copy.notif_request_incoming_together_body('Rohan Kumar', 'zepto')).toBe(
      'Rohan wants to order together on Zepto',
    );
    expect(copy.notif_request_declined_body('Meera Nair')).toBe(
      "Meera couldn't take it. Still searching nearby…",
    );
    expect(copy.notif_nearby_ordering_body('Kunal Roy', 'bigbasket', 250)).toBe(
      'Kunal is ordering on BigBasket, ~250 m away. Need anything?',
    );
    expect(copy.notif_intent_expiring_body(5)).toBe(
      'Your search ends in 5 minutes. Renew to keep looking',
    );
    expect(copy.notif_intent_expired_body()).toBe('Your search expired. Tap to renew');
    expect(copy.notif_payment_sent_body('Kunal Roy', 1250)).toBe('Kunal paid ₹1,250');
    expect(copy.notif_payment_confirmed_body('Neha Verma', 80)).toBe(
      'Neha confirmed your payment of ₹80',
    );
    expect(copy.notif_payment_rejected_body('Neha Verma')).toBe(
      "Neha hasn't received your payment yet. Please check and try again",
    );
    expect(copy.notif_order_placed_body('Neha Verma')).toBe('Neha placed the order');
    expect(copy.notif_item_unavailable_body('Amul milk 500 ml')).toBe(
      'Amul milk 500 ml is out of stock. Choose what to do',
    );
    expect(copy.notif_item_unavailable_body(undefined)).toBe(
      'Your item is out of stock. Choose what to do',
    );
    expect(copy.notif_member_left_body('Rohan Kumar')).toBe('Rohan left the order');
    expect(copy.notif_host_needed_body()).toBe(
      'The host left. Become host or the group closes in 10 minutes',
    );
    expect(copy.notif_host_nudge_body()).toBe('Pick a host to keep your order going');
    expect(copy.notif_delivery_reminder_body()).toBe(
      'Has your order arrived? Tap to mark received',
    );
    expect(copy.notif_payment_reminder_body('Neha Verma')).toBe('Neha is waiting for your payment');
    expect(copy.notif_rate_order_body()).toBe('Order complete. Rate the people you pooled with');
    expect(copy.notif_group_closed_body()).toBe('Your order group was closed');
    expect(copy.notif_message_body('Kunal Roy', 'At the gate')).toBe('Kunal: At the gate');
  });

  it('lists every refund with its amount', () => {
    expect(
      copy.notif_refund_due_body([
        { name: 'Riya Shah', amountInr: 90 },
        { name: undefined, amountInr: 1200 },
      ]),
    ).toBe('Outside the app, please refund Riya ₹90, Someone ₹1,200');
  });

  it('clips rendered notification bodies to 200 characters and chat previews to 100', () => {
    const longPlatform = 'x'.repeat(210) as unknown as Platform;
    const together = copy.notif_request_incoming_together_body('Asha', longPlatform);
    const nearby = copy.notif_nearby_ordering_body('Asha', longPlatform, 100);
    const item = copy.notif_item_unavailable_body('x'.repeat(210));
    const chat = copy.notif_message_body('Asha', 'y'.repeat(120));

    expect(together).toHaveLength(200);
    expect(together.endsWith('…')).toBe(true);
    expect(nearby).toHaveLength(200);
    expect(nearby.endsWith('…')).toBe(true);
    expect(item).toHaveLength(200);
    expect(item.endsWith('…')).toBe(true);
    expect(chat).toHaveLength(100);
    expect(chat.endsWith('…')).toBe(true);
  });
});
