defmodule Cotizador.LoteFalloTest do
  use ExUnit.Case, async: true

  test "informa cuando falla una tarea de cotización" do
    reglas = %{cuota_puente: %{colombia: 0, comercio_mundial: 0}}

    assert_raise RuntimeError, ~r/Falló una tarea del lote/, fn ->
      Cotizador.Lote.resumen([%{}], reglas)
    end
  end
end
