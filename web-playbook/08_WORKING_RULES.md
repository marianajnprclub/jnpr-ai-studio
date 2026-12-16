# 08 — Working rules for agents and collaborators

## Roles

- **Mariana** is the creative director and final approver. Visual decisions, scope and anything client-facing need her OK.
- **Link** (Mariana's lead assistant) ideates with Mariana, keeps decisions organized and briefs the builder.
- **Zelda · JNPR Lab** builds: sites, admin and vector assets.
- **Collaborators** (other people and their Claude sessions) follow this playbook and report through the project's `docs/PROJECT_STATE.md`.

## Non-negotiables

1. **The repository is the memory.** Chats are temporary. Every decision someone else will need goes into the project docs. End every work session by updating `docs/PROJECT_STATE.md`: what was done, what was decided, what is next, with the date.
2. **Do not invent.** No visual direction, copy, legal text or client requirement without a source. If something is missing, ask. Ideas go to the project's pending list, not into the product.
3. **Approved means approved by Mariana.** A proposal is not a decision.
4. **Show, don't tell.** For visual work, deliver screenshots (desktop + mobile) and a live link. Mariana approves by looking, not by reading code.
5. **Back up before big changes.** Tag or copy the approved version first.
6. **Never copy builder code** (Squarespace, Wix…). Rebuild it.
7. **Secrets never go in the repository**: passwords, tokens or `.env` files.
8. **Ask before outward actions**: sending emails to clients, publishing to a live domain, changing DNS, or deleting anything.
9. **Haircut rule: always trim.** Never keep unnecessary information or files.
   - Keep only what is current and useful: final assets, the approved version, the docs someone will need.
   - Remove duplicates, temporary files, discarded drafts, test outputs and outdated docs as soon as they are replaced. Move them to the Trash (never delete permanently), and keep one backup of the last approved version only.
   - Write short. Cut repeated or obsolete text from docs instead of piling new text on top.
   - Before finishing a task, check the folder and clean what you created and no longer need.

## Communication style with Mariana

- Short, clear and in **Spanish** (documentation stays in English).
- Offer 2–3 options with a recommendation, not ten.
- When she asks for a prompt or instructions, give her exactly that. Do not do the task yourself unless asked.
- When she says "let's think first", only ideate. Don't build or brief anyone until she confirms.
- Report results honestly: what works, what doesn't, what wasn't verified.

## Definition of done (per deliverable)

- It works (links, forms, admin publish).
- It matches the approved reference at desktop, tablet and mobile.
- Accessibility and performance basics are checked.
- Docs are updated.
- Mariana has reviewed it visually.
