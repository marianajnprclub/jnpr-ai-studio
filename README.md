![JNPR AI Studio](docs/img/banner.png)

# JNPR AI Studio

Tools, skills and workflows I build with AI for creative production, by **Mariana Ortega** ([jnpr-club.com](https://jnpr-club.com)).

I'm a creative director and designer with 10 years in agencies. I started using AI to generate campaign images, and I now use it to build my own tools: pipelines, plugins, scripts and a team of AI agents that work together on real projects. This repository collects the pieces that can be shared.

## Built with AI and live: Enkuadre

[**enkuadre.com**](https://enkuadre.com) is a product I built with Claude Code. Authors upload their manuscript, see what is ready and export a print-ready interior and a publishing kit for Amazon KDP. It has user accounts and a database, and it is live in a free beta with real users. Its code stays private, but you can try it.

[![Enkuadre](docs/img/enkuadre.jpg)](https://enkuadre.com)

## What's inside

| Folder | What it is |
|---|---|
| [`agents/`](agents/) | My multi-agent setup with Claude Code: one agent per role, a blind reviewer and a security reviewer before anything ships. |
| [`skills/`](skills/) | Claude skills that turn a brief into production-ready prompts for a node-based image pipeline in Magnific, with fixed quality rules. |
| [`figma-plugins/`](figma-plugins/) | A Figma plugin that exports every pattern of a design guide as clean SVG layers plus a JSON map of the layer tree. |
| [`video-tools/`](video-tools/) | Small command-line tools for reels: on-device transcription with word timings, audio mastering, color grading, wind removal, slow motion, sound effects and more. |
| [`web-playbook/`](web-playbook/) | The playbook I use to migrate client websites out of Squarespace or build new ones: static, owned by the client on GitHub, with an editing panel. |

![How my agent team works](docs/img/agents.png)

![Video tools: a real run](docs/img/video.png)

## How I work

1. **Brief first.** I write down what has to come out and the rules it can't break.
2. **Build with AI.** I describe the tool to Claude Code, it writes the code, and I test it, fix it and repeat until it works on real files.
3. **Quality gates.** Every output goes through fixed rules and a review step before it reaches a client.
4. **Document it.** Every project keeps a state file, so any person or agent can pick it up where it was left.

## Notes

- Most comments and skills are in Spanish, the language my team works in.
- Client names and client files have been removed. The tools work on your own material.
- Video tools are Swift scripts for macOS (AVFoundation and Speech). Run one with `swift <tool>.swift <args>`; the first comment line of each file shows its arguments.
