defmodule FiveAppsWeb.Components.Crew do
  @moduledoc """
  Crew roster components: the crew member record card and its weapons table.

  Card treatments follow the domain state map in `DESIGN.md` section 7. The
  container takes the most severe status (KIA, then Sick Bay, then Leader),
  and every status gets its own badge.

  The card's action buttons emit the campaign page's existing events
  (`open_edit_modal`, `open_delete_modal`, `open_weapon_modal`,
  `open_edit_weapon_modal`, `delete_weapon`).
  """

  use Phoenix.Component

  import FiveAppsWeb.Components.RecordSheet
  import FiveAppsWeb.DaisyUIComponents.Icon

  @doc """
  A crew member's record card: identity, status, stats, details and weapons.
  """
  attr :crew_member, :map, required: true
  attr :class, :any, default: nil

  def crew_card(assigns) do
    member = assigns.crew_member

    assigns =
      assign(assigns,
        identity: identity_line(member),
        details:
          Enum.reject(
            [
              {"Background", member.background},
              {"Motivation", member.motivation},
              {"Gear", member.gear}
            ],
            fn {_label, value} -> blank?(value) end
          )
      )

    ~H"""
    <article
      id={"crew-member-#{@crew_member.id}"}
      class={[
        "rounded-md p-5 flex flex-col gap-4",
        card_treatment(@crew_member),
        @class
      ]}
    >
      <header class="flex items-start justify-between gap-3">
        <div class="flex flex-col gap-1 min-w-0">
          <h3 class={[
            "font-headline text-headline-md uppercase tracking-wide break-words",
            if(@crew_member.is_kia,
              do: "line-through text-on-surface-variant",
              else: "text-on-surface"
            )
          ]}>
            {@crew_member.name}
          </h3>
          <p class="font-body text-body-sm text-on-surface-variant">{@identity}</p>
          <div
            :if={@crew_member.is_leader or @crew_member.is_sick_bay or @crew_member.is_kia}
            class="flex flex-wrap gap-1.5 pt-1"
          >
            <.status_badge :if={@crew_member.is_leader} status={:leader} />
            <.status_badge :if={@crew_member.is_sick_bay} status={:sick_bay} />
            <.status_badge :if={@crew_member.is_kia} status={:kia} label="KIA • Memorialized" />
          </div>
        </div>
        <div class="flex gap-2 shrink-0 mr-2">
          <.icon_button
            icon="hero-pencil-square"
            label={"Edit #{@crew_member.name}"}
            phx-click="open_edit_modal"
            phx-value-crew_member_id={@crew_member.id}
          />
          <.icon_button
            icon="hero-trash"
            label={"Delete #{@crew_member.name}"}
            danger
            phx-click="open_delete_modal"
            phx-value-crew_member_id={@crew_member.id}
          />
        </div>
      </header>

      <div class="grid grid-cols-4 sm:grid-cols-7 gap-2">
        <.stat_box label="React" value={@crew_member.reactions} />
        <.stat_box label="Speed" value={inches(@crew_member.speed)} />
        <.stat_box label="Combat" value={modifier(@crew_member.combat)} tone="primary" />
        <.stat_box label="Tough" value={@crew_member.toughness} />
        <.stat_box label="Savvy" value={modifier(@crew_member.savvy)} />
        <.stat_box label="Luck" value={@crew_member.luck} tone="secondary" />
        <.stat_box label="XP" value={@crew_member.experience} tone="muted" />
      </div>

      <dl :if={@details != []} class="grid grid-cols-1 sm:grid-cols-3 gap-x-4 gap-y-2">
        <div :for={{label, value} <- @details} class="flex flex-col gap-0.5 min-w-0">
          <dt class="font-label text-label-sm uppercase tracking-wider text-on-surface-variant">
            {label}
          </dt>
          <dd class="font-body text-body-sm text-on-surface break-words">{value}</dd>
        </div>
      </dl>

      <p
        :if={!blank?(@crew_member.notes)}
        class="font-body text-body-sm text-on-surface-variant border-l-2 border-outline-variant pl-3"
      >
        {@crew_member.notes}
      </p>

      <section class="flex flex-col gap-2 pt-4 border-t border-outline-variant">
        <header class="flex items-center justify-between gap-3">
          <h4 class="font-label text-label-sm uppercase tracking-wider text-on-surface-variant">
            Weapons
          </h4>
          <button
            type="button"
            phx-click="open_weapon_modal"
            phx-value-crew_member_id={@crew_member.id}
            class="inline-flex items-center gap-1 px-3 py-1 rounded border border-outline-variant font-label text-label-sm uppercase tracking-wider text-on-surface hover:border-primary hover:text-primary transition-colors duration-state-change focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-secondary"
          >
            <.icon name="hero-plus" class="size-3.5" /> Add Weapon
          </button>
        </header>

        <p :if={@crew_member.weapons == []} class="font-body text-body-sm text-on-surface-variant">
          No weapons equipped
        </p>
        <.weapons_table
          :if={@crew_member.weapons != []}
          weapons={@crew_member.weapons}
          crew_member_id={@crew_member.id}
        />
      </section>
    </article>
    """
  end

  @doc """
  A compact roster preview: one row per crew member with status badges, the
  identity line and carried weapons, and a stat brief (`CS +1 • T4`).
  """
  attr :crew_members, :list, required: true

  def crew_manifest(assigns) do
    ~H"""
    <p :if={@crew_members == []} class="font-body text-body-sm text-on-surface-variant">
      No crew members yet.
    </p>
    <ul :if={@crew_members != []} class="divide-y divide-outline-variant">
      <li :for={member <- @crew_members} class="py-3 flex items-center justify-between gap-3">
        <div class="min-w-0 flex flex-col gap-0.5">
          <div class="flex flex-wrap items-center gap-2">
            <span class={[
              "font-headline text-headline-sm uppercase truncate",
              if(member.is_kia, do: "line-through text-on-surface-variant", else: "text-on-surface")
            ]}>
              {member.name}
            </span>
            <.status_badge :if={member.is_leader} status={:leader} />
            <.status_badge :if={member.is_sick_bay} status={:sick_bay} />
            <.status_badge :if={member.is_kia} status={:kia} />
          </div>
          <p class="font-body text-body-sm text-on-surface-variant truncate">
            {manifest_line(member)}
          </p>
        </div>
        <span class="font-mono text-mono-sm tabular-nums text-on-surface-variant shrink-0">
          {stat_brief(member)}
        </span>
      </li>
    </ul>
    """
  end

  defp manifest_line(member) do
    weapons = member |> Map.get(:weapons, []) |> List.wrap() |> Enum.map_join(", ", & &1.name)

    [species_label(member), weapons]
    |> Enum.reject(&blank?/1)
    |> Enum.join(" • ")
  end

  @doc "A one-glance stat brief for the manifest: combat skill and toughness."
  def stat_brief(member), do: "CS #{modifier(member.combat)} • T#{member.toughness}"

  @doc "The weapons a crew member carries, as a record-sheet table."
  attr :weapons, :list, required: true
  attr :crew_member_id, :string, required: true

  def weapons_table(assigns) do
    ~H"""
    <div class="w-full overflow-x-auto border border-outline-variant rounded">
      <table class="w-full text-left border-collapse">
        <thead>
          <tr class="border-b border-outline-variant bg-surface-container">
            <th scope="col" class={th_class()}>Weapon</th>
            <th scope="col" class={[th_class(), "text-right"]}>Range</th>
            <th scope="col" class={[th_class(), "text-right"]}>Shots</th>
            <th scope="col" class={[th_class(), "text-right"]}>Dmg</th>
            <th scope="col" class={th_class()}>Traits</th>
            <th scope="col" class={th_class()}><span class="sr-only">Actions</span></th>
          </tr>
        </thead>
        <tbody class="divide-y divide-outline-variant bg-surface-container-lowest">
          <tr :for={weapon <- @weapons} class="hover:bg-surface-container-high/50">
            <td class="px-3 py-2 font-body text-body-md font-medium">{weapon.name}</td>
            <td class="px-3 py-2 font-mono text-mono-sm tabular-nums text-right">
              {range_label(weapon.range)}
            </td>
            <td class="px-3 py-2 font-mono text-mono-sm tabular-nums text-right">{weapon.shot}</td>
            <td class="px-3 py-2 font-mono text-mono-sm tabular-nums text-right text-primary">
              {modifier(weapon.damage)}
            </td>
            <td class="px-3 py-2 font-body text-body-sm text-on-surface-variant">
              {if blank?(weapon.traits), do: "–", else: weapon.traits}
            </td>
            <td class="px-2 py-1.5">
              <div class="flex gap-1 justify-end">
                <.icon_button
                  icon="hero-pencil-square"
                  label={"Edit #{weapon.name}"}
                  size="sm"
                  phx-click="open_edit_weapon_modal"
                  phx-value-weapon_id={weapon.id}
                  phx-value-crew_member_id={@crew_member_id}
                />
                <.icon_button
                  icon="hero-trash"
                  label={"Delete #{weapon.name}"}
                  size="sm"
                  danger
                  phx-click="delete_weapon"
                  phx-value-weapon_id={weapon.id}
                  phx-value-crew_member_id={@crew_member_id}
                  data-confirm="Are you sure you want to delete this weapon?"
                />
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  defp th_class,
    do: "px-3 py-2 font-label text-label-sm uppercase tracking-wider text-on-surface-variant"

  # Most severe status wins the container treatment: KIA > Sick Bay > Leader.
  defp card_treatment(%{is_kia: true}),
    do: "bg-surface-container/70 border border-dashed border-outline"

  defp card_treatment(%{is_sick_bay: true}),
    do: "bg-surface-container-low border border-error chamfer-tr"

  defp card_treatment(%{is_leader: true}),
    do: "bg-surface-container-low border-2 border-primary chamfer-tr"

  defp card_treatment(_member),
    do: "bg-surface-container-low border border-outline-variant chamfer-tr"

  defp identity_line(member) do
    [species_label(member), member.class]
    |> Enum.reject(&blank?/1)
    |> Enum.join(" • ")
  end

  @doc """
  Counts a roster by status. KIA takes precedence: a memorialized crew member
  is not also counted as in sick bay or on active duty.
  """
  def crew_counts(crew_members) do
    kia = Enum.count(crew_members, & &1.is_kia)
    sick_bay = Enum.count(crew_members, &(&1.is_sick_bay and not &1.is_kia))

    %{
      total: length(crew_members),
      active: length(crew_members) - kia - sick_bay,
      sick_bay: sick_bay,
      kia: kia
    }
  end

  @doc ~S|The roster summary line, e.g. "6 Total Personnel • 5 Active Duty • 1 Memorialized".|
  def crew_summary(counts) do
    [
      "#{counts.total} Total Personnel",
      "#{counts.active} Active Duty",
      counts.sick_bay > 0 && "#{counts.sick_bay} In Sick Bay",
      counts.kia > 0 && "#{counts.kia} Memorialized"
    ]
    |> Enum.filter(& &1)
    |> Enum.join(" • ")
  end

  @doc """
  The crew member's species, with the subtype in parentheses when there is one.
  Falls back to the legacy free-text `species_name`.
  """
  def species_label(%{species: %{name: name}, species_subtype: %{name: subtype}}),
    do: "#{name} (#{subtype})"

  def species_label(%{species: %{name: name}}), do: name
  def species_label(%{species_name: name}) when is_binary(name) and name != "", do: name
  def species_label(_member), do: "Unknown"

  @doc "Formats a stat bonus in Five Parsecs notation: `+0`, `+1`, `-1`."
  def modifier(nil), do: "–"
  def modifier(value) when value >= 0, do: "+#{value}"
  def modifier(value), do: Integer.to_string(value)

  @doc ~S|Formats a weapon range: numeric ranges get inches (`24"`), others such as "Brawl" are kept.|
  def range_label(nil), do: "–"

  def range_label(range) do
    if range =~ ~r/^\d+$/, do: inches(range), else: range
  end

  defp inches(nil), do: "–"
  defp inches(value), do: ~s(#{value}")

  defp blank?(value), do: value in [nil, ""]
end
