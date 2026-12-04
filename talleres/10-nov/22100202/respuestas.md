# Taller 6 · Unificación paso a paso

Número de control: 22100202
Equipo: 07

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general` |
| 2 | No | Regla 3: mismo nombre (`cotizacion`) pero distinto número de argumentos (2 contra 3) |
| 3 | Sí | `X = a`, `R = [b, c]` |
| 4 | No | Regla 3/4: `[X, Y]` es una lista de exactamente 2 elementos y `[a, b, c]` tiene 3; al llegar al final, `[]` no unifica con `[c]` |
| 5 | Sí | `Colombia = colombia` (`Colombia` empieza con mayúscula, es variable; `colombia` es constante) |
| 6 | No | Regla 2 + regla 1: `X = a` en el primer argumento; en el segundo `X` ya vale `a`, y `a` no unifica con `b` (constantes distintas) |
| 7 | Sí | `X = Y` en el primer argumento, luego `Y = a` en el segundo, así que `X = a`, `Y = a` |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150` (el `_` unifica con el primer `950150` pero no guarda nada) |
| 9 | No | Regla 2 + regla 1: `T = 1` en el primer argumento de `cotizacion`; en el segundo `T` ya vale `1`, y `1` no unifica con `2` |
| 10 | No | Regla 4: `[C \| R]` necesita al menos un elemento y `[]` es la lista vacía, no tiene ninguno |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta:
`aplica_descuento(Peso, descuento(U, _, a_partir_de)) :- Peso >= U.`

Qué pasa en su cabeza:
`Peso = 8000`. Luego `descuento(U, _, a_partir_de)` contra `descuento(8000, 5, mas_de)`: mismo nombre y 3 argumentos, así que sigue argumento por argumento: `U = 8000`, `_` unifica con `5`, y `a_partir_de` contra `mas_de` **falla** porque son dos constantes distintas (regla 1). La cabeza no unifica, las ligaduras se deshacen y el cuerpo `Peso >= U` nunca se ejecuta.

Segunda cláusula:
`aplica_descuento(Peso, descuento(U, _, mas_de)) :- Peso > U.`

Qué pasa en su cabeza y en su cuerpo:
Cabeza: `Peso = 8000`, `U = 8000`, `_` unifica con `5`, `mas_de = mas_de`: **la cabeza unifica**. Cuerpo: se evalúa `8000 > 8000`, que es **falso**, así que la cláusula falla.

Respuesta final de Prolog:
`false.` Ya no quedan más cláusulas de `aplica_descuento/2` para intentar. Con el criterio `mas_de`, 8000 kg no es "más de" 8000; con `a_partir_de` sí habría aplicado el descuento.