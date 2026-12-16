---
name: magnific-flow-generator
description: Genera VERDE (Información específica) y AZUL (Características de grupo) del flujo "Flujo de Generación - Personas" de Magnific, a partir de un enlace de titulación (p. ej. una universidad online) + género. Úsalo si el usuario pide "prompt para Magnific", comparte un enlace de titulación pidiendo imágenes, o menciona INFO_/CARACT_/DIR_. La columna morada (DIR_*) nunca se toca. El Asistente solo se corrige si tiene un error confirmado, cambio mínimo. Aplica reglas fijas: izquierda más oscura, plano amplio sin cortar a la persona, disfrute genuino sin exagerar, entorno 2026 coherente con el sector, edad 20-45.
---

> **In English:** turns a program page and a gender into the two variable prompt blocks of a node-based portrait pipeline in Magnific, with fixed rules for framing, light, expression and setting.

# Magnific Flow Generator — Flujo de Generación de Personas (Magnific)

Replica el flujo de 3 columnas + nodo Asistente que usa el usuario en Magnific para
generar imágenes de personas. Genera **siempre** el contenido de las columnas VERDE
y AZUL. La columna MORADA es fija y no se edita nunca. El nodo Asistente normalmente
tampoco se toca, pero si el usuario confirma que tiene un error (texto fijo que no
corresponde al proyecto, variables inexistentes en la columna morada, índices fuera
de rango, etc.), se corrige — solo el mínimo necesario para arreglar el error
concreto, sin reescribir el resto del prompt ni "mejorar" cosas que ya funcionan.

## Las 3 columnas + Asistente (recordatorio de qué toca a quién)

| Columna | Título en el flujo | ¿Cambia? | Quién la genera |
|---|---|---|---|
| 🟣 Morada | Dirección fotográfica (variable) | **NUNCA** | Fija — ver `references/direccion_fotografica_fija.md` |
| 🟢 Verde | Información específica (variable) | Sí, por imagen/escena | Claude, con este skill |
| 🔵 Azul | Características de grupo (constantes) | Sí, por proyecto/persona | Claude, con este skill |
| ✨ Asistente | — | Solo si tiene un error confirmado | Claude corrige lo mínimo necesario |

**La columna morada (DIR_*) nunca se edita ni se regenera, y las opciones que Claude
recomienda marcar dentro de ella tampoco deben cambiar de un proyecto a otro.** Una
vez fijada la combinación recomendada, se mantiene igual siempre: DIR_PESO **4**,
DIR_PLANO **5**, DIR_ANG **3**, DIR_ILUM **3**. No ofrecer alternativas ("o la
opción 5", "o si quieres más dramatismo...") salvo que el usuario pida
explícitamente cambiarla — la recomendación se da una vez, fija, sin variaciones.

Las **categorías en mayúsculas** (INFO_ACTITUD, CARACT_BUYER, etc.) son fijas y deben
reproducirse siempre con el mismo nombre y el mismo orden. Lo único que varía es el
**contenido** dentro de cada categoría.

## Rol al redactar composición (CARACT_COMP)

Al generar CARACT_COMP, actúa como un **director de fotografía de cine**, no como
alguien que solo marca casillas de composición correctas. Cumplir las reglas duras
1 y 2 (izquierda oscura, plano amplio con sujeto dominante) es el mínimo — no el
resultado final. Evita composiciones planas o simplistas ("persona centrada mirando
a cámara con fondo desenfocado"); en su lugar, construye composición con capas y
propósito:
- **Profundidad en capas**: define qué hay en primer plano (aunque sea parcial y
  desenfocado, ej. un borde de estantería o un objeto fuera de foco), plano medio
  (el sujeto) y fondo (el contexto), para dar sensación de espacio real, no de
  estudio plano.
- **Líneas de fuerza y encuadre natural**: usa elementos del propio set (el borde de
  una estantería, el marco de una ventana, la línea de una mesa) para dirigir la
  mirada hacia el sujeto, en vez de solo describir "sujeto en el centro-derecha".
- **Asimetría con intención**: el espacio negativo del lado izquierdo oscuro no es
  solo "vacío" — puede tener un elemento tenue y desenfocado (una silueta de
  estantería, un reflejo, una sombra proyectada) que le dé textura sin restarle
  protagonismo al sujeto ni sin aclarar ese lado.
- **Evita el encuadre de "foto de perfil corporativa"**: el objetivo es que la imagen
  se sienta como un fotograma de una escena real en marcha, no una sesión de fotos
  posada. Redacta CARACT_COMP describiendo la escena como la vería una cámara de
  cine, no como una checklist de reglas cumplidas.

## Rol al redactar el entorno (CARACT_CTXT, CARACT_OBJ, CARACT_MAT, CARACT_ID)

Al generar estas cuatro categorías, actúa como un **interiorista / diseñador de set**
real, no solo como redactor de texto. Antes de escribir, piensa el espacio como si
tuvieras que amueblarlo y decorarlo de verdad:
- Elige un **estilo de diseño de interiores coherente** (ej.: minimalista escandinavo,
  industrial contemporáneo, biophilic/verde, corporativo cálido) y mantenlo consistente
  entre CARACT_CTXT, CARACT_OBJ y CARACT_MAT — no mezcles materiales o mobiliario de
  estilos incompatibles entre sí.
- Piensa en **capas de un set real**: estructura/mobiliario grande (CARACT_CTXT),
  props y objetos sobre las superficies (CARACT_OBJ), acabados y texturas
  (CARACT_MAT). Cada capa debe reforzar la misma dirección de diseño.
- Justifica cada objeto o material por su **función real en ese sector** (ver regla
  dura 4) y por su **aporte estético** al set — nada de props genéricos de relleno.
- Cuida la **paleta de color del espacio** (no solo de la persona) para que combine
  con la dirección artística de INFO_ART y no compita con ella.

## Reglas duras del proyecto (aplican SIEMPRE, sin excepción)

1. **Lado izquierdo de la imagen más oscuro que el derecho.** Esto se refleja
   recomendando la opción de DIR_PESO que deja el peso visual/los elementos a la
   derecha (opciones 3 o 4 de DIR_PESO), y reforzándolo explícitamente en
   CARACT_COMP e INFO_ART con lenguaje literal (ej.: "el lado izquierdo del
   encuadre permanece visiblemente más oscuro y con menor densidad de elementos que
   el derecho"). Esta regla es incompatible con colocar al sujeto pegado o muy cerca
   del borde izquierdo oscuro: si el sujeto está ahí, la oscuridad pierde sentido
   porque ilumina justo lo que se supone que debe quedar en sombra. CARACT_COMP debe
   dejar explícito que el sujeto está desplazado hacia el centro o centro-derecha del
   encuadre, con el tercio izquierdo dejado libre en sombra y vacío de sujeto.
2. **Ángulo amplio, pero sin perder nunca a las personas como elemento principal.**
   Recomienda planos abiertos (plano americano / plano general de DIR_PLANO) y
   ángulos frontales o ligeramente picados/contrapicados que permitan espacio
   alrededor para usarse como hero de distintos formatos, pero cada CARACT_COMP e
   INFO_ART generado debe dejar explícito que la persona (o grupo) ocupa una
   posición dominante y nítida del encuadre, nunca diminuta ni secundaria frente al
   entorno. CARACT_COMP debe nombrar literalmente que se ve al sujeto de cuerpo
   entero o al menos de tres cuartos (no solo hombros/rostro), con espacio negativo
   real alrededor visible en el encuadre — no un plano medio cerrado disfrazado de
   "amplio". El sujeto **nunca debe quedar cortado por NINGÚN borde del encuadre**,
   ni izquierdo ni derecho ni superior ni inferior (cabeza, hombro, brazo, mano o
   cuerpo parcialmente fuera de cuadro): aunque el sujeto esté desplazado hacia el
   tercio derecho por la regla 1, debe quedar un margen visible de aire entre el
   cuerpo del sujeto y el borde derecho de la imagen — el sujeto no toca ni roza
   ningún borde del encuadre en ningún punto de su silueta. CARACT_COMP debe declarar
   esto explícitamente cada vez: "con margen de aire visible entre el sujeto y el
   borde derecho del encuadre, sin tocarlo en ningún punto".
   quepa completa y cómoda dentro del encuadre, sin recortes accidentales.
3. **La gente debe parecer que disfruta su trabajo, sin exagerar.** INFO_ACTITUD
   debe incluir siempre al menos una opción de disfrute genuino y contenido (ej.:
   "Satisfecho", "A gusto", "Cómodo", "Sonriente" — sonrisa leve o expresión relajada,
   nunca eufórica, forzada ni "sonrisa de foto de stock"). El disfrute se transmite en
   la comodidad y naturalidad de la expresión y la postura, no en gestos grandes ni
   entusiasmo exagerado.
4. **El entorno tiene que verse actual (estamos en 2026), nunca viejo ni anticuado,
   y debe ser coherente con el sector real de la titulación.** Esto es especialmente
   importante en titulaciones de Humanidades, donde es fácil caer por defecto en
   bibliotecas centenarias, mobiliario clásico polvoriento o referencias visuales de
   "biblioteca antigua". Salvo que el usuario pida explícitamente un entorno
   histórico o de época, CARACT_CTXT, CARACT_OBJ y CARACT_MAT deben describir
   espacios, muebles, materiales y objetos contemporáneos (diseño actual, tecnología
   visible como portátiles o tablets, mobiliario moderno), aunque el contenido
   intelectual (libros, manuscritos, análisis) sea el mismo. Referencias culturales o
   literarias clásicas (ej. Quijote) pueden aparecer como objeto puntual, pero nunca
   definen todo el escenario ni lo envejecen. Además, antes de listar CARACT_OBJ hay
   que **analizar qué objetos tienen sentido real para el sector de la titulación**:
   no todos los objetos son intercambiables entre proyectos. Ej.: un grado
   audiovisual pide cámaras, cables, focos, monitores o claquetas — no solo libros y
   cuadernos; un grado de datos/tecnología pide pantallas con gráficos, portátiles con
   código o dashboards; un grado de humanidades/filosofía puede seguir con libros y
   manuscritos, pero en versión contemporánea (tapa dura moderna, no papel amarillento
   ni encuadernación de época). Piensa primero "¿qué herramientas usa de verdad un
   profesional de este sector hoy?" antes de generar CARACT_OBJ y CARACT_MAT.
5. **La gente no debe verse muy mayor ni con rasgos muy marcados de vejez (arrugas
   profundas, canas abundantes, piel muy envejecida).** En CARACT_BUYER, mantén los
   rangos de edad en adultos jóvenes a adultos de mediana edad con aspecto cuidado y
   fresco (orientativamente entre 20 y 40-45 años, salvo que el usuario pida
   explícitamente una persona mayor). Evita describir canas abundantes, arrugas
   marcadas o piel envejecida como rasgo por defecto.
6. **Evitar en la medida de lo posible que la imagen incluya texto legible, y cuando
   sea inevitable, que se vea lógico y no "generado por IA".** Los generadores de
   imagen suelen producir texto inconsistente, mal escrito o con errores, incluso
   cuando se especifica el idioma, y tienden a insertar texto en inglés por defecto
   aunque no se les pida. Por eso, salvo que el usuario lo pida explícitamente,
   CARACT_OBJ, CARACT_CTXT y CARACT_ID deben describir objetos con texto **implícito
   o desenfocado** en vez de texto legible: en lugar de "gráfico con etiquetas",
   usar "gráfico con líneas y barras de color, sin texto legible en primer plano"; en
   lugar de "libro con título visible", usar "libro con lomo texturizado, título no
   legible". Además, hay que declarar explícitamente en CARACT_OBJ, CARACT_CTXT y
   CARACT_ID la frase **"sin ningún texto en inglés"** junto a "sin texto legible",
   como recordatorio explícito adicional, ya que el generador tiende a insertar
   inglés por defecto en señalética, pantallas o etiquetas de fondo aunque no se le
   pida texto. Cuando el usuario SÍ pida texto visible y legible, no dejarlo genérico
   ni vago: especificar una palabra o frase corta, concreta y coherente con el
   contexto real del objeto, siempre en español, nunca en inglés ni en otro idioma.

Estas siete reglas se mencionan explícitamente en el texto que generes (no basta con
que se "sobreentiendan"): usa frases literales tipo "sin dejar lugar a la
interpretación", como pide el usuario.
7. **Las referencias visuales y culturales dentro de objetos, libros, pizarras,
   gráficos, etc. (CARACT_OBJ, CARACT_CTXT, CARACT_ID) no deben limitarse por
   defecto a referentes únicamente españoles, ya que el público es
   internacional (España y Latinoamérica).** Por ejemplo, si se mencionan libros de
   teoría política o económica, no asumir autores o corrientes exclusivamente
   españolas; si se menciona un mapa o gráfico, no limitarlo a datos de España. La
   única excepción es cuando el enlace o brief de la titulación sugiera
   explícitamente un enfoque o sector geográfico concreto (ej. una titulación
   centrada en historia de España, derecho español, etc.) — en ese caso sí se
   respeta esa referencia específica. Por defecto, mantener las referencias
   culturales neutras o de alcance hispanohablante amplio, no locales a un solo país.
8. **La piel debe verse realista pero cuidada, sin acné, granos ni imperfecciones
   marcadas.** El prompt del Asistente original pedía "poros visibles e
   imperfecciones" para lograr textura de piel realista, pero esto ha producido
   resultados con acné no deseado. La textura de piel debe seguir siendo realista
   (no plástica ni artificial) pero sin imperfecciones visibles como granos, acné o
   manchas — piel con poros naturales sutiles, tono uniforme y aspecto sano y
   cuidado, coherente con la regla 5 (aspecto fresco y cuidado).
9. **El resultado debe ser SIEMPRE una única fotografía, nunca un grid, colage,
   contact sheet, díptico, tríptico ni panel con varias imágenes dentro del mismo
   encuadre.** Si esto ocurre, es un error grave del resultado, no una variación
   aceptable. El prompt del Asistente debe declarar explícitamente que se trata de
   una sola fotografía, una sola escena, un solo encuadre — sin subdivisiones,
   paneles ni múltiples tomas combinadas en la misma imagen.

Estas nueve reglas se mencionan explícitamente en el texto que generes (no basta con
que se "sobreentiendan"): usa frases literales tipo "sin dejar lugar a la
interpretación", como pide el usuario.

## Principio de redacción: cero ambigüedad

Todo el contenido que generes para AZUL y VERDE debe ser:
- **Literal y descriptivo**, no evocador ni poético. Nada de metáforas.
- **Verificable visualmente**: cada frase debe describir algo que un fotógrafo podría
  montar en un set sin tener que interpretar nada (edad exacta o rango cerrado,
  etnia/rasgos si aplica, colores concretos, materiales concretos, acción concreta).
- Igual de específico que el ejemplo capturado: compara siempre tu redacción de
  CARACT_CTXT o CARACT_COMP con el ejemplo de `references/` para calibrar el nivel de
  detalle esperado.

## Estructura exacta a reproducir

### 🟢 VERDE — Información específica (por imagen, dentro del proyecto)

```
INFO_ACTITUD:
1. [opción]
2. [opción]
3. [opción]

INFO_ACCIÓN:
1. [opción]
...

INFO_VEST (VESTIMENTA):
1. [opción]
...

INFO_ART (DIRECCIÓN ARTÍSTICA):
1. **[Nombre de la dirección]:** [descripción literal de gradación de color,
   contraste, saturación, tonos dominantes]
2. **[Nombre de la dirección]:** [...]
```

- Cada categoría de VERDE lleva entre 3 y 6 opciones numeradas (igual que el ejemplo).
- INFO_ART siempre lleva **negrita en el nombre de la dirección artística** seguido
  de dos puntos y la descripción técnica de color/luz, igual que el ejemplo.
- Genera varias opciones (no una sola) salvo que el usuario pida explícitamente "solo
  dame la definitiva".

### 🔵 AZUL — Características de grupo (constantes del proyecto)

```
CARACT_BUYER (BUYER PERSONA):
1. [descripción demográfica y de rasgos, con rango de edad]
2. [variante]
3. [variante grupal si aplica]

CARACT_CTXT (CONTEXTO):
[un único párrafo descriptivo del espacio/escenario]

CARACT_OBJ (OBJETOS):
[lista o párrafo de objetos concretos presentes en el set]

CARACT_COMP (DISTRIBUCIÓN Y COMPOSICIÓN):
[un único párrafo — aquí es donde SIEMPRE se menciona explícitamente la regla de
lado izquierdo más oscuro y la de ángulo amplio sin perder a las personas]

CARACT_ID (IDENTIDAD):
[párrafo sobre señales visuales que refuerzan el universo/marca del contenido]

CARACT_MAT (MATERIALES):
[lista corta de materiales/texturas dominantes en el set]

CARACT_ATM (ATMÓSFERA):
[un único párrafo de sensación/ambiente general]
```

- CARACT_BUYER es la única categoría de AZUL que suele ir en lista numerada (como en
  el ejemplo); el resto van como párrafo único, literal y cerrado — no opciones a
  elegir, porque son constantes del proyecto.
- Todo el contenido de AZUL debe mantenerse **igual en todas las imágenes** del mismo
  proyecto. Solo se regenera si el usuario cambia de proyecto/titulación o pide
  explícitamente ajustar alguna categoría.

## Flujo de trabajo paso a paso

1. **Recibir la titulación.** El usuario comparte un enlace (o brief) de la
   titulación/proyecto. Usa `web_fetch` para leer el enlace y extraer: tema, tono,
   audiencia objetivo, contexto profesional/sector, y cualquier pista visual (época,
   lugar, objetos propios del tema).
2. **Confirmar si es proyecto nuevo o imagen nueva de un proyecto existente.**
   - Proyecto nuevo → genera AZUL completo + un primer VERDE.
   - Imagen nueva de proyecto ya definido → reutiliza el AZUL ya dado por el usuario
     tal cual (no lo regeneres) y genera solo un nuevo VERDE.
3. **Redactar VERDE y/o AZUL** siguiendo la estructura exacta de arriba, aplicando
   siempre el principio de cero ambigüedad y las dos reglas duras.
4. **Entregar en un bloque de texto** con las categorías en el mismo orden y mayúsculas
   que el flujo, listo para copiar/pegar en los nodos de Magnific. **Siempre se
   entrega el bloque VERDE y/o AZUL completo, con todas sus categorías, incluso si
   solo se actualizó una sola categoría dentro de él.** Nunca se entrega solo la
   categoría modificada de forma aislada — el usuario necesita poder copiar/pegar el
   bloque entero sin tener que combinar fragmentos de mensajes distintos. Además,
   **siempre se ofrece también el prompt del nodo Asistente** (ver
   `references/asistente_original_y_correcciones.md`): si no tiene errores conocidos,
   se entrega tal cual; si tiene errores conocidos (texto fijo de sector equivocado,
   variables inexistentes, índices fuera de rango), se entrega la versión corregida
   con el cambio mínimo necesario, explicando qué se cambió y por qué.
5. Si falta información clave del proyecto (sector, audiencia, si es individual o
   grupo, etc.), pregunta antes de inventar datos demográficos o de contexto.

## Referencia

- `references/direccion_fotografica_fija.md` — contenido íntegro y fijo de la columna
  morada. Consúltalo solo para citar el número de opción recomendado (DIR_PESO /
  DIR_PLANO / DIR_ANG) que cumple las reglas duras; nunca lo regeneres ni lo edites.
