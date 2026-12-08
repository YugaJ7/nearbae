# 0011. Payments: UPI deep links and cash on handover, no gateway

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
SPEC §1.6, §2 and §13 say Nearbae **never holds money**. A payment gateway would add KYC, fees and regulatory scope.

## Decision
- A joiner pays the host directly:
  - **UPI**: `url_launcher` opens `upi://pay?pa={upiId}&pn={name}&am={amount}&cu=INR&tn=Nearbae%20order`.
  - **Cash** on handover.
- **The app never claims a payment succeeded.** The joiner marks `sent`, and only the host's confirmation sets `confirmed`.
- Cash: the joiner proposes (`cash_proposed`) → the host agrees (`cash_agreed`) (ADR 0019).
- If no UPI app handles the intent, or the user returns without confirming, show a fallback: copy the UPI ID and the amount.
- The UPI ID format is validated (`^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$`). It is shown only to members of the same group.

## Consequences
- Fake payment claims are handled socially (host confirmation, ratings, reports). See the threat model.
- No PCI or RBI scope.

## Alternatives considered
- Razorpay or another gateway: fees, KYC, and it holds money.
- UPI collect requests: they need a PSP.

## Sources
- docs/SPEC.md §13 (UPI)
