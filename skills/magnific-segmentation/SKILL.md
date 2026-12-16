---
name: magnific-segmentation
description: Genera instrucciones de edición de Magnific para crear variantes de nacionalidad y género sobre UNA imagen ya existente (foto de shooting o generada antes). Úsalo cuando el usuario pida "variantes de nacionalidad", suba una imagen para "segmentar", o mencione nodos tipo ESP-ARG-CHI/COL-MEX/PER-EC. No genera VERDE/AZUL/morada. Reglas fijas: identificar al sujeto sin ambigüedad, ropa/rasgos neutros sin estereotipos, encuadre y posición del sujeto siempre idénticos (solo cambia identidad/piel), mirada y expresión fijas, no añadir personas u objetos.
---

> **In English:** from one existing image, writes edit instructions for nationality and gender variants that keep framing, gaze and expression identical.

# Magnific Variant Generator — Nacionalidad y Género (a partir de imagen base)

Este skill replica un flujo distinto al de `magnific-flow-generator`: en vez de construir
un prompt completo con columnas VERDE/AZUL/morada, aquí **ya existe una imagen base**
(por ejemplo, una foto grupal generada previamente) y lo único que se genera son
**instrucciones cortas de edición** para que Magnific reemplace a un sujeto concreto
de esa imagen por una variante de nacionalidad y/o género, manteniendo todo lo demás
exactamente igual (encuadre, fondo, resto de personas, iluminación, composición).

## Qué NO hace este skill

- No genera VERDE, AZUL, morada ni el Asistente — eso es responsabilidad exclusiva
  de `magnific-flow-generator` para crear la imagen base desde cero.
- No cambia el encuadre, la composición, el fondo ni a las demás personas de la
  imagen — el único cambio permitido es el sujeto especificado.
- No inventa una imagen base nueva: siempre parte de una imagen/flow que el usuario
  ya tiene o comparte.

## Estructura de salida esperada

Las instrucciones se agrupan igual que en el flow de Magnific del usuario, por
género y por región/grupo de nacionalidades. Cada nodo lleva **una sola instrucción
corta**, con esta estructura fija:

```
Manteniendo el resto de elementos de la imagen, cambia el sujeto protagonista
fotografiado, [descripción posicional inequívoca del sujeto], y su vestimenta por
[un hombre / una mujer] [nacionalidad o rasgos] de [edad] años.
```

Ejemplo real (tal cual lo usa el usuario):
> "Manteniendo el resto de elementos de la imagen, cambia el sujeto protagonista
> fotografiado, el segundo de derecha a izquierda, y su vestimenta por un hombre
> español de 25 años."

Los grupos de nacionalidad se organizan según defina el usuario (ej. ESP-ARG-CHI,
COL-MEX, PER-EC), y cada grupo se genera dos veces: una vez en versión "Hombres" y
otra en versión "Mujeres", manteniendo la misma imagen base y el mismo sujeto
posicional en ambas.

## Tipos de composición soportados

El usuario indicará, foto a foto, qué tipo de composición está segmentando. Cada
tipo cambia ligeramente cómo se redacta la instrucción:

- **Individual dentro de grupo** (el caso ya visto): se cambia un solo sujeto
  específico de una foto con varias personas, manteniendo a todos los demás
  intactos. Usa el modo posicional o el modo de reconocimiento automático (regla 1)
  para identificar a ese único sujeto.
- **Parejas**: la foto base tiene dos sujetos. Aquí hay que aclarar con el usuario
  si el cambio aplica a **uno solo** de los dos (y cuál, con modo posicional o
  automático) o a **ambos** a la vez. Si son ambos, cada uno lleva su propia
  nacionalidad/género/edad especificados por separado dentro de la misma
  instrucción, dejando claro cuál es cuál (ej. "el sujeto de la izquierda" y "el
  sujeto de la derecha") para que no se confundan entre sí ni se mezclen sus
  atributos.
- **Grupos completos**: se cambia a más de un sujeto a la vez (por ejemplo, todo el
  grupo excepto uno, o el grupo entero). Igual que en parejas, cada sujeto afectado
  debe quedar identificado sin ambigüedad (posicional o automático) y con sus
  propios atributos (nacionalidad/género/edad) claramente asignados, uno por uno,
  dentro de la misma instrucción — nunca una instrucción genérica tipo "cambia a
  varias personas por distintas nacionalidades" sin especificar cuál es cuál.

Antes de generar, si el usuario no ha dicho qué tipo de composición es la foto que
va a segmentar, se le pregunta.

## Estructura del flow: texto completo y autosuficiente en cada uno de los 6 nodos

**Importante — lección aprendida:** se intentó separar en un nodo fijo compartido +
6 nodos variables cortos, pero esto generó resultados aleatorios/incorrectos. A
diferencia de `magnific-flow-generator` (que sí tiene un nodo Asistente real que combina
las columnas), en este flow **cada uno de los 6 generadores tiene un único campo de
texto conectado directamente**, sin nodo combinador. Por lo tanto, **cada uno de los
6 nodos debe llevar siempre el texto completo y autosuficiente**, con todas las
reglas incluidas — nunca dividir el contenido entre un nodo fijo y uno variable en
este flow concreto, aunque funcione así en el otro.

## Principio de comando directo (lección aprendida tras múltiples pruebas)

El formato que mejor funciona en la práctica es el **comando de edición corto y
directo tipo "cambia X por Y"**, no una lista de reglas ni un razonamiento paso a
paso. Motivos confirmados:
- **Los modelos de edición de imagen interpretan "cambia X por Y" de forma más
  fiable** que instrucciones estructuradas en pasos ("Paso 1: filtra... Paso 2:
  elige..."), porque no "razonan" la instrucción, solo la aplican como descripción.
- **Evitar negaciones siempre que sea posible.** Frases como "nunca elijas al más
  tapado" o "sin maquillaje llamativo" pueden hacer que el modelo preste MÁS
  atención al concepto mencionado, no menos — problema conocido en modelos de
  imagen. Mejor describir positivamente lo que sí se quiere.
- **La longitud es ruido.** Cuantas más condiciones se acumulan, más se diluye la
  instrucción principal (posición + nacionalidad + edad).
- **No intentar resolver cada fallo puntual con una regla de texto nueva** — eso fue
  lo que llevó a prompts cada vez más largos y menos efectivos que el original.
- El idioma (español vs. inglés) no fue la causa real de los fallos — el problema
  era la estructura y longitud, no el idioma. Se mantiene español por defecto.

**Plantilla por defecto (fijada tras confirmación del usuario — versión larga en
inglés con exclusiones explícitas, posición personalizada por foto):**

```
This is a localized edit on a fixed background image. The photo itself, its
framing, camera angle, zoom level, and every person, pose, and object in it are
locked and must not change in any way.

The only exception is [position of the subject in this specific photo]: change
only their identity, like a face and skin swap, to a [man/woman] of
[NATIONALITY] nationality, [appearance], [age] years old.

That subject keeps the exact same position, pose, body orientation, and facial
expression as before (smiling or neutral, whatever it originally was), and keeps
[his/her] current clothing except for minimal adjustments needed for gender.

Do not select a different subject than the one described. Do not add or remove
any person or object. Do not crop, zoom, or recompose the shot in any way.

No traditional, folkloric, or ethnically stereotypical clothing — nationality is
conveyed only through subtle, natural physical features.
```

Esta versión reestructura el prompt como una **edición localizada tipo inpainting**:
primero establece que TODA la imagen es fija (encuadre, ángulo, zoom, personas,
objetos), y luego describe el único cambio permitido como una excepción puntual —
en vez de una lista plana de restricciones que compite por atención con el resto
del texto. Sustituye a la versión anterior (lista de reglas independientes), que
seguía fallando en mantener encuadre/posición fijos pese a múltiples iteraciones.

**La expresión facial original (sonrisa, seriedad, etc.) debe mantenerse siempre,
sin importar el género o la nacionalidad aplicados.** Se ha detectado que al
cambiar nacionalidad o género, la sonrisa u otra expresión original a veces se
pierde — la frase "keeping the exact same facial expression as the original
subject" en la plantilla existe específicamente para evitar esto.

**Nunca describir un peinado, corte de pelo u otro rasgo físico fijo y específico
en la instrucción** (ej. "with a bob haircut" o "con un peinado consistente con..."
repetido igual en cada nodo). Esto ha causado que todas las variantes de un mismo
género salgan con el pelo idéntico entre sí, porque el texto literal se repite
igual en cada generación. Dejar el pelo y demás rasgos físicos sin describir
explícitamente (salvo la nacionalidad), para que cada generación tenga variación
natural.

**Excepción confirmada por el usuario:** para las variantes **ecuatoriana** y
**peruana** específicamente, sí se añade "with straight hair" — el usuario pidió
esto explícitamente para esas dos nacionalidades. No se aplica a las demás
nacionalidades (española, mexicana, etc.), solo a estas dos.

## Diversidad fenotípica dentro de una misma nacionalidad (opcional)

**Principio base:** ningún país hispanohablante tiene un fenotipo único. Todos —
España, México, Colombia, Perú, Ecuador, Argentina, Chile, etc. — tienen siglos de
mezcla entre poblaciones europeas, indígenas, africanas y de otras migraciones, así
que dentro de un mismo país conviven personas rubias, morenas, de piel clara, de
piel oscura, de pelo liso y rizado, etc. Asumir un solo fenotipo "representativo"
por país sería en sí mismo el estereotipo que llevamos toda la conversación
evitando. Ejemplos reales que hay que tener presentes: en México hay población
rubia y de piel clara (herencia europea) igual que morena; en Ecuador y Perú
también hay población rubia y de piel clara, no solo fenotipos andinos; dentro de
España, el norte (Galicia, Asturias, País Vasco) tiende a verse menos bronceado que
el sur (Andalucía) por clima y ascendencia.

Esto se maneja como **variación opcional bajo demanda**, no como un tercer eje fijo
en cada uno de los 6 nodos — añadirlo por defecto a todos los nodos volvería a meter
la complejidad que ya sabemos que perjudica los resultados. Se activa solo cuando el
usuario pide explícitamente una segunda variante, una variante distinta, o
"variedad" para una nacionalidad ya generada.

**Cómo aplicarlo:** se reutiliza el mismo texto base, añadiendo un segundo marcador
corto junto al de nacionalidad — puede ser tono de piel, color de pelo, o ambos:

```
Nationality to apply: **MEXICAN**, appearance: **FAIR SKIN, BLONDE HAIR**.
```
```
Nationality to apply: **ECUADORIAN**, appearance: **LIGHT SKIN, LIGHT BROWN HAIR**.
```
```
Nationality to apply: **SPANISH (NORTHERN REGION)**, appearance: **FAIR, LESS TANNED SKIN**.
```

**Tabla de referencia de rango fenotípico habitual por país** (orientativa, para no
improvisar cada vez — cubre el rango real, no solo el estereotipo más común; el
usuario puede pedir otra combinación si quiere):

| País/región | Variante A | Variante B | Nota |
|---|---|---|---|
| España (norte) | Fair skin, light brown hair | — | Menos bronceado que el sur |
| España (sur) | Olive skin, dark hair | Fair skin, light brown hair | Más bronceado, pero también hay tonos claros — evitar rubio muy claro/platinado para no leerse como nórdico/alemán |
| México | Fair skin, light brown hair | Medium/tan brown skin, dark hair | Ambos son igual de reales y comunes |
| Colombia | Fair skin, light brown hair | Medium brown skin, dark hair | Alta variación por región del país |
| Perú | Fair skin, light brown hair | Medium brown/olive skin, dark hair | Costa vs. sierra varía bastante |
| Ecuador | Fair skin, light brown hair | Medium brown/olive skin, dark hair | Ambos son igual de reales y comunes |
| Argentina | Fair skin, light brown hair | Olive/medium skin, dark hair | Fuerte herencia europea, alta variación |
| Chile | Fair skin, light brown hair | Olive/medium skin, dark hair | Alta variación por región del país |

**Regla dura de esta tabla: "light hair" nunca se usa solo — siempre se especifica
"light brown hair", nunca "blonde" ni "platinum blonde".** El término ambiguo
"light hair" puede interpretarse como rubio platinado, que se lee como nórdico o
alemán en vez de español/latinoamericano — se evita por completo, en cualquier
combinación de apariencia que se genere.

Esta tabla es un punto de partida para ofrecer variedad real, no una regla de que
"cada país tiene exactamente dos tipos" — si el usuario pide una combinación fuera
de la tabla (ej. "colombiano de piel oscura y pelo rizado"), se usa tal cual la
pida.

## Reglas duras (aplican SIEMPRE, sin excepción)

1. **El sujeto a cambiar se identifica siempre con posición explícita, personalizada
   para cada foto — este es el modo por defecto.** Tras varias pruebas, el modo de
   reconocimiento automático (dejar que Magnific identifique al "protagonista" con
   criterios objetivos) resultó poco fiable en la práctica, incluso con múltiples
   exclusiones explícitas. Por eso, **para cada foto nueva, se le pregunta al
   usuario cuál es la posición exacta del sujeto a cambiar** (ej. "el segundo de
   derecha a izquierda") y esa posición se usa tal cual, sin intentar generalizar a
   un criterio automático que valga para cualquier foto. Cada proyecto/foto se
   personaliza por separado.
   - **Modo posicional reforzado** (por defecto si el usuario da una posición):
     combinar la posición con al menos un rasgo visual adicional descrito en la foto
     base (color o tipo de prenda que ya lleva puesto, si el usuario lo ha
     mencionado, o un rasgo distintivo como "el único con barba", "el que sostiene
     el objeto X"). Ejemplo: no solo "el segundo de derecha a izquierda", sino "el
     segundo de derecha a izquierda, el que lleva un jersey de color oscuro y sostiene
     el material iridiscente con ambas manos". Cuantas más señales corroborantes, más
     difícil que Magnific elija mal. **Excluir explícitamente a cualquier sujeto con
     maquillaje, pintura facial o elementos visuales llamativos de color (el modo
     automático ha demostrado elegir a ese sujeto por ser el más "vistoso", aunque no
     sea el protagonista real) — declarar en la instrucción: "nunca elijas al sujeto
     con maquillaje o pintura facial de color, aunque sea el más llamativo
     visualmente."**
   - **Modo de reconocimiento automático** (cuando el usuario pide que Magnific
     identifique al sujeto más relevante, o cuando no hay una posición clara que dar):
     la instrucción debe estructurarse en DOS PASOS obligatorios, no como una lista
     única de criterios a "sopesar" (eso sigue fallando en la práctica):
     **Paso 1 — filtro de exclusión, obligatorio antes de cualquier otra cosa:**
     descarta por completo a cualquier sujeto cuyo cuerpo, cabeza o rostro esté
     parcialmente fuera del encuadre o cortado por cualquier borde de la imagen, y
     descarta también a cualquier sujeto que esté de espaldas o sin el rostro
     visible — salvo que sea el único sujeto presente en toda la foto. Además, el
     sujeto elegido debe ser el que tenga **mayor porción visible de su cuerpo y
     rostro entre todos los presentes** — nunca el más tapado u oculto detrás de
     otras personas u objetos. Declarar esto en ambos sentidos explícitamente:
     "elige al sujeto MÁS visible, NUNCA al más tapado u oculto." Además, **la
     elección nunca se basa en qué tan llamativo, colorido o vistoso sea un sujeto
     visualmente** — un sujeto con colores, texturas o elementos visuales
     llamativos no es automáticamente el protagonista solo por atraer la mirada;
     la elección se basa únicamente en los criterios objetivos del Paso 2 (nitidez,
     iluminación del rostro, centrado, tamaño), nunca en qué tan "vistoso" resulte a
     simple vista. Estos descartes son
     absolutos y se aplican ANTES de mirar cualquier otra cosa; un sujeto cortado o
     de espaldas queda fuera de la elección sin excepción, sin importar si tiene
     mejor luz, nitidez o posición que los demás.
     **Paso 2 — entre los candidatos que sí pasaron el filtro:** elige según, en este
     orden: (1) mayor nitidez/enfoque, (2) mayor iluminación directa sobre su rostro,
     (3) posición más centrada o dominante en el encuadre, (4) mayor tamaño relativo
     respecto a los demás sujetos.
     La instrucción debe declarar explícitamente ambos pasos como pasos separados y
     secuenciales, no como una lista plana de criterios igual de importantes.
   En ambos modos, si el usuario no ha aclarado qué modo prefiere para una foto
   nueva, se le pregunta antes de asumir. Si después de aplicar esto el sujeto
   elegido sigue siendo incorrecto en la práctica, hay que añadir aún más señales
   corroborantes específicas de esa foto (nunca reducir a una sola referencia de
   nuevo) y preguntar al usuario qué otros rasgos visuales distinguen a ese sujeto.
2. **Vestimenta, rasgos, piel y peinado siempre neutros y contemporáneos, nunca
   trajes típicos, folclóricos ni estereotipos étnicos o raciales — pero SIN
   prescribir una prenda fija idéntica en todas las variantes.** La instrucción no
   debe inventar ni describir una prenda concreta nueva (ej. "un jersey de punto
   fino"), porque eso viste a todos los sujetos igual entre variantes distintas. En
   su lugar, la regla es: **mantener la vestimenta que el sujeto ya lleva puesta en
   la imagen original**, sin cambiarla ni describirla de nuevo — solo ajustarla lo
   mínimo necesario para que sea coherente con el nuevo género si el corte original
   era marcadamente de un género (ej. si la prenda original es un vestido y el nuevo
   sujeto es hombre, adaptar a una prenda equivalente en formalidad y color, sin
   inventar un estilo distinto al que ya tenía la escena). Además, incluir siempre
   la lista de exclusión de estereotipos: "sin vestimenta folclórica, sin trajes
   típicos ni tradicionales, sin patrones textiles étnicos, sin accesorios étnicos o
   religiosos estereotípicos, sin rasgos faciales exagerados o caricaturizados, con
   un tono de piel natural sin acentuar artificialmente." La nacionalidad se
   comunica únicamente a través de rasgos físicos generales y naturales muy sutiles,
   nunca mediante vestimenta, objetos, accesorios, poses o expresiones
   estereotípicas. Mantener siempre "rasgos faciales no hegemónicos" como criterio,
   igual que en
   `magnific-flow-generator`.
3. **Al cambiar de género, se debe sustituir el sujeto por completo, sin dejar
   ningún residuo del género anterior.** La instrucción debe declarar explícitamente
   que se reemplaza tanto la persona como TODOS sus elementos asociados: corte y
   largo de pelo, silueta y corte de la ropa, accesorios, calzado — no solo "cambia
   el género" de forma genérica, porque eso tiende a dejar mezclas (ej. cuerpo
   masculino con pelo largo femenino, o viceversa). Frase recomendada a incluir
   siempre: "sustituyendo por completo su vestimenta, corte de pelo y accesorios,
   sin dejar ningún elemento del sujeto anterior."
4. **El número total de personas y objetos en la imagen debe mantenerse
   exactamente igual — nunca se añade ni se elimina ningún sujeto NI ningún
   objeto.** Se ha detectado que a veces el generador añade una persona u objeto
   nuevo, o elimina alguno existente, además de aplicar el cambio pedido. La
   instrucción debe declarar explícitamente: "the number of people and objects in
   the image must be identical to the original, without adding or removing
   anything — only the identified subject is replaced, everyone and everything
   else remains present and unaltered."
5. **La posición del sujeto principal nunca cambia — solo cambia su apariencia
   ("piel"/identidad), como un cambio de skin, no de composición.** El sujeto debe
   quedar exactamente en la misma posición, pose, encuadre y proporción que tenía
   el sujeto original; lo único que se reemplaza es su apariencia (nacionalidad,
   género, tono de piel). La instrucción debe declarar esto explícitamente: "the
   subject's position, pose, and framing must remain exactly as in the original
   photo — only their identity/appearance changes, like a skin swap, never their
   position or the composition of the scene."
6. **El encuadre y el zoom de la imagen COMPLETA deben quedar idénticos al
   original — nunca se agranda, recorta, hace zoom in/out, ni cambia el ángulo de
   cámara de la foto entera.** Esto es distinto de la regla 5 (posición del
   sujeto): aquí se trata del encuadre general de toda la imagen, que debe
   permanecer exactamente igual en cada píxel de composición, solo cambiando la
   identidad del sujeto reemplazado. Se ha detectado que el generador a veces
   "hace zoom" o recorta la imagen al aplicar el cambio — esto nunca debe pasar.
   La instrucción debe declararlo explícitamente: "the overall image framing,
   zoom level, and camera angle must remain pixel-for-pixel identical to the
   original photo — do not crop, zoom in, zoom out, or change the composition of
   the scene in any way."
7. **La dirección de la mirada debe quedar exactamente igual que en la foto
   original.** Se ha detectado que al cambiar nacionalidad/género, los ojos a
   veces cambian de dirección o quedan con "mirada perdida". La instrucción debe
   declararlo explícitamente: "the eyes must keep looking in the exact same
   direction as in the original photo, at the exact same point, with no change in
   gaze direction."
8. **La complexión corporal debe diferenciarse sutilmente entre la variante
   hombre y la variante mujer, sin cambiar la posición ni el tamaño del sujeto en
   el encuadre.** Se ha detectado que ambos géneros a veces salen con un cuerpo
   demasiado similar/ambiguo. La instrucción debe incluir una frase distinta por
   género: "Give the subject a natural, subtly masculine build consistent with
   the pose..." para hombre, o "...subtly feminine build..." para mujer — siempre
   aclarando "without changing its position or size in the frame" para no romper
   la regla 6 (encuadre fijo).
9. **El corte/silueta de la ropa se puede ajustar levemente por género (para que
   no se vea "masculinizada" en variantes de mujer o viceversa), pero el color
   puede variar entre nacionalidades — nunca fijo a un solo color por defecto.**
   Dos ejes distintos, no confundirlos:
   - **Corte por género**: mantener la misma prenda base, pero con un corte que se
     lea natural para el género de la variante (ej. blazer más entallado para
     mujer). Nunca cambiar el tipo de prenda (de blazer a vestido, etc.).
   - **Color por nacionalidad**: el color de la prenda puede variar entre
     nacionalidades para dar variedad visual entre variantes — usando una paleta
     de colores profesionales neutros (azul marino, gris carbón, burdeos, verde
     bosque, camel, negro), rotando entre proyectos para que no siempre sea el
     mismo color por defecto. El color NUNCA se elige por asociarlo a un país
     (ej. no usar rojo/verde/blanco solo porque son los colores de una bandera) —
     es una variación estética neutra, no una referencia nacional. **En el widget,
     el color se selecciona aleatoriamente de la paleta al cargar (no fijo en
     "azul marino" por defecto), con un botón "Otro color" para volver a
     aleatorizarlo manualmente si el usuario quiere probar otro.**
10. **Edad por defecto entre 20 y 45 años**, salvo que el usuario pida otra cosa
   (coherente con la regla de edad de `magnific-flow-generator`).
11. **Todo el texto se entrega en español**, siguiendo el mismo criterio de
   `magnific-flow-generator`.
12. **Entregar siempre el bloque completo de instrucciones agrupado**, nunca una
   instrucción aislada, salvo que el usuario pida explícitamente una sola.
13. **La palabra de nacionalidad/país se escribe UNA SOLA VEZ, dentro de una frase
   corta pero gramaticalmente completa al principio del texto** — nunca como una
   palabra suelta sin verbo ni contexto, porque el generador podría no interpretarla
   como instrucción de nacionalidad si no está integrada en una oración real. Formato
   fijo: "Nacionalidad a aplicar: **[PAÍS]**." como primera frase del bloque — **solo
   la palabra del país va en negrita**, el resto de la frase ("Nacionalidad a
   aplicar:") va en texto normal, sin negrita. Ejemplo: "Nacionalidad a aplicar:
   **COLOMBIANA**." El resto del texto nunca vuelve a escribir la nacionalidad en
   palabras: se refiere a ella como "esa nacionalidad" o "la nacionalidad indicada
   arriba", para que el usuario solo tenga que editar una única palabra por nodo.
8. **Los países que comparten el mismo registro/grupo usan exactamente el mismo
   texto base, cambiando ÚNICAMENTE la palabra de nacionalidad marcada (regla 7).**
   No se varía la descripción de vestimenta, peinado ni ningún otro elemento entre
   países del mismo grupo (ej. México, Colombia, Ecuador, Perú comparten el mismo
   texto) — así el usuario puede cambiar la nacionalidad a mano de forma inmediata
   sin tener que revisar si el resto del párrafo también cambió. Distintos textos
   base solo se justifican si el usuario pide explícitamente variar otra cosa (ej.
   una prenda distinta), nunca por el simple hecho de que el país cambie.

## Entrega por defecto: SIEMPRE el widget de botones, nunca solo texto

**El usuario confirmó que quiere ver siempre el generador interactivo (Visualizer),
no bloques de texto planos, salvo que pida explícitamente "solo el texto" o
similar.** Esto aplica en cada ocasión que se identifica el sujeto de una foto, sin
que el usuario tenga que pedir "los botones" cada vez.

Flujo por defecto tras identificar el sujeto:
1. Se abre el generador (`visualize:show_widget`, módulo `interactive`) con el
   campo "¿Cuál de los sujetos quieres cambiar?" **pre-rellenado** con la
   descripción exacta del sujeto que Claude identificó en la imagen (posición,
   pelo, ropa, qué lo distingue).
2. El resto de los campos (sector, tono de piel, edad) quedan con sus valores por
   defecto para que el usuario los ajuste con clics.
3. Solo si el usuario pide explícitamente texto plano (ej. "dame el texto
   directo", "sin botones"), se entrega en bloques de texto como se hacía antes.

## Alcance de los cambios: puntual vs. permanente

Cuando el usuario pide un ajuste mientras trabaja en una imagen concreta, el cambio
es **puntual a esa imagen por defecto** — se aplica solo al widget/prompt que se
está generando en ese momento, y no se guarda en la plantilla general ni en la
skill. Ejemplos de cambios puntuales: "para esta foto, agrega que lleve gafas",
"en esta usa 30 años en vez de 25".

El cambio se vuelve **permanente** (se edita la plantilla fija de la skill, afecta
a todas las fotos futuras) solo cuando el usuario lo pide explícitamente con
lenguaje que indique alcance general — palabras como "siempre", "en todas",
"guárdalo", "que sea la regla de ahora en adelante", o cuando confirma que sí
quiere aplicarlo de forma general tras preguntárselo.

**Si no está claro si el usuario quiere un cambio puntual o permanente, se
pregunta antes de tocar la plantilla fija** — no se asume alcance general por
defecto, porque eso fue justo lo que generó prompts cada vez más largos e
inconsistentes anteriormente en este proyecto. Ejemplo de cómo preguntar: "¿esto
es solo para esta foto, o lo dejamos fijo para todas las siguientes también?"

## Flujo de trabajo paso a paso

1. **El usuario sube la imagen de referencia real** (la que usará el flow de
   Magnific para generar las variantes). Claude la analiza directamente — no asume
   ni pregunta la posición del sujeto, la observa en la imagen y describe con
   precisión dónde está (ej. "el segundo de derecha a izquierda", "el que está más
   al centro con jersey oscuro"), verificando que no esté cortado, de espaldas, ni
   sea el más tapado por otros sujetos.
2. **Confirmar los grupos de nacionalidad/región y las edades** que se van a usar,
   si no se especifican ya.
3. **Generar las instrucciones** usando la plantilla por defecto ya fijada
   (versión larga en inglés con exclusiones), rellenando la posición del sujeto con
   lo que Claude observó directamente en la imagen subida — nunca con una posición
   genérica o supuesta.
4. **Entregar el bloque completo**, agrupado por género y nacionalidad, listo para
   copiar/pegar en cada nodo correspondiente del flow de Magnific.
5. Si el usuario sube una imagen nueva para otro flow, se repite el análisis desde
   cero — cada imagen tiene su propia posición de sujeto, nunca se reutiliza la
   posición de una imagen anterior.

## Ejemplo de salida completa (formato de referencia)

```
GRUPOS DE NACIONALIDADES — HOMBRES

ESP-ARG-CHI:
Manteniendo el resto de elementos de la imagen, cambia el sujeto protagonista
fotografiado, el segundo de derecha a izquierda, y su vestimenta por un hombre
español de 25 años, sustituyendo por completo su vestimenta, corte de pelo y
accesorios, sin dejar ningún elemento del sujeto anterior.

COL-MEX:
Manteniendo el resto de elementos de la imagen, cambia el sujeto protagonista
fotografiado, el segundo de derecha a izquierda, y su vestimenta por un hombre
de rasgos colombianos de 25 años, sustituyendo por completo su vestimenta, corte
de pelo y accesorios, sin dejar ningún elemento del sujeto anterior.

PER-EC:
Manteniendo el resto de elementos de la imagen, cambia el sujeto protagonista
fotografiado, el segundo de derecha a izquierda, y su vestimenta por un hombre
de rasgos peruanos de 25 años, sustituyendo por completo su vestimenta, corte
de pelo y accesorios, sin dejar ningún elemento del sujeto anterior.

GRUPOS DE NACIONALIDADES — MUJERES

ESP-ARG-CHI:
Manteniendo el resto de elementos de la imagen, cambia el sujeto protagonista
fotografiado, el segundo de derecha a izquierda, y su vestimenta por una mujer
española de 25 años, sustituyendo por completo su vestimenta, corte de pelo y
accesorios, sin dejar ningún elemento del sujeto anterior.

COL-MEX:
Manteniendo el resto de elementos de la imagen, cambia el sujeto protagonista
fotografiado, el segundo de derecha a izquierda, y vestimenta por una mujer de
rasgos colombianos de 25 años, sustituyendo por completo su vestimenta, corte de
pelo y accesorios, sin dejar ningún elemento del sujeto anterior.

PER-EC:
Manteniendo el resto de elementos de la imagen, cambia el sujeto protagonista
fotografiado, el segundo de derecha a izquierda, y su vestimenta por una mujer
de rasgos peruanos de 25 años, sustituyendo por completo su vestimenta, corte de
pelo y accesorios, sin dejar ningún elemento del sujeto anterior.
```
