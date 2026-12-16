# 10 — Quality checklist after building with AI


Run this on every JNPR Labs site before launch, and again after any big change. Every tool here is free. A site is ready only when every box is checked on phone and desktop. Measure live, never from notes.

## 1. Security
- [ ] No API keys, tokens or passwords in the repository or in the built files. Search the code and the git history (`git log -p | grep -i key`); GitHub secret scanning is on.
- [ ] The admin login is goes through the JNPR Labs gateway (see `03_ADMIN.md`), never through a password or token in the code.
- [ ] Forms use a service with spam protection (honeypot or captcha), and the email address is hidden behind an alias.
- [ ] Every external link that opens a new tab has `rel="noopener"`.
- [ ] Security headers where the host allows them: HTTPS only, Content-Security-Policy, X-Content-Type-Options, Referrer-Policy, Permissions-Policy. On GitHub Pages, use a `<meta http-equiv="Content-Security-Policy">`. Check with securityheaders.com and observatory.mozilla.org.
- [ ] Client and JNPR accounts (GitHub, domain, email) have two-factor authentication.
- [ ] Dependencies have no known vulnerabilities (`npm audit` and GitHub Dependabot alerts on).

## 2. Speed
- [ ] PageSpeed Insights (pagespeed.web.dev) on mobile: 90+ in Performance, Accessibility, Best Practices and SEO. LCP under 2.5 s, CLS under 0.1.
- [ ] Images in WebP or AVIF at the size they are shown, with `width` and `height`, and `loading="lazy"` below the fold. Hero image preloaded.
- [ ] Fonts: only the weights used, WOFF2, `font-display: swap`, preloaded.
- [ ] No unused scripts or CSS libraries. Videos compressed, with a poster image.

## 3. SEO
- [ ] Every page has a unique `<title>` (under 60 characters) and meta description (under 160).
- [ ] One `<h1>` per page and headings in order.
- [ ] Canonical URL with the full domain on every page; `hreflang` on bilingual sites.
- [ ] `sitemap.xml` and `robots.txt` correct; sitemap sent in Google Search Console, and Search Console linked to Analytics.
- [ ] Open Graph and X/Twitter images (1200×630) and text; tested by sharing the link on WhatsApp and LinkedIn.
- [ ] Structured data (schema.org: LocalBusiness, Person or Organization) checked with the Rich Results Test.
- [ ] Old URLs redirect to the new ones; no broken links (check with a link checker such as `lychee` or the W3C Link Checker).
- [ ] A custom 404 page that leads back to the site.
- [ ] Google Business Profile up to date when the client has a physical or service area.

## 4. Accessibility
- [ ] Every image has useful `alt` text (empty `alt=""` for decoration).
- [ ] Text contrast at least 4.5:1 (WebAIM Contrast Checker).
- [ ] The whole site works with the keyboard alone, with a visible focus.
- [ ] Buttons and links are at least 44×44 px on phone and have a clear name.
- [ ] The page language is set (`<html lang="es">`).
- [ ] Animations respect `prefers-reduced-motion`.
- [ ] No errors in WAVE (wave.webaim.org) or Lighthouse Accessibility.

## 5. Legal (Spain and the EU)
- [ ] Legal notice (aviso legal), privacy policy and cookie policy, linked from the footer.
- [ ] Cookie banner with «Accept» and «Reject» equally visible; no analytics or tracking before consent. Check the Network tab: no third-party request loads before the person accepts.
- [ ] Forms have a privacy checkbox and say who receives the data and why.
- [ ] If the site sells: prices with IVA, terms of sale and returns policy.

## 6. Looks and content
- [ ] Checked on a real phone (iPhone and Android), on a tablet and on desktop, in Chrome, Safari and Firefox.
- [ ] No horizontal scroll, nothing jumps when it loads, margins in multiples of 8.
- [ ] Favicon, apple-touch-icon and web app manifest.
- [ ] Spelling and grammar checked in every language; full sentences.
- [ ] Every button and link goes where it should; the form arrives in the client's inbox.
- [ ] No placeholder text, test images or «Lorem ipsum».

## 7. After launch
- [ ] Analytics (GA4 or GoatCounter) receives visits, with Mariana's and the client's own visits excluded.
- [ ] Free uptime monitor (UptimeRobot) with alerts to the client's email.
- [ ] Backup: the repository is the backup; download a copy of the CMS content once a month.
- [ ] Domain and SSL renewal dates noted in `docs/PROJECT_STATE.md`.
- [ ] Re-run PageSpeed and the link checker every month.

## Sources
- Supabase, The Vibe Coding Master Checklist: https://supabase.com/blog/the-vibe-coding-master-checklist
- Valletta Software, 43 checks before launch: https://vallettasoftware.com/blog/post/vibe-coded-app-production-readiness-checklist
- Indie Hackers, We audit every Lovable app we ship: https://www.indiehackers.com/post/we-audit-every-lovable-app-we-ship-heres-the-playbook-fc7026d851
- iubenda, Website launch checklist (legal): https://www.iubenda.com/en/blog/website-launch-checklist/
- Static launch checklist: https://jtahai.github.io/checklists/static-launch-checklist
- Videos: «Watch this before you deploy» https://www.youtube.com/watch?v=ssEuYgOfb5E · «SEO for vibe-coded websites» https://www.youtube.com/shorts/12yWkqxrYsM · «Watch this before launching your new website» https://m.youtube.com/watch?v=wj3b6-YzYGU
