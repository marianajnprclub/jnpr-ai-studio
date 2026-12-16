# Pattern exporter (Figma plugin)

![How the pattern exporter works](../../docs/img/figma.png)

Read-only plugin. For every pattern card on the final page of a design guide, it saves the full card as SVG, each large layer as its own SVG and the layer tree as JSON. A small local server (`server_patrones.py`, localhost only) saves them in `output/`. It changes nothing in the Figma file.

Load it in Figma with *Plugins → Development → Import plugin from manifest*, then run `python3 server_patrones.py`.
