# 04 — Migrating a site out of Squarespace (or any builder)

## Principle

**Recreate faithfully: rebuild the result, never copy the builder's code.**

The client must not feel any break when the site moves: same identity, typography, layout rhythm, images, navigation and texts. But every line of code is our own. Squarespace's generated HTML, CSS and scripts are proprietary, bloated and tied to their platform. We study them to measure, never to paste.

Reverse-engineer the **reasons**: the hierarchy, spacing, typography, pacing and interactions. Then implement them cleanly on the JNPR Labs foundation.

## Process

### 1. Intake
- Fill in [`templates/CLIENT_BRIEF.md`](templates/CLIENT_BRIEF.md) with the client: goals, which pages they edit and how often, who edits, domain situation, deadlines.
- Get access to: the Squarespace account (or an export), the domain registrar, and any analytics or forms in use.
- If the site has a shop or appointments, plan them with [`09_PAYMENTS_AND_BOOKINGS.md`](09_PAYMENTS_AND_BOOKINGS.md). Members areas need Mariana's approval.

### 2. Capture the original site (reference only)
For every page, at desktop (1440 px), tablet (768 px) and mobile (390 px):
- **full-page screenshots**;
- the **page text**, copied into the content JSON (the content belongs to the client, so it can be reused verbatim);
- **all images and files** at the highest resolution available (originals from the client when possible, not the compressed copies the builder serves);
- **measurements**: fonts (family, weight, size, line height, letter spacing), colors, container widths, section spacing, breakpoints;
- **behaviors**: menus, hover states, animations, galleries, lightboxes, forms, popups;
- **SEO**: page titles, descriptions, URLs (keep the same URLs, or plan redirects), Open Graph images;
- **integrations**: forms, newsletter, booking, shop, analytics, cookies.

Save everything in `docs/reference/` of the project repo. A Squarespace site export (Settings → Import & Export) only includes some content types, so always capture visually as well.

Font licensing: Squarespace includes Adobe Fonts and other licensed fonts. **Check that the font can be used outside Squarespace.** If not, find the same font on Google Fonts or self-host it with the client's own license, or propose the closest free match to Mariana.

### 3. Build
- Start from the JNPR Labs starter repo (see [`02_ARCHITECTURE.md`](02_ARCHITECTURE.md)).
- Write the **design tokens** first (`styles/tokens.css`: colors, fonts, type scale, spacing, widths) from the measurements.
- Build each **section type** once and reuse it across pages.
- Move all texts and images into `content/`. Nothing editable is hardcoded.
- Declare editable fields in `admin/schema.json`.

### 4. Fidelity QA
- Compare **side by side** with the reference screenshots at all three widths. Differences must be intentional and approved by Mariana.
- Check every link, button, form, menu and animation.
- Check performance (images compressed and lazy-loaded) and accessibility (alt texts, contrast, keyboard navigation).
- **Mariana reviews visually** before the client sees it.

### 5. Client review
- Share a preview URL (GitHub Pages default URL or a staging subdomain).
- Collect feedback in one round where possible; log it in `docs/PROJECT_STATE.md`.

### 6. Launch
- Connect the domain (see [`06_DOMAIN_AND_DEPLOY.md`](06_DOMAIN_AND_DEPLOY.md)).
- Set up **redirects** for any changed URLs.
- Verify HTTPS, sitemap and favicon.
- **Only then** tell the client they can cancel Squarespace. Before cancelling, make sure the domain is not registered through Squarespace; if it is, transfer it first.

### 7. Handoff
See [`07_CLIENT_HANDOFF.md`](07_CLIENT_HANDOFF.md).

## Common traps

- **Domain bought inside Squarespace:** transfer it to a registrar the client controls before cancelling the subscription.
- **Squarespace forms and newsletter** stop working when the subscription ends: replace them before launch with a free option (a mailto link, or a free form-service tier that does not expire). Check limits with Mariana.
- **Commerce and bookings** do not migrate automatically: rebuild them with the client's own payment provider and booking setup (see [`09_PAYMENTS_AND_BOOKINGS.md`](09_PAYMENTS_AND_BOOKINGS.md)). Export products and order history from Squarespace before cancelling.
- **Image quality:** builder images are often recompressed. Ask the client for the originals.
- **Fonts:** see licensing above.
