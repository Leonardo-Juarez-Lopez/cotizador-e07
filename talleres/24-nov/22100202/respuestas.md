# Taller 8 · Actualización perdida

Número de control: 22100202
Equipo: 07

## El problema

El contador original hace tres pasos separados: lee el total, calcula `actual + 1` y escribe el resultado.
Si dos procesos leen antes de que alguno escriba, los dos trabajan con el mismo valor viejo:

```
tiempo   Proceso A              total (ETS)    Proceso B
  1      lee -> 0                   0
  2                                 0           lee -> 0
  3      avisa y espera                         avisa y espera
  4             -- la prueba libera a los dos --
  5      escribe 0 + 1 = 1          1
  6                                 1           escribe 0 + 1 = 1

Resultado: 1 (debía ser 2). La escritura de B pisa la de A y se pierde un incremento.
```

## La prueba

`motor/test/carrera_test.exs` lanza dos procesos que llaman a `incrementar/2`. El callback, que se ejecuta
justo después de leer, sirve como barrera: cada proceso manda `{:leyo, pid}` a la prueba y espera `:continuar`.

La prueba espera los dos avisos con `assert_receive` y, cuando ya sabe que los dos leyeron `0`, los libera.
Después espera el `:DOWN` de cada proceso para confirmar que terminaron, y entonces revisa que el total sea `2`.
Todas las esperas tienen límite de tiempo y no se usa `Process.sleep/1`, así que la carrera ocurre siempre.

Con el contador de ETS la prueba falló: esperaba `2` y obtuvo `1`.

## La corrección

Ahora el total pertenece a un solo proceso, un `GenServer`. Los demás procesos no escriben el total;
le mandan el mensaje `:incrementar` y el `GenServer` hace `total + 1`. Como atiende un mensaje a la vez,
los incrementos quedan en fila (serializados) y ninguno se pierde.

El callback se ejecuta en el proceso que llama, antes del `GenServer.call`, no dentro del `GenServer`.
Si corriera adentro, el `GenServer` se quedaría bloqueado esperando `:continuar` y nadie podría usar el contador.

La firma pública (`nuevo/0`, `total/1`, `incrementar/2`) no cambió, por eso la misma prueba se ejecuta
sin modificaciones y ahora el total es `2`.

## Commit de la prueba que falla

[a823932](https://github.com/Leonardo-Juarez-Lopez/cotizador-e07/commit/a823932a8c033871677a55beb551472198be33c2)
