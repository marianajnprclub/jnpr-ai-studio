# 03 — The JNPR Labs Admin (editing panel)

## What it is

Every client site comes with **Mariana's JNPR Labs admin**: the same panel she built for Enkuadre (`/admin` + `/cms`), adapted to each client's content. It is **our product and our signature**. Do not replace it with an off-the-shelf CMS (Decap, Sveltia, WordPress…).

What changes from Enkuadre is **only where it saves**. Enkuadre saves to a Postgres database on Vercel, which has running costs. For client sites, the same panel saves the content to the client's GitHub repository, which is free. See "How it saves" below.

## Look and structure (from the Enkuadre admin)

- **One hub, one sidebar.** The admin and the content editor are one tool, not two. Fixed white sidebar (256 px) on the left, with the **JNPR Labs logo** on a purple block at the top (`--jnpr-purple: #9b7eea`, white logo: `assets/brand/jnprlabs_logo_white.svg`).
- **Top bar:** white, 64 px high, with a thin bottom line, the section name on the left and **Log out** on the right.
- **Surface:** white background, ink `#1c1c1c`, muted text `#737373`, lines `#e8e8e8`, error `#c0392b`. System font for the UI. Cards are white with a 1 px line border and 12 px radius.
- **Sidebar sections** (Enkuadre had: Inicio, Site, CMS, Manuscritos, Settings). For client sites:
  - **Home**: a short overview (last published change, quick links).
  - **Pages**: one form per page (Home, About, Contact, legal pages…), like Enkuadre's `/cms/pages`.
  - **Collections**: lists of repeatable items (projects, products, team, FAQs…), like Enkuadre's products editor.
  - **Site**: site-wide settings (name, logo, navigation, footer, social links, SEO defaults), like Enkuadre's `/admin/site`.
  - **Settings**: change password, account.
- **Login page:** email + password, as in Enkuadre (`/admin/login`).

Reference code (private repo): `src/components/shells/` (AdminShell, CmsShell, HubSidebar), `app/admin/`, `app/cms/`, `app/globals.css` (admin tokens).

## What the client can do

| Feature | Available | Notes |
|---|---|---|
| Log in with email + password | ✅ | |
| Edit texts, images, buttons and links on each page | ✅ | Only fields declared in `admin/schema.json` |
| Upload and replace images | ✅ | Resized and compressed on upload; alt text is required |
| Add, edit, reorder and delete collection items | ✅ | |
| Add, remove, reorder, duplicate and hide sections | Optional per client | Only from the section types that site's design supports |
| Preview before publishing | ✅ | Shows the real page with the unsaved changes |
| Publish | ✅ | Live in about 1 minute |
| Version history and restore | ✅ | From Git history: "Restore this version" |
| Edit SEO title and description per page | ✅ | |
| Change brand colors and fonts | ❌ | Design decisions stay with JNPR Labs and Mariana |

## UI rules

- **White, calm and direct.** The client's brand only appears in the preview.
- **Plain language.** "Publish", not "Commit"; "Page sections", not "Blocks array".
- **Every field says what it affects**, with a label, a short hint and a character limit when the design needs one.
- **Nothing destructive without confirmation**, built into the page (not browser `confirm()` dialogs).
- **Works on a phone** for quick text edits.
- **In the client's language** (Enkuadre's admin is in Spanish). Languages are set per client.

## How it saves (free)

The admin is a static app inside the client's site (`/admin`). To save to GitHub without exposing any secret, it talks to a tiny **JNPR Labs gateway**:

```
/admin (email + password)  ──►  JNPR Labs gateway  ──►  GitHub API: commit content JSON / images
                                                             │
                                                             ▼
                                         GitHub Actions builds  ──►  GitHub Pages (≈1 min)
```

- **Gateway:** a small function on **Cloudflare Workers (free plan)**. It checks the client's email and password and holds the repository token as a secret, so the token never reaches the browser or the repository. One gateway can serve every client.
- **Draft → Preview → Publish**, as in Enkuadre: edits stay as a draft in the browser until **Publish**, which commits with a readable message ("Updated Home → Hero title").
- **History and restore** come from Git.

## Never

- Never replace the JNPR Labs admin with a third-party CMS.
- Never give the client a field that can break the layout: free HTML, arbitrary CSS, raw embeds (unless explicitly scoped).
- Never store passwords or tokens in the repository or in the browser code.
- Never expose draft content publicly.
- Never add a paid service to make the admin work. Only the domain is paid.
