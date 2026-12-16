# 02 — Architecture

## Principles

1. **The client owns everything.** The repository, the domain and the content live in the client's accounts. JNPR Labs is a collaborator on the repo, not the owner.
2. **Content is data, not code.** Every editable text, image and list lives in content files (JSON), never hardcoded in templates. This is what makes the editing panel possible.
3. **One foundation, many clients.** Every site starts from the same JNPR Labs starter repository: same folder structure, same admin, same build. Only the design and the content change per client.
4. **No builder lock-in.** No Squarespace, Wix or Webflow code, and no paid page-builder dependency.
5. **Zero running costs.** Only the domain is paid. No paid hosting, databases, plugins or subscriptions.
6. **Fast and simple.** Static pages wherever possible. Few dependencies. A site must still build and run in five years.

## How it works

```
Client edits in /admin  ──►  JNPR Labs gateway (free)  ──►  commits content JSON to the client's GitHub repo
                                     │
                                     ▼
                       GitHub Actions builds the site (HTML from templates + content)
                                     │
                                     ▼
                       GitHub Pages publishes it on the client's domain (≈1 minute)
```

- **No server and no database.** The repository is the database.
- Every change is a Git commit, so we get **full version history and one-click restore for free**.
- Images uploaded in the admin are committed to `/media`.

## Starter repository structure

Repository structure:

```
client-site/
├── content/              ← everything the client can edit (JSON)
│   ├── site.json         ← site name, logo, navigation, footer, social links, SEO defaults
│   ├── pages/
│   │   ├── home.json
│   │   ├── about.json
│   │   └── contact.json
│   └── collections/      ← repeatable items: projects, products, team, FAQs…
│       └── projects/
│           ├── project-one.json
│           └── project-two.json
├── media/                ← images and files uploaded from the admin
├── templates/            ← page and section templates (HTML + small JS)
├── styles/               ← CSS: tokens.css (colors, type, spacing) + components
├── admin/                ← the JNPR Labs admin (Mariana's Enkuadre panel, as a static app)
│   └── schema.json       ← which fields the client can edit, per page and section
├── scripts/build.mjs     ← renders templates + content into /dist
├── .github/workflows/    ← build and deploy to GitHub Pages
├── CLAUDE.md             ← per-project instructions for agents (from templates/)
└── docs/
    ├── PROJECT_STATE.md  ← living log (from templates/)
    └── reference/        ← screenshots and notes from the original site (migrations)
```

## Content model

- **Pages** are made of **sections**. Each section has a `type` (hero, text-image, gallery, cards, quote, FAQ, contact, CTA…) and its fields.
- Sections can be **added, removed, reordered, duplicated and hidden** from the admin when the client package allows it.
- **Collections** are lists of items with the same fields (projects, products, team members). Each item can generate its own page.
- `admin/schema.json` declares exactly which fields are editable and how (text, rich text, image, link, color from the brand palette, toggle…). Clients never see fields they should not touch.

Example section in `content/pages/home.json`:

```json
{
  "sections": [
    {
      "type": "hero",
      "id": "hero",
      "hidden": false,
      "title": "We design spaces that feel like home",
      "subtitle": "Interior design studio in Madrid",
      "image": "/media/hero.jpg",
      "imageAlt": "Living room with natural light",
      "button": { "label": "See our work", "href": "/projects" }
    }
  ]
}
```

## Build

Framework options:
- **Plain Node build script, no framework** (as in an earlier portfolio site): maximum simplicity and longevity.
- **Astro**: a static site generator with good templating, image optimization and content collections. More tooling, but less custom code to maintain across many clients.

Recommendation to evaluate: **Astro** for the shared starter, because many clients means many templates, and Astro's content collections map directly to our content model.

## Reference implementations (Mariana's own projects)

| System | Where | What to learn from it |
|---|---|---|
| Enkuadre | Private repository | The **look and logic of the admin** (admin hub, CMS forms per page, content as key → JSON) and the "project brain" documentation habit (`docs/project-brain/`). Its hosting (Vercel + Postgres) is **not** reused for clients because it has running costs. |
| Earlier portfolio site | Private | Static site + JSON content + admin with draft, preview and publish, ES/EN pages, build script, maintenance guide. Its PHP hosting is **not** reused for clients. |

