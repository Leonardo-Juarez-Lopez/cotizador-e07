defmodule Cotizador.Contador do
  use GenServer

  def nuevo do
    {:ok, pid} = GenServer.start_link(__MODULE__, 0)
    pid
  end

  def total(contador), do: GenServer.call(contador, :total)

  def incrementar(contador, despues_de_leer \\ fn -> :ok end) do
    total(contador)
    despues_de_leer.()
    GenServer.call(contador, :incrementar)
  end

  @impl true
  def init(total), do: {:ok, total}

  @impl true
  def handle_call(:total, _from, total), do: {:reply, total, total}

  @impl true
  def handle_call(:incrementar, _from, total), do: {:reply, :ok, total + 1}
end
