// Pattern exporter (SOLO LEE: no cambia nada del archivo).
// Solo se lee la página «0.0 All Pages»: es la versión final de la guía. Las demás son exploraciones o páginas sin usar.
const FINAL = () => figma.root.children.filter((p) => p.name.trim() === '0.0 All Pages');
// Por cada card («Card · Nombre · CÓDIGO») guarda en ./output/<código_nombre>/:
//   estructura.json (árbol de capas) · card.svg (card completa) · capa_XX_<nombre>.svg (cada capa grande del patrón, por separado).
figma.showUI(__html__, { visible: false });
const pending = {};
figma.ui.onmessage = (m) => { if (pending[m.id]) { pending[m.id](m.ok); delete pending[m.id]; } };
const send = (path, bytes) => new Promise((res) => { const id = Math.random().toString(36).slice(2); pending[id] = res; figma.ui.postMessage({ id, path, bytes }); });
const enc = (o) => { const s = unescape(encodeURIComponent(JSON.stringify(o, null, 1))); const b = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) b[i] = s.charCodeAt(i); return b; };
const slug = (s) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/[^A-Za-z0-9]+/g, '-').replace(/^-|-$/g, '');
const SVG = { format: 'SVG', svgOutlineText: true, svgIdAttribute: true, svgSimplifyStroke: true };

function tree(n, d) {
  const o = { id: n.id, name: n.name, type: n.type, w: Math.round(n.width || 0), h: Math.round(n.height || 0), x: Math.round(n.x || 0), y: Math.round(n.y || 0), visible: n.visible,
    clips: !!n.clipsContent, fills: Array.isArray(n.fills) ? n.fills.map((f) => f.type + (f.type === 'SOLID' ? ' ' + JSON.stringify(f.color) : '')) : 'mixed' };
  if (d < 6 && 'children' in n) o.children = n.children.map((c) => tree(c, d + 1));
  return o;
}

// Búsqueda rápida: recorre solo marcos y grupos (no entra en los dibujos) y para al llegar al límite.
async function buscarCards(limite) {
  figma.skipInvisibleInstanceChildren = true;
  const cards = [];
  for (const page of FINAL()) {
    figma.notify('Buscando cards en «' + page.name + '»…', { timeout: 2000 });
    await page.loadAsync();
    const pila = [...page.children].reverse();
    while (pila.length) {
      const n = pila.pop();
      if (typeof n.name === 'string' && n.name.startsWith('Card · ')) { cards.push(n); if (limite && cards.length >= limite) return cards; continue; }
      if ((n.type === 'FRAME' || n.type === 'GROUP' || n.type === 'SECTION' || n.type === 'COMPONENT' || n.type === 'INSTANCE') && 'children' in n)
        for (let i = n.children.length - 1; i >= 0; i--) pila.push(n.children[i]);
    }
  }
  return cards;
}

const REINTENTAR = []; // nombres de cards a reexportar si fallaron
async function exportar(limite, solo) {
  await send('_arranque.json', enc({ comando: figma.command, archivo: figma.root.name, paginas: figma.root.children.map((p) => p.name) }));
  const cards = await buscarCards(limite);
  await send('_cards_encontradas.json', enc(cards.map((c) => c.name)));
  const lista = solo ? cards.filter((c) => solo.includes(c.name)) : (limite ? cards.slice(0, limite) : cards);
  const indice = []; let hechos = 0, fallos = 0;
  for (const card of lista) {
    let top = card; while (top.parent && top.parent.type !== 'PAGE') top = top.parent;
    const partes = card.name.replace('Card · ', '').split(' · ');
    const carpeta = slug((partes[1] || 'sin-codigo') + '_' + partes[0]);
    try {
      // «Card · …» es solo el bloque de textos: la card completa es el primer contenedor de arriba que es bastante más grande.
      let caja = card.parent;
      while (caja && caja.type !== 'PAGE' && caja.width * caja.height < card.width * card.height * 4) caja = caja.parent;
      if (!caja || caja.type === 'PAGE') caja = card.parent;
      await send(carpeta + '/estructura.json', enc({ etiqueta: tree(card, 0), card_completa: tree(caja, 0), contenedor_de_arriba: caja.parent && caja.parent.type !== 'PAGE' ? tree(caja.parent, 1) : null }));
      await send(carpeta + '/card.png', await caja.exportAsync({ format: 'PNG', constraint: { type: 'SCALE', value: 3 } }));
      // La muestra del patrón es el marco recortado (clip) más grande de la card. Dentro: el fondo, lo de enfrente y, a veces, un personaje suelto.
      const area = caja.width * caja.height;
      const clips = caja.findAll((n) => n.visible && n.clipsContent && n.width * n.height >= area * 0.3).sort((a, b) => b.width * b.height - a.width * a.height);
      const muestra = clips[0];
      const capas = [];
      if (muestra) {
        await send(carpeta + '/muestra.svg', await muestra.exportAsync(SVG));
        let hijos = muestra.children.filter((n) => n.visible);
        let k = 0;
        for (const c of hijos) {
          k++; capas.push(c.name);
          try { await send(carpeta + '/capa_' + String(k).padStart(2, '0') + '_' + slug(c.type + '-' + c.name).slice(0, 50) + '.svg', await c.exportAsync(SVG)); }
          catch (e) { capas.push('VACÍA: ' + c.name); continue; }
          // si la capa es un grupo que envuelve otro grupo (p. ej. «Group 1072» → «Pattern»), también la de dentro
          if ('children' in c && c.children.length === 1 && 'children' in c.children[0])
            try { await send(carpeta + '/capa_' + String(k).padStart(2, '0') + 'b_' + slug(c.children[0].type + '-' + c.children[0].name).slice(0, 50) + '.svg', await c.children[0].exportAsync(SVG)); } catch (e) {}
        }
      }
      indice.push({ carpeta, card: card.name, pagina: top.name, id: card.id, capas: capas.length });
      hechos++;
    } catch (e) { fallos++; indice.push({ carpeta, card: card.name, error: String(e) }); }
    figma.notify('Patrones: ' + hechos + ' de ' + lista.length, { timeout: 1200 });
  }
  await send(solo ? '_indice_reintento.json' : '_indice.json', enc(indice));
  figma.closePlugin('Listo: ' + hechos + ' cards exportadas' + (fallos ? ' · ' + fallos + ' con error' : '') + '. No se cambió nada del archivo.');
}

// Imágenes: guarda el archivo ORIGINAL de cada imagen usada (máxima calidad, sin recomprimir), una vez por imagen.
async function imagenes() {
  await send('_arranque_imagenes.json', enc({ archivo: figma.root.name }));
  const vistos = {}; const indice = []; let n = 0;
  for (const page of FINAL()) {
    await page.loadAsync();
    const nodos = page.findAll((x) => Array.isArray(x.fills) && x.fills.some((f) => f.type === 'IMAGE' && f.imageHash));
    for (const x of nodos) {
      let top = x; while (top.parent && top.parent.type !== 'PAGE') top = top.parent;
      for (const f of x.fills) {
        if (f.type !== 'IMAGE' || !f.imageHash) continue;
        indice.push({ hash: f.imageHash, pagina: top.name, nodo: x.name, id: x.id, w: Math.round(x.width), h: Math.round(x.height) });
        if (vistos[f.imageHash]) continue;
        const img = figma.getImageByHash(f.imageHash); if (!img) continue;
        const bytes = await img.getBytesAsync();
        const ext = bytes[0] === 0x89 ? 'png' : (bytes[0] === 0xFF ? 'jpg' : 'bin');
        const nombre = slug(top.name).slice(0, 40) + '__' + slug(x.name).slice(0, 40) + '__' + f.imageHash.slice(0, 8) + '.' + ext;
        vistos[f.imageHash] = nombre; n++;
        await send('_imagenes/' + nombre, bytes);
        figma.notify('Imágenes: ' + n, { timeout: 800 });
      }
    }
  }
  await send('_imagenes/_indice_imagenes.json', enc(indice.map((e) => Object.assign(e, { archivo: vistos[e.hash] }))));
  figma.closePlugin('Listo: ' + n + ' imágenes originales. No se cambió nada del archivo.');
}

// Colores de marca: todos los textos que mencionan CMYK, Pantone o HEX, con la página y lo que tienen cerca.
async function colores() {
  await send('_arranque_colores.json', enc({ archivo: figma.root.name }));
  const RX = /cmyk|pantone|pms|\bc\s*\d{1,3}\s*[,·\/ ]+\s*m\s*\d{1,3}|#[0-9a-f]{6}/i;
  const out = []; const paginas = FINAL();
  for (let i = 0; i < paginas.length; i++) {
    figma.notify('Buscando colores · página ' + (i + 1) + ' de ' + paginas.length, { timeout: 1500 });
    await paginas[i].loadAsync();
    for (const t of paginas[i].findAll((n) => n.type === 'TEXT' && RX.test(n.characters))) {
      let top = t; while (top.parent && top.parent.type !== 'PAGE') top = top.parent;
      const vecinos = t.parent && 'children' in t.parent ? t.parent.children.filter((n) => n.type === 'TEXT' && n.id !== t.id).map((n) => n.characters).slice(0, 6) : [];
      const fill = Array.isArray(t.parent && t.parent.fills) ? t.parent.fills.filter((f) => f.type === 'SOLID').map((f) => f.color) : [];
      out.push({ pagina: paginas[i].name, marco: top.name, texto: t.characters, vecinos, fondo_del_grupo: fill, id: t.id });
    }
  }
  await send('_colores_marca.json', enc(out));
  figma.closePlugin('Listo: ' + out.length + ' textos de color encontrados. No se cambió nada del archivo.');
}

// Mapa rápido: en qué página de la guía está cada card (la cadena de contenedores hasta «0.0 All Pages»).
async function mapa() {
  const cards = await buscarCards(0); const out = [];
  for (const c of cards) {
    const cadena = []; let p = c.parent;
    while (p && p.type !== 'PAGE') { cadena.push({ name: p.name, type: p.type, w: Math.round(p.width), h: Math.round(p.height) }); p = p.parent; }
    out.push({ card: c.name, cadena });
  }
  await send('_mapa_paginas.json', enc(out));
  figma.closePlugin('Listo: mapa de ' + out.length + ' cards. No se cambió nada del archivo.');
}

// 6. Cards enteras: para las que la «muestra» se quedó corta (el gráfico o el fondo están fuera del marco recortado).
const ENTERAS = []; // nombres de cards que se exportan enteras
async function enteras() {
  const cards = (await buscarCards(0)).filter((c) => ENTERAS.includes(c.name));
  await send('_cards_enteras/_encontradas.json', enc(cards.map((c) => c.name)));
  let n = 0;
  for (const card of cards) {
    const cod = card.name.split(' · ').pop();
    let caja = card.parent;
    while (caja && caja.type !== 'PAGE' && caja.width * caja.height < card.width * card.height * 4) caja = caja.parent;
    if (!caja || caja.type === 'PAGE') caja = card.parent;
    await send('_cards_enteras/' + cod + '.svg', await caja.exportAsync(SVG));
    await send('_cards_enteras/' + cod + '.json', enc(tree(caja, 0)));
    if (caja.parent && caja.parent.type !== 'PAGE') await send('_cards_enteras/' + cod + '_contenedor.svg', await caja.parent.exportAsync(SVG));
    n++;
  }
  figma.closePlugin('Listo: ' + n + ' cards enteras. No se cambió nada del archivo.');
}
const fallo = async (e) => { try { await send('_error.json', enc({ error: String(e && e.stack || e) })); } catch (x) {} figma.closePlugin('Error: ' + e); };
(figma.command === 'prueba' ? exportar(3) : figma.command === 'reintentar' ? exportar(0, REINTENTAR) : figma.command === 'imagenes' ? imagenes() : figma.command === 'colores' ? colores() : figma.command === 'mapa' ? mapa() : figma.command === 'enteras' ? enteras() : exportar(0)).catch(fallo);
