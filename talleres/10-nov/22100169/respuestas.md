# Taller 6 · Unificación paso a paso

Número de control: 22100169
Equipo: Individual

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general`. |
| 2 | No | `cotizacion/2` y `cotizacion/3` tienen distinta cantidad de argumentos. |
| 3 | Sí | `X = a`, `R = [b, c]`. |
| 4 | No | Las listas tienen longitudes distintas: dos elementos frente a tres. |
| 5 | Sí | `Colombia = colombia`; la minúscula es un átomo y la mayúscula una variable. |
| 6 | No | El primer argumento liga `X = a`; el segundo exige que `a` unifique con `b`, y falla. |
| 7 | Sí | Primero `X = Y`; luego `Y = a`, así que ambas variables quedan ligadas a `a`. |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150`. El `_` es anónimo y no conserva la ligadura. |
| 9 | No | El primer argumento liga `T = 1`; el segundo exigiría `T = 2`, lo cual falla. |
| 10 | No | `[C | R]` representa una lista con al menos un elemento; `[]` está vacía. |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta: la de `a_partir_de`, porque Prolog prueba las cláusulas en el orden en que aparecen.

Qué pasa en su cabeza: falla al unificar el criterio `mas_de` de la consulta con `a_partir_de`.

Segunda cláusula: la de `mas_de`.

Qué pasa en su cabeza y en su cuerpo: la cabeza sí unifica. En el cuerpo se evalúa `8000 > 8000`, que es falso porque son iguales.

Respuesta final de Prolog: la consulta falla (`false`); no aplica el descuento con criterio `mas_de` cuando el peso es exactamente el umbral.
