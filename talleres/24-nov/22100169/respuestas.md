# Taller 8 · Actualización perdida

## Qué pasó

Los dos procesos leen `0` antes de que la prueba permita continuar a cualquiera. Cada uno calcula `0 + 1` y escribe `1`; por eso se pierde un incremento y el resultado es `1` en vez de `2`.

La prueba usa el callback de `incrementar/2` como barrera: cada proceso avisa después de leer y espera. La prueba recibe los dos avisos y entonces libera ambos procesos. Así se reproduce la carrera sin depender de `Process.sleep/1`. Cada espera tiene tiempo límite y se confirma que los procesos terminaron.

La prueba falló primero con la implementación de ETS: esperaba `2` y obtuvo `1`.

## Corrección

El proceso `GenServer` es dueño del total y atiende cada incremento de forma serializada, sumando uno al valor actual. `incrementar/2` hace la lectura y ejecuta el callback antes de pedir el incremento; el callback no corre dentro del `GenServer`, así que no bloquea al proceso que administra el contador.

Con la misma prueba, el total final es `2`.

## Commit de la prueba que falla

[a823932](https://github.com/Leonardo-Juarez-Lopez/cotizador-e07/commit/a823932a8c033871677a55beb551472198be33c2)
