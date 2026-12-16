# The agent team

![How my agent team works](../docs/img/agents.png)

I run my studio work with a team of Claude Code agents. Each one has a single role, its own folder and its own state file. A shared `CLAUDE.md` holds the rules everyone follows.

| Agent | Role |
|---|---|
| **Link** · Lead | Receives every request, routes it to the right agent and brings back the summary. Runs my website and publishing. |
| **Zelda** · Lab | Designs and builds client websites, vector logos and brand systems. |
| **Purah** · Design | Presentations, Figma work, AI image and video, and visual review. |
| **Impa** · Clients | Job and client search, CV, portfolio and calendar. |
| **Navi** · Guide | Keeps my tasks and priorities in one plain file. |
| **Sheik** · Blind review | Gets only the original request and the result, never the conversation, and checks it against fixed rules. Says what fails and where; does not fix. |
| **Yiga** · Security | Acts as an attacker before anything is published or sent: exposed personal data, keys in code, open private pages, abusable forms, security headers. |

## Rules that make it work

- **One agent per role.** No duplicated work, no lost context.
- **Proposal first.** Visual changes are shown as a screenshot or mockup before they are built.
- **Check before "done".** Every screen, page or image is checked live, never from notes.
- **Blind review.** Sheik reviews every delivery; Yiga reviews anything that will be published.
- **A human publishes.** Agents never publish, send or pay. I approve each step.
- **Handoff notes.** At the end of each block of work, the agent writes what was done, what was decided and what comes next, with the date.
- **Scheduled tasks stay tidy.** Automated runs send a short summary to their agent's chat and close themselves.

See [`../web-playbook/templates/CLAUDE.md`](../web-playbook/templates/CLAUDE.md) for the template each client project starts from.
