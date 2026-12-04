# Taller 9 · Elegir el modelo correcto

Número de control: 22100169
Equipo: E07

## 1. Agregar un recargo

**Elegiría funciones puras con datos inmutables.** El recargo es un cálculo directo a partir del embarque y de las reglas; la función puede recibir esos datos y devolver el resultado sin cambiar ni el embarque ni las reglas. En mi repositorio, `motor/lib/cotizador.ex` obtiene la configuración por tipo y calcula el recargo:

```elixir
%{pct: pct_recargo, fija: fija} = Map.fetch!(r.recargo, e.tipo)
recargo = pct(base_recargo(r.base_recargo, flete, cuota), pct_recargo) + fija
```

La tabla de reglas aporta el porcentaje y la cuota fija; el cálculo los combina. Así es fácil probar el resultado con entradas concretas.

Con reglas declarativas, podría agregar un hecho para el nuevo tipo y hacer que una regla general lo consulte; eso facilita cambiar tarifas sin cambiar el algoritmo, pero requiere que el predicado de cálculo ya contemple los datos. Usar procesos concurrentes para calcular un solo recargo no ayudaría: no hay suficiente trabajo independiente y habría más coordinación.

**Limitación:** si se agrega un tipo de embarque nuevo, además de sus datos de recargo también hay que revisar las validaciones y los tipos aceptados. La pureza no elimina esos cambios relacionados.

## 2. Procesar mil embarques y conservar el orden de los rechazos

**Elegiría procesos concurrentes por embarque**, porque cada cotización puede calcularse independientemente. Para conservar el orden de llegada, asociaría a cada embarque su índice y reconstruiría los resultados en ese orden antes de formar la lista de rechazos. No asumiría que los procesos terminan en el mismo orden en que comenzaron.

En mi repositorio, `motor/test/carrera_test.exs` demuestra cómo coordinar procesos con mensajes y esperar su finalización. También, `Cotizador.resumen/2` en `motor/lib/cotizador.ex` ya muestra la parte de orden: acumula los rechazos y luego usa `Enum.reverse/1` para devolverlos en el orden de entrada. La solución concurrente tendría que conservar esa propiedad al reunir resultados. En este repositorio aún no está implementado el procesamiento concurrente del lote.

Las reglas declarativas también pueden describir el procesamiento de una lista, pero una solución recursiva secuencial no aprovecharía varios núcleos por sí sola. Las funciones puras son útiles dentro de cada trabajador y facilitan probar cada cotización, aunque por sí solas no crean concurrencia.

**Limitación:** los procesos agregan costo de coordinación y hay que decidir qué hacer si falla un trabajador. Mantener el orden puede requerir guardar resultados hasta que estén disponibles los anteriores; por eso mediría el rendimiento antes de preferir esta opción para solo mil embarques.
