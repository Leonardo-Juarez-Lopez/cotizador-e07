defmodule Cotizador.Lote do
  @moduledoc """
  Cotiza embarques concurrentemente y reúne el resumen en el proceso llamador.
  """

  def resumen(embarques, reglas) do
    inicial = %{
      cotizaciones: [],
      rechazados: [],
      por_puente: Map.new(reglas.cuota_puente, fn {puente, _cuota} -> {puente, 0} end)
    }

    {:ok, supervisor} = Task.Supervisor.start_link()

    try do
      acumulado =
        Task.Supervisor.async_stream_nolink(
          supervisor,
          embarques,
          fn embarque ->
            {embarque, Cotizador.cotizar(embarque, reglas)}
          end,
          ordered: true,
          max_concurrency: System.schedulers_online(),
          timeout: 30_000,
          on_timeout: :kill_task
        )
        |> Enum.reduce(inicial, &acumular/2)

      %{
        cotizados: length(acumulado.cotizaciones),
        rechazados: Enum.reverse(acumulado.rechazados),
        total:
          Enum.reduce(acumulado.cotizaciones, 0, fn cotizacion, total ->
            total + cotizacion.total
          end),
        por_puente: acumulado.por_puente
      }
    after
      Supervisor.stop(supervisor)
    end
  end

  defp acumular({:ok, {embarque, {:ok, cotizacion}}}, acc) do
    %{
      acc
      | cotizaciones: [cotizacion | acc.cotizaciones],
        por_puente: Map.update!(acc.por_puente, embarque.puente, &(&1 + cotizacion.total))
    }
  end

  defp acumular({:ok, {embarque, {:error, motivo}}}, acc) do
    %{acc | rechazados: [{embarque.id, motivo} | acc.rechazados]}
  end

  defp acumular({:exit, razon}, _acc) do
    raise "Falló una tarea del lote: #{inspect(razon)}"
  end
end
