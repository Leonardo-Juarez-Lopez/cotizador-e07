# Taller 9 · Elegir el modelo correcto

Número de control: 22100202
Equipo: 07

## Los tres enfoques

| Enfoque | Dónde está en el repo | En qué es bueno |
|---|---|---|
| Funciones puras con datos inmutables | `motor/lib/cotizador.ex` | Cálculos: misma entrada, misma salida, fácil de probar |
| Reglas declarativas | `reglas/cotizador.pl` y `reglas/variante.pl` | Describir *qué* se cumple con hechos y reglas |
| Procesos concurrentes | `motor/lib/cotizador/lote.ex` | Repartir mucho trabajo independiente entre núcleos |

## Escenario 1 · Agregar un recargo

**Elijo reglas declarativas.**

En Prolog, el recargo de cada tipo de carga es un hecho. Agregar o cambiar un recargo es agregar o
cambiar una línea de datos; las reglas que calculan el total no se tocan:

```prolog
% reglas/variante.pl
recargo(general, 0, 0).
recargo(refrigerada, 10, 0).
recargo(peligrosa, 30, 75000).
recargo(sobredimensionada, 45, 120000).
```

La regla `calcular` solo pregunta `recargo(Tipo, Porcentaje, CuotaFija)` y la unificación encuentra
el hecho que corresponde. Además, la regla de rechazo `\+ recargo(Tipo, _, _)` usa los mismos hechos, así
que un tipo nuevo con su recargo deja de rechazarse como `tipo_desconocido` automáticamente. El cambio queda
en un solo lugar y se lee casi como el enunciado.

Las otras opciones: con funciones puras también funciona (en Elixir el recargo es un mapa en las reglas),
pero hay que cuidar que el mapa y la lista `@tipos` de la validación coincidan. Con procesos no se gana
nada: un recargo es un cálculo pequeño y no hay trabajo que repartir.

**Limitación:** si un hecho está mal escrito (por ejemplo `recargos(...)` o un tipo con mayúscula, que
Prolog lee como variable), Prolog no marca error: la consulta solo responde `false` y el embarque se
rechaza sin explicar por qué. Además, si el recargo dependiera de una condición nueva (por ejemplo, la
hora del cruce), ya no basta con un hecho: hay que escribir una regla y cuidar el orden de las cláusulas.

## Escenario 2 · Procesar mil embarques conservando el orden de los rechazos

**Elijo procesos concurrentes.**

Cada cotización es independiente de las demás, así que se pueden calcular en paralelo usando todos los
núcleos. En `lote.ex` usamos `Task.Supervisor.async_stream_nolink` con `ordered: true`:

```elixir
Task.Supervisor.async_stream_nolink(
  supervisor,
  embarques,
  fn embarque -> {embarque, Cotizador.cotizar(embarque, reglas)} end,
  ordered: true,
  max_concurrency: System.schedulers_online(),
  timeout: 30_000,
  on_timeout: :kill_task
)
|> Enum.reduce(inicial, &acumular/2)
```

`ordered: true` entrega los resultados en el mismo orden en que llegaron los embarques, aunque terminen
en otro orden. El `Enum.reduce` corre en un solo proceso (el que llamó), así que nadie más escribe el
acumulado y no hay actualizaciones perdidas como en el taller 8. Por eso los rechazos quedan en orden
de llegada. Cada tarea sigue usando la función pura `Cotizador.cotizar/2`, así que la lógica no cambió.

Las otras opciones: con funciones puras (`Enum.map` + `Enum.reduce` en `Cotizador.resumen/2`) el orden
es correcto y el código es más simple, pero usa un solo núcleo. Con reglas declarativas el lote se
recorre con recursión sobre la lista, también secuencial.

**Limitación:** crear procesos y copiar mensajes tiene un costo; si cada cotización es muy rápida, la
versión concurrente puede no ser más rápida que `Enum.map`. Además, con `ordered: true` un embarque lento
detiene la entrega de los que vienen después, aunque ya estén listos. También hay que manejar fallas y
tiempos límite (`timeout`, `on_timeout: :kill_task` y la cláusula `{:exit, razon}`), cosa que la versión
pura no necesita.
