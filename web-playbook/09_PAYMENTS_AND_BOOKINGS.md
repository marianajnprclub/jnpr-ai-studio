# 09 — Shops, payments and appointments

## Rules (approved by Mariana, 2026-10-15)

1. **Minimum cost for the client.** No monthly subscriptions whenever possible. Pay-per-sale fees are acceptable, monthly plans are not, unless the client explicitly chooses one.
2. **The client is the seller.** The client opens and owns the payment account (PayPal, Stripe, bank…), accepts its terms and pays its fees. **JNPR Labs never receives, holds or moves client money** and never owns the payment accounts.
3. **We only connect.** JNPR Labs integrates the client's chosen payment provider into the site. The provider handles card data, security (PCI), fraud and refunds. We never build our own card form or store payment data.
4. **The client chooses** the payment methods; we advise and adapt. **PayPal is the default starting point**, and more methods can be added (cards, Klarna, bank transfer…).
5. **Legal is the client's responsibility.** The client must publish their own terms of sale, returns and refund policy (14-day withdrawal right for EU consumers), shipping and privacy policy. We provide the pages in the admin; they provide (or have reviewed) the text. We are not lawyers.

## Payment options (Spain/EU, approximate, verify before quoting)

| Option | Monthly fee | Per-sale fee (approx.) | Notes |
|---|---|---|---|
| **PayPal Checkout** (default) | None | ~2.9% + €0.35 per domestic payment; card payments from customers without a PayPal account may have a lower rate | Customers **do not need a PayPal account**: PayPal Checkout also shows "Pay with debit or credit card". Includes PayPal's own "pay in 3" option. |
| **Stripe** (Payment Links / Checkout) | None | ~1.5% + €0.25 for standard EEA consumer cards; premium/business and non-EEA cards cost more | Usually **cheaper than PayPal for European cards**. Can add Apple Pay, Google Pay, Klarna and SEPA from the client's dashboard. Payment Links work on a static site. |
| **Bank transfer** | None | Free | Manual: the client confirms each payment. Good for high-value or B2B orders. |
| **Klarna** (buy now, pay later) | None | Higher than cards | Added through Stripe or PayPal, not directly. |
| **Bizum / bank card terminal (TPV virtual)** | Depends on the bank | Depends on the bank | Needs a server integration and a bank contract. Only on explicit client request. |

Fees change. **Always check the official pricing pages before quoting:** paypal.com/es/business/fees and stripe.com/en-es/pricing.

Recommendation to give clients: **start with PayPal Checkout (cards included)**. If most customers pay by card in Europe, also offer **Stripe**, which is usually cheaper per sale. Both have no monthly fee.

## Shops on a static site (no subscription)

- **Products** are a collection in the JNPR Labs admin (name, photos, price, variants, description, "sold out" toggle).
- **Checkout** goes to the client's provider: one PayPal/Stripe button or payment link per product, or a simple cart that sends the order to PayPal/Stripe checkout.
- **Orders, refunds and receipts** are managed in the client's PayPal/Stripe dashboard, not in our admin.
- **Stock:** manual "sold out" toggle in the admin. Real-time stock sync is out of scope for the free setup.
- **Shipping and taxes:** set per product, or at checkout in the provider's settings.

If a client needs more (many products, real-time stock, discounts engine), tell Mariana: it may need a paid shop platform, which is the client's choice.

## Appointments

### Option A — Free booking tool, embedded (fastest)
- **Cal.com free plan** (individuals): unlimited bookings and event types. Can take payment at booking through the client's Stripe/PayPal. Shows Cal.com branding. One user per account.
- **Calendly free plan:** more limited (one event type).
- Embedded in the site with the JNPR Labs styling around it.

### Option B — JNPR Labs booking system (our own, free to run)
**Feasible.** No database or paid service needed, if built like this:
- The client's **Google Calendar** is the "database": their working hours and existing events define the free slots, and each booking becomes a calendar event. A Google account is free.
- The site shows a booking form in the client's style. The **JNPR Labs gateway** (Cloudflare Workers, free plan — see [`03_ADMIN.md`](03_ADMIN.md)) reads the free slots and creates the event.
- **Confirmations:** the calendar event invites the customer by email (Google sends it, free). Reminders come from Google Calendar too.
- **Payment or deposit (optional):** a PayPal/Stripe link before confirming.
- **In the admin:** services, durations, prices, buffer times and opening hours.

Effort: medium (a few days to build once, then reusable for every client). Risks to handle: double bookings (check the slot again when booking), time zones, cancellations (cancel link) and **personal data (GDPR)**, which stays in the client's Google account, plus a privacy notice on the form.

**Recommendation:** use **Option A** for the first clients, and build **Option B** as a JNPR Labs feature once two or three clients need bookings.

## Out of scope unless Mariana approves

- Handling money on behalf of clients, or using JNPR Labs payment accounts.
- Building custom card forms or storing payment data.
- Memberships, subscriptions billing, marketplaces.
