# 05 — Building a new site from scratch

Same foundation and same admin as a migration. The difference is that there is no reference site: **design comes first, and Mariana leads it.**

## Process

1. **Intake.** [`templates/CLIENT_BRIEF.md`](templates/CLIENT_BRIEF.md): goals, audience, pages, content the client already has, brand assets, references they like, what they will edit.
2. **Direction.** Moodboard and 2–3 visual directions. Mariana chooses or refines before anything is built. Propose options with a recommendation; do not present ten.
3. **Design system.** Tokens (palette, type pairing, scale, spacing), core section types and the logo usage. Print-safe colors if the brand also prints (screen + CMYK + Pantone values).
4. **Hero first.** Build the first screen, get Mariana's visual approval, then extend that language to the rest of the site. (Approving the hero first avoids rebuilding every section when the direction changes.)
5. **Build the rest** on the starter repo, with all content in `content/` and editable fields in `admin/schema.json`.
6. **QA, client review, launch and handoff**, as in steps 4–7 of [`04_SQUARESPACE_MIGRATION.md`](04_SQUARESPACE_MIGRATION.md).

## Design rules learned on previous projects

- Show work as **screenshots and a live link at desktop and mobile** before asking for feedback.
- One clear direction at a time. Do not mix aesthetics.
- Keep a backup of every approved version before a big change (`v12-before-x.html` style or Git tags).
- Avoid generic "AI-looking" design: templated layouts, glows, stock gradients. Ground every choice in the client's subject.
