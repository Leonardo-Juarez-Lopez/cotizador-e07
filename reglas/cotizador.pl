:- consult(variante).

% cotizar(+Embarque, -Resultado)
cotizar(Embarque, error(Id, Motivo)) :-
    Embarque = embarque(Id, _, _, _, _, _, _),
    once(rechazo(Embarque, Motivo)),
    !.
cotizar(Embarque, ok(Id, Cotizacion)) :-
    Embarque = embarque(Id, _, _, _, _, _, _),
    \+ rechazo(Embarque, _),
    calcular(Embarque, Cotizacion).

% rechazo(+Embarque, -Motivo), en el orden de prioridad del enunciado.
rechazo(embarque(_, Peso, _, _, _, _, _), peso_invalido) :-
    Peso =< 0.
rechazo(embarque(_, _, Distancia, _, _, _, _), distancia_invalida) :-
    Distancia =< 0.
rechazo(embarque(_, _, _, Tipo, _, _, _), tipo_desconocido) :-
    \+ recargo(Tipo, _, _).
rechazo(embarque(_, _, _, _, Puente, _, _), puente_desconocido) :-
    \+ cuota_puente(Puente, _).
rechazo(embarque(_, _, _, peligrosa, _, none, _), falta_numero_un).
rechazo(embarque(_, _, _, sobredimensionada, _, _, none), falta_permiso).
rechazo(embarque(_, Peso, _, Tipo, _, _, _), excede_peso_maximo) :-
    Tipo \== sobredimensionada,
    peso_maximo(Maximo),
    Peso > Maximo.

% calcular(+Embarque, -Cotizacion)
calcular(
    embarque(_, Peso, Distancia, Tipo, Puente, _, _),
    cotizacion(Bruto, Descuento, Flete, Cuota, Recargo, AjusteMinimo, Total)
) :-
    tarifa_km(Tarifa),
    Bruto is Distancia * Tarifa,
    monto_descuento(Peso, Bruto, Descuento),
    Flete is Bruto - Descuento,
    cuota_puente(Puente, Cuota),
    recargo(Tipo, Porcentaje, CuotaFija),
    base_recargo(MontoBase, Flete, Cuota),
    pct(MontoBase, Porcentaje, RecargoPct),
    Recargo is RecargoPct + CuotaFija,
    Subtotal is Flete + Cuota + Recargo,
    minimo(Minimo),
    Total is max(Subtotal, Minimo),
    AjusteMinimo is Total - Subtotal.

aplica_descuento(Peso) :-
    descuento(Umbral, _, a_partir_de),
    Peso >= Umbral.
aplica_descuento(Peso) :-
    descuento(Umbral, _, mas_de),
    Peso > Umbral.

monto_descuento(Peso, Bruto, Descuento) :-
    aplica_descuento(Peso),
    !,
    descuento(_, Porcentaje, _),
    pct(Bruto, Porcentaje, Descuento).
monto_descuento(_, _, 0).

base_recargo(Flete, Flete, _) :-
    base_recargo(flete).
base_recargo(Subtotal, Flete, Cuota) :-
    base_recargo(subtotal),
    Subtotal is Flete + Cuota.

pct(Monto, Porcentaje, Resultado) :-
    Resultado is (Monto * Porcentaje + 50) // 100.

% resumen(+Embarques, -Resumen)
resumen(Embarques, resumen(Cotizados, Rechazados, Total, PorPuente)) :-
    maplist(cotizar, Embarques, Resultados),
    contar_cotizados(Resultados, Cotizados),
    obtener_rechazados(Resultados, Rechazados),
    sumar_totales(Resultados, Total),
    findall(
        Puente-Suma,
        (cuota_puente(Puente, _), suma_puente(Embarques, Resultados, Puente, Suma)),
        PorPuente
    ).

contar_cotizados([], 0).
contar_cotizados([ok(_, _) | Resto], Cantidad) :-
    contar_cotizados(Resto, Anteriores),
    Cantidad is Anteriores + 1.
contar_cotizados([error(_, _) | Resto], Cantidad) :-
    contar_cotizados(Resto, Cantidad).

obtener_rechazados([], []).
obtener_rechazados([ok(_, _) | Resto], Rechazados) :-
    obtener_rechazados(Resto, Rechazados).
obtener_rechazados([error(Id, Motivo) | Resto], [Id-Motivo | Rechazados]) :-
    obtener_rechazados(Resto, Rechazados).

sumar_totales([], 0).
sumar_totales([ok(_, cotizacion(_, _, _, _, _, _, Total)) | Resto], Suma) :-
    sumar_totales(Resto, Anterior),
    Suma is Anterior + Total.
sumar_totales([error(_, _) | Resto], Suma) :-
    sumar_totales(Resto, Suma).

suma_puente([], [], _, 0).
suma_puente(
    [embarque(_, _, _, _, Puente, _, _) | Embarques],
    [ok(_, cotizacion(_, _, _, _, _, _, Total)) | Resultados],
    Puente,
    Suma
) :-
    !,
    suma_puente(Embarques, Resultados, Puente, Anterior),
    Suma is Anterior + Total.
suma_puente([_ | Embarques], [_ | Resultados], Puente, Suma) :-
    suma_puente(Embarques, Resultados, Puente, Suma).
