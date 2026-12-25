# Google Play: store listing

Text and images for Play Console → **Grow users → Store presence → Main store listing**.

| Field | Limit | Value |
|---|---|---|
| App name | 30 | Nearbae: share delivery fees |
| Short description | 80 | Pool quick-commerce orders with people near you and skip the delivery fee. |
| Category | | Shopping |
| Contact email | | `nearbae.help@gmail.com` |
| Website | | `https://nearbae-in.web.app` |
| Privacy policy | | `https://nearbae-in.web.app/privacy` |

## Full description (limit 4,000)

```text
Your cart is ₹60 short of free delivery. So is your neighbour's.

Nearbae helps people in the same hostel, PG or building put small quick-commerce orders together, so nobody pays the delivery fee.

HOW IT WORKS
• Say which app you are ordering from and how much is in your cart.
• See who nearby is ordering from the same app right now.
• Ask to pool. They have 60 seconds to accept.
• Agree on the items and a meeting point in the group chat.
• One person places the order. The others pay their share by UPI or cash.

MADE FOR PRIVACY
• Others see roughly how far away you are, never your exact location.
• Your post disappears after 30 minutes, unless you renew it.
• Group chats are deleted when the group closes. If you report someone, the latest messages stay with the report.
• No ads, and we never sell your data.

SAFETY
• For people aged 18 and over.
• Rate the people you order with.
• Report or block people from a request, your group or the rating screen.
• Delete your account in the app whenever you like.

GOOD TO KNOW
• Nearbae does not sell or deliver anything and never handles your money. You order in the delivery app you already use, and pay each other directly.
• You see people only when others near you are using Nearbae, so tell your floor about it.

Nearbae is open source and is not affiliated with any delivery platform.
```

## Images

| Asset | Size | File |
|---|---|---|
| App icon | 512×512 | `brand/play/play_icon_512.png` |
| Feature graphic | 1024×500 | `brand/play/feature_graphic_1024x500.png` |
| Phone screenshots | 1080×1920 | `brand/play/screenshots/*.png` |

The screenshots are the app's real screens with sample data. After a design change, make them again from `apps/mobile`:

```
flutter test --tags store-shots --run-skipped
```
