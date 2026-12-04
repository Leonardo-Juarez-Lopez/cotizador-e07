defmodule CarreraTest do
  use ExUnit.Case, async: true

  test "dos incrementos concurrentes no pierden actualizaciones" do
    tabla = Cotizador.Contador.nuevo()
    prueba = self()

    procesos =
      for _ <- 1..2 do
        spawn_monitor(fn ->
          Cotizador.Contador.incrementar(tabla, fn ->
            send(prueba, {:leyo, self()})

            receive do
              :continuar -> :ok
            after
              2_000 -> exit(:tiempo_de_espera)
            end
          end)
        end)
      end

    listos =
      for _ <- 1..2 do
        assert_receive {:leyo, pid}, 1_000
        pid
      end

    Enum.each(listos, &send(&1, :continuar))

    Enum.each(procesos, fn {pid, referencia} ->
      assert_receive {:DOWN, ^referencia, :process, ^pid, :normal}, 1_000
    end)

    assert Cotizador.Contador.total(tabla) == 2
  end
end
