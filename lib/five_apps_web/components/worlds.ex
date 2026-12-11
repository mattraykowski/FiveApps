defmodule FiveAppsWeb.Components.Worlds do
  @moduledoc """
  World Sheet components: one record sheet per world the crew has logged, with
  its license and invasion status, traits, notes, and the patrons and rivals
  known there.

  Styling follows the World Sheet screen and the domain state map in
  `DESIGN.md` section 7. Action buttons emit the campaign page's existing events
  (`open_edit_world_modal`, `open_delete_world_modal`, `open_patron_modal`,
  `open_rival_modal`, `delete_patron`, `delete_rival`).
  """

  use Phoenix.Component

  import FiveAppsWeb.Components.RecordSheet
  import FiveAppsWeb.DaisyUIComponents.Icon

  @doc "A world's record sheet."
  attr :world, :map, required: true
  attr :class, :any, default: nil

  def world_sheet(assigns) do
    world = assigns.world

    assigns =
      assign(assigns,
        traits: trait_list(world.traits),
        invaded?: not blank?(world.invading_force) or not blank?(world.war_progress)
      )

    ~H"""
    <article
      id={"world-#{@world.id}"}
      class={[
        "bg-surface-container-low border border-outline-variant rounded-md p-5 flex flex-col gap-5",
        @class
      ]}
    >
      <header class="flex flex-wrap items-start justify-between gap-3 border-b border-outline-variant pb-4">
        <div class="flex flex-col gap-2 min-w-0">
          <h2 class="font-headline text-headline-lg uppercase tracking-wide text-on-surface break-words">
            {@world.name}
          </h2>
          <div class="flex flex-wrap gap-1.5">
            <.status_badge status={license_status(@world.license_requirement)} />
            <.status_badge :if={@invaded?} status={:invaded} />
          </div>
        </div>
        <div class="flex gap-2 shrink-0">
          <.icon_button
            icon="hero-pencil-square"
            label={"Edit #{@world.name}"}
            phx-click="open_edit_world_modal"
            phx-value-world_id={@world.id}
          />
          <.icon_button
            icon="hero-trash"
            label={"Delete #{@world.name}"}
            danger
            phx-click="open_delete_world_modal"
            phx-value-world_id={@world.id}
          />
        </div>
      </header>

      <div
        :if={@traits != [] or !blank?(@world.notes) or @invaded?}
        class="grid grid-cols-1 lg:grid-cols-12 gap-5"
      >
        <div
          :if={@traits != [] or !blank?(@world.notes)}
          class={["flex flex-col gap-4", if(@invaded?, do: "lg:col-span-7", else: "lg:col-span-12")]}
        >
          <section :if={@traits != []} class="flex flex-col gap-2">
            <h3 class={micro_label()}>Traits</h3>
            <ul class="grid grid-cols-1 sm:grid-cols-3 gap-2">
              <li
                :for={trait <- @traits}
                class="bg-surface-container-lowest border border-outline-variant rounded px-3 py-2 font-headline text-headline-sm uppercase tracking-wide text-primary"
              >
                {trait}
              </li>
            </ul>
          </section>

          <section :if={!blank?(@world.notes)} class="flex flex-col gap-2">
            <h3 class={micro_label()}>Notes</h3>
            <p class="font-body text-body-md text-on-surface whitespace-pre-line">{@world.notes}</p>
          </section>
        </div>

        <section
          :if={@invaded?}
          class={[
            "bg-surface-container-lowest border border-error rounded p-4 flex flex-col gap-2",
            if(@traits != [] or !blank?(@world.notes), do: "lg:col-span-5", else: "lg:col-span-12")
          ]}
        >
          <h3 class="font-label text-label-sm uppercase tracking-wider text-error">
            Invasion Status
          </h3>
          <dl class="flex flex-col gap-2">
            <div :if={!blank?(@world.invading_force)}>
              <dt class={micro_label()}>Invading Force</dt>
              <dd class="font-body text-body-md text-on-surface">{@world.invading_force}</dd>
            </div>
            <div :if={!blank?(@world.war_progress)}>
              <dt class={micro_label()}>War Progress</dt>
              <dd class="font-mono text-mono-sm text-on-surface">{@world.war_progress}</dd>
            </div>
          </dl>
        </section>
      </div>

      <div class="grid grid-cols-1 lg:grid-cols-2 gap-5 pt-5 border-t border-outline-variant">
        <.contacts
          title="Local Patrons"
          caption="Contacts offering jobs on this world."
          add_label="Add Patron"
          add_event="open_patron_modal"
          count={length(@world.local_patrons)}
          world={@world}
          empty="No known patrons on this world"
        >
          <.contact
            :for={patron <- @world.local_patrons}
            name={patron.name}
            detail={patron.benefit}
            tone="patron"
            remove_label={"Remove #{patron.name}"}
            phx-click="delete_patron"
            phx-value-patron_id={patron.id}
            phx-value-world_id={@world.id}
            data-confirm="Are you sure you want to remove this patron?"
          />
        </.contacts>

        <.contacts
          title="Local Rivals"
          caption="Hostile parties tracking the crew here."
          add_label="Log Rival"
          add_event="open_rival_modal"
          count={length(@world.local_rivals)}
          world={@world}
          empty="No known rivals on this world"
        >
          <.contact
            :for={rival <- @world.local_rivals}
            name={rival.rival_type}
            detail={rival.notes}
            tone="rival"
            remove_label={"Remove #{rival.rival_type}"}
            phx-click="delete_rival"
            phx-value-rival_id={rival.id}
            phx-value-world_id={@world.id}
            data-confirm="Are you sure you want to remove this rival?"
          />
        </.contacts>
      </div>
    </article>
    """
  end

  @doc """
  A compact world preview for the campaign overview: name, badges, traits and
  the names of local patrons and rivals, with a link to the full World Sheet.
  """
  attr :world, :map, required: true
  attr :href, :string, required: true
  attr :label, :string, default: "Latest World"
  attr :rest, :global

  def world_brief(assigns) do
    world = assigns.world

    assigns =
      assign(assigns,
        traits: trait_list(world.traits),
        invaded?: not blank?(world.invading_force) or not blank?(world.war_progress)
      )

    ~H"""
    <section
      class="bg-surface-container-low border border-outline-variant rounded-md p-5 flex flex-col gap-4"
      {@rest}
    >
      <header class="flex items-start justify-between gap-3 border-b border-outline-variant pb-3">
        <div class="flex flex-col gap-1 min-w-0">
          <span class={micro_label()}>{@label}</span>
          <h2 class="font-headline text-headline-md uppercase tracking-wide text-on-surface break-words">
            {@world.name}
          </h2>
          <div class="flex flex-wrap gap-1.5">
            <.status_badge status={license_status(@world.license_requirement)} />
            <.status_badge :if={@invaded?} status={:invaded} />
          </div>
        </div>
        <.link
          patch={@href}
          class="shrink-0 inline-flex items-center gap-1 px-3 py-1 rounded border border-secondary text-secondary font-label text-label-sm uppercase tracking-wider hover:bg-secondary/10 transition-colors duration-state-change"
        >
          World Sheet <.icon name="hero-arrow-right" class="size-3.5" />
        </.link>
      </header>

      <ul :if={@traits != []} class="flex flex-wrap gap-2">
        <li
          :for={trait <- @traits}
          class="px-2.5 py-0.5 rounded bg-surface-container border border-outline-variant font-body text-body-sm"
        >
          {trait}
        </li>
      </ul>

      <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
        <div class="bg-surface-container-lowest border border-outline-variant rounded p-3">
          <span class="block font-label text-label-sm uppercase tracking-wider text-secondary mb-1">
            Local Patrons ({length(@world.local_patrons)})
          </span>
          <ul class="font-body text-body-sm text-on-surface flex flex-col gap-1">
            <li :for={patron <- @world.local_patrons}>{patron.name}</li>
            <li :if={@world.local_patrons == []} class="text-on-surface-variant">None known</li>
          </ul>
        </div>
        <div class="bg-surface-container-lowest border border-outline-variant rounded p-3">
          <span class="block font-label text-label-sm uppercase tracking-wider text-error mb-1">
            Local Rivals ({length(@world.local_rivals)})
          </span>
          <ul class="font-body text-body-sm text-on-surface flex flex-col gap-1">
            <li :for={rival <- @world.local_rivals}>{rival.rival_type}</li>
            <li :if={@world.local_rivals == []} class="text-on-surface-variant">None known</li>
          </ul>
        </div>
      </div>
    </section>
    """
  end

  attr :title, :string, required: true
  attr :caption, :string, required: true
  attr :add_label, :string, required: true
  attr :add_event, :string, required: true
  attr :count, :integer, required: true
  attr :world, :map, required: true
  attr :empty, :string, required: true
  slot :inner_block, required: true

  defp contacts(assigns) do
    ~H"""
    <section class="flex flex-col gap-3">
      <header class="flex items-start justify-between gap-3">
        <div class="flex flex-col gap-0.5">
          <h3 class="font-headline text-headline-md uppercase tracking-wide text-on-surface">
            {@title}
          </h3>
          <p class="font-body text-body-sm text-on-surface-variant">{@caption}</p>
        </div>
        <button
          type="button"
          phx-click={@add_event}
          phx-value-world_id={@world.id}
          class="shrink-0 inline-flex items-center gap-1 px-3 py-1 rounded border border-outline-variant font-label text-label-sm uppercase tracking-wider text-on-surface hover:border-primary hover:text-primary transition-colors duration-state-change focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-secondary"
        >
          <.icon name="hero-plus" class="size-3.5" /> {@add_label}
        </button>
      </header>
      <p :if={@count == 0} class="font-body text-body-sm text-on-surface-variant">{@empty}</p>
      <ul :if={@count > 0} class="flex flex-col gap-2">
        {render_slot(@inner_block)}
      </ul>
    </section>
    """
  end

  attr :name, :string, required: true
  attr :detail, :string, default: nil
  attr :tone, :string, required: true, values: ~w(patron rival)
  attr :remove_label, :string, required: true
  attr :rest, :global

  defp contact(assigns) do
    ~H"""
    <li class="bg-surface-container-lowest border border-outline-variant rounded p-3 flex items-start justify-between gap-3">
      <div class="flex flex-col gap-0.5 min-w-0">
        <span class={[
          "font-headline text-headline-sm uppercase tracking-wide break-words",
          if(@tone == "patron", do: "text-secondary", else: "text-on-surface")
        ]}>
          {@name}
        </span>
        <span :if={!blank?(@detail)} class="font-body text-body-sm text-on-surface-variant">
          {@detail}
        </span>
      </div>
      <.icon_button icon="hero-trash" label={@remove_label} size="sm" danger {@rest} />
    </li>
    """
  end

  defp micro_label,
    do: "font-label text-label-sm uppercase tracking-wider text-on-surface-variant"

  @doc ~S|Splits the free-text traits field into individual traits: "Busy Markets, Dangerous".|
  def trait_list(nil), do: []

  def trait_list(traits) do
    traits
    |> String.split([",", "\n"])
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  @doc "Maps a world's license requirement to its status badge."
  def license_status(:yes), do: :license_required
  def license_status(:yes_and_obtained), do: :permit_held
  def license_status(_no), do: :no_license

  @doc ~S|The Worlds page summary, e.g. "2 Worlds Logged • 1 Patron • 2 Rivals".|
  def worlds_summary(worlds) do
    patrons = worlds |> Enum.map(&length(&1.local_patrons)) |> Enum.sum()
    rivals = worlds |> Enum.map(&length(&1.local_rivals)) |> Enum.sum()

    Enum.join(
      [
        count(length(worlds), "World Logged", "Worlds Logged"),
        count(patrons, "Patron", "Patrons"),
        count(rivals, "Rival", "Rivals")
      ],
      " • "
    )
  end

  defp count(1, singular, _plural), do: "1 #{singular}"
  defp count(n, _singular, plural), do: "#{n} #{plural}"

  defp blank?(value), do: value in [nil, ""]
end
