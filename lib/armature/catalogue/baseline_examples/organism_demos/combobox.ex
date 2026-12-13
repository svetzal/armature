defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Combobox do
  @moduledoc false
  # A combobox of customers, filtered by name or email.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @customers [
    {"Ada Lovelace", "1", "ada@example.com"},
    {"Alan Turing", "2", "alan@example.com"},
    {"Barbara Liskov", "3", "barbara@example.com"},
    {"Claude Shannon", "4", "claude@example.com"},
    {"Donald Knuth", "5", "donald@example.com"},
    {"Edsger Dijkstra", "6", "edsger@example.com"},
    {"Frances Allen", "7", "frances@example.com"},
    {"Grace Hopper", "8", "grace@example.com"},
    {"Hedy Lamarr", "9", "hedy@example.com"},
    {"Katherine Johnson", "10", "katherine@example.com"},
    {"Margaret Hamilton", "11", "margaret@example.com"},
    {"Radia Perlman", "12", "radia@example.com"}
  ]

  @impl true
  def examples do
    %{
      combobox: %{
        description:
          "Type part of a customer's name or email: the catalogue filters the twelve customers on the server. Down and Up move through the options, Enter or a click chooses, and Tab moves on without choosing. Escape closes the list, and a second Escape clears the choice. Leaving puts back the chosen name. Type \"zz\" for no matches.",
        render: &combobox_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      customer_id: "",
      customer_options: customer_options("")
    }
  end

  @impl true
  def events, do: ~w(example:customer-search example:customer)

  @impl true
  def handle_event("example:customer-search", %{"query" => query}, state),
    do: %{state | customer_options: customer_options(query)}

  def handle_event("example:customer", %{"customer_id" => id}, state),
    do: %{state | customer_id: id}

  def handle_event(_event, _params, state), do: state

  defp customer_options(query) do
    words = query |> String.trim() |> String.downcase()

    Enum.filter(@customers, fn {name, _id, email} ->
      String.contains?(String.downcase(name), words) or String.contains?(email, words)
    end)
  end

  defp customer_name(id) do
    Enum.find_value(@customers, fn {name, customer_id, _email} -> customer_id == id && name end)
  end

  defp combobox_demo(assigns) do
    assigns = assign(assigns, :customer, customer_name(assigns.state.customer_id))

    ~H"""
    <.form for={%{}} id="example-customer-form" phx-change="example:customer">
      <Layouts.stack>
        <Organisms.combobox
          id="example-customer"
          name="customer_id"
          value={@state.customer_id}
          selected_label={@customer}
          label="Customer"
          hint="Search by name or email."
          options={@state.customer_options}
          search_event="example:customer-search"
        />
        <p id="example-customer-chosen">
          {if @customer, do: "Customer: #{@customer}.", else: "No customer yet."}
        </p>
      </Layouts.stack>
    </.form>
    """
  end
end
