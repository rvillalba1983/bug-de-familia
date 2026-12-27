# ADR 0053: coste de caminar en el procesador

Estado: aplicado el 27-dic-2026 (fase 2 del plan de continuación). Falta medir en la gráfica
real del director.

## Problema

«Caminando» costaba 148,58 ms por fotograma en la Intel HD 520 (19-nov), frente a 35,27 ms
en la ciudad quieta. El ADR 0032 lo atribuyó sobre todo al renderizado.

Medido sin gráfica en Linux, con pasos fijos de 60 por segundo, caminar costaba unos 10 ms de
procesador por fotograma. La mayor parte era del panel del cuerpo:

- Andar desgasta las piernas en cada paso y `ModularBody` avisa con `changed`.
- `BodyHud` se redibujaba en cada aviso y rehacía entera la malla de la silueta.

La hipótesis para el equipo del director, sin confirmar, es que el procesador no llegaba a
tiempo y Godot repetía pasos de física en cada fotograma (hasta 8), lo que multiplicaba el
coste.

## Decisión

1. `BodyHud` solo se redibuja si cambia algo que se vea. El desgaste se redondea a 64 tonos.
2. Cada pieza de la silueta se calcula una vez por tono y se reutiliza; el parpadeo de las
   piezas bajas usa 16 tonos. Se sigue dibujando con una sola malla.
3. Los pasos que están más allá del alcance del sonido no se reproducen.

## Medido (mismo recorrido, sin gráfica, dos pasadas por versión)

| | Antes | Después |
|---|---|---|
| Media por fotograma | 10,3 ms | 5,0 y 5,1 ms |
| Mediana | 9,7 ms | 4,4 y 4,5 ms |
| Percentil 99 | 19,9 y 20,1 ms | 13,5 y 14,8 ms |

Aspecto del panel: idéntico con las piezas enteras. Con desgaste, la mayor diferencia de color
es de 3 sobre 255.

## Descartado

- Cambiar la heurística de rutas de `NavGrid` a octil: 1,37 ms frente a 1,43 ms por ruta.
- Activar los saltos de `AStarGrid2D`: 5,1 ms por ruta, más lento.

## Pendiente

- Medir con `MEDIR.bat` en la gráfica real. `referencia.txt` no se cambia hasta entonces.
- Los 44 personajes son ahora la mayor parte del coste: al desactivarlos, 5,8 → 1,8 ms.
