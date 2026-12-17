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
  });

  it('clips rendered notification bodies to 200 characters', () => {
    const longPlatform = 'x'.repeat(210) as unknown as Platform;
    const together = copy.notif_request_incoming_together_body('Asha', longPlatform);
    const nearby = copy.notif_nearby_ordering_body('Asha', longPlatform, 100);

    expect(together).toHaveLength(200);
    expect(together.endsWith('…')).toBe(true);
    expect(nearby).toHaveLength(200);
    expect(nearby.endsWith('…')).toBe(true);
  });
});
