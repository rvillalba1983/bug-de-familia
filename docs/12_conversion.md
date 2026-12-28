# Conversión

Todo lo visible se puede convertir en una pieza para tu cuerpo, incluidos los personajes inmovilizados o derrotados. **La conversión nunca falla; tu conocimiento decide su calidad.** Puede hacerse en cualquier lugar y el objeto convertido desaparece del mapa.

## Flujo
1. Eliges un objeto o enemigo visible.
2. Defines el objetivo.
3. El tiempo se para y respondes dos preguntas, con cinco segundos cada una (opción múltiple o verdadero/falso).
4. Se genera la pieza: acertar todo y rápido da más probabilidad de mejores características.

## Generación de la pieza
- **El material manda:** una silla de madera da una pieza con propiedades de madera. Cada material abre solo su grupo de propiedades.
- **El objetivo manda:** el objetivo elegido abre su grupo de acciones posibles.
- Catálogo total: 50 propiedades y 100 acciones. Cada tipo de objeto solo puede tener unas pocas.
- Estadísticas aleatorias dentro de esos límites y nunca reveladas. Sí se ve el nivel general de la pieza, de 1 a 5 (9-nov).
- Las IA son el medio principal para presentar información sobre las piezas.

## Preguntas
Sobre la historia del juego y sobre cómo superar niveles, con preguntas trampa y de humor. Según su personalidad, una IA puede ayudarte a responder o sabotearte. Si fallas muchas, el juego puede increparte.

## Verificación
Las preguntas de conversión también sirven para verificar información: tras responder, el juego confirma claramente si un dato era cierto o falso.

## Materiales (solo futuristas o experimentales)
| Material | Efecto |
|---|---|
| Nanoacero vivo | Se repara solo, pero muy despacio |
| Cristal de plasma | Corta mucho, se agrieta con golpes |
| Gel de memoria | Recuerda formas y absorbe impactos |
| Fibra fotónica | Dobla la luz, ayuda a ser invisible |
| Aleación magnética | Atrae o repele metal |
| Biocerámica alien | Dura, pero se pudre con la humedad |
| Polímero de antimateria inestable | Muy potente, puede explotar |
| Madera fósil cuántica | Pesa casi nada, a veces "parpadea" |

Los caídos en batalla dan materiales propios de su raza.

## Objetivos (uno por pieza)
| Objetivo | Ejemplos |
|---|---|
| Arma cuerpo a cuerpo | |
| Arma a distancia | |
| Velocidad | |
| Visión | |
| Sigilo | Pasos mudos, camuflaje |
| Movilidad | Salto, escalar paredes, rodar como bola |
| Defensa | Escudo, resistencia al ácido o al fuego |
| Sentidos | Oído, olfato animal, ver calor |
| Hackeo | Abrir puertas, cegar cámaras, confundir drones |
| Señuelo | Ruido, hologramas, dejar un clon |
| Disfraz | Que los enemigos te tomen por uno de ellos |
| Comunicación | Hablar con animales o con aliens |
| Ancla | Gancho, pegarte a techos, arrastrar objetos |
| Caos | Hacer que los enemigos peleen entre sí |

Pendiente: catálogos completos y compatibilidades (P-02).

## Piezas raras y con opinión
Las reglas están en `adr/0069-piezas-raras-y-con-opinion.md`; los datos, en
`data/conversion/rare_pieces.json` y `data/conversion/opinions.json`.
