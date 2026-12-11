defmodule FiveAppsWeb.Components.Campaigns do
  @moduledoc """
  Campaign list components: one chamfered log card per campaign, following the
  Campaign List screen in `DESIGN.md`.

  The delete button emits `open_delete_campaign_modal` with `phx-value-id`.
  """

  use Phoenix.Component

  import FiveAppsWeb.Components.RecordSheet
  import FiveAppsWeb.DaisyUIComponents.Icon

  @doc """
  A campaign's log card: status, turn / story points / difficulty, victory
  condition, crew size and latest world, and Open Log / delete actions.

  Expects `crew_members` and `worlds` to be loaded.
  """
  attr :campaign, :map, required: true
  attr :href, :string, required: true

  def campaign_card(assigns) do
    campaign = assigns.campaign

    assigns =
      assign(assigns,
        archived?: campaign.status == :abandoned,
        latest_world: List.last(campaign.worlds)
      )

    ~H"""
    <article
      id={"campaign-#{@campaign.id}"}
      class={[
        "h-full bg-surface-container-low border border-outline-variant rounded-md p-5 chamfer-tr",
        "flex flex-col justify-between gap-5 transition-colors duration-state-change",
        if(@archived?, do: "opacity-80", else: "hover:border-primary")
      ]}
    >
      <div class="flex flex-col gap-4">
        <header class="flex items-start justify-between gap-3">
          <div class="min-w-0">
            <span class="font-mono text-mono-sm uppercase text-secondary">
              Five Parsecs From Home
            </span>
            <h2 class="font-headline text-headline-md uppercase tracking-wide text-on-surface mt-0.5 break-words">
              {@campaign.name}
            </h2>
            <p
              :if={not blank?(@campaign.description)}
              class="font-body text-body-sm text-on-surface-variant mt-1 line-clamp-2"
            >
              {@campaign.description}
            </p>
          </div>
          <.status_badge status={@campaign.status} class="shrink-0" />
        </header>

        <div class="grid grid-cols-3 gap-2">
          <.stat_box
            label="Turn"
            value={@campaign.turn_number}
            size="md"
            tone={if @archived?, do: "default", else: "primary"}
          />
          <.stat_box
            label="Story Pts"
            value={@campaign.story_points}
            size="md"
            tone={if @archived?, do: "default", else: "secondary"}
          />
          <.stat_box
            label="Difficulty"
            value={difficulty_label(@campaign.difficulty)}
            size="sm"
            tone={difficulty_tone(@campaign.difficulty, @archived?)}
            class="uppercase"
          />
        </div>

        <div
          :if={not blank?(@campaign.victory)}
          class="bg-surface-container border border-outline-variant rounded p-3 flex flex-col gap-1"
        >
          <span class="font-label text-label-sm uppercase tracking-wider text-on-surface-variant">
            Victory Condition
          </span>
          <span class="font-body text-body-md text-on-surface">{@campaign.victory}</span>
        </div>
      </div>

      <footer class="pt-3 border-t border-outline-variant flex items-center justify-between gap-3">
        <div class="font-mono text-mono-sm uppercase text-on-surface-variant min-w-0 flex flex-col">
          <span>{length(@campaign.crew_members)} Crew</span>
          <span class="break-words">
            {if @latest_world, do: "World: #{@latest_world.name}", else: "No worlds logged"}
          </span>
        </div>
        <div class="flex items-center gap-2 shrink-0">
          <.icon_button
            icon="hero-trash"
            label={"Delete #{@campaign.name}"}
            danger
            phx-click="open_delete_campaign_modal"
            phx-value-id={@campaign.id}
          />
          <.link
            navigate={@href}
            class={[
              "inline-flex items-center gap-1.5 px-4 py-1.5 rounded font-label text-label-lg uppercase tracking-wider",
              "transition-colors duration-state-change",
              if(@archived?,
                do: "border border-secondary text-secondary hover:bg-secondary/10",
                else: "bg-primary text-on-primary hover:opacity-90"
              )
            ]}
          >
            {if @archived?, do: "Open Archive", else: "Open Log"}
            <.icon name="hero-arrow-right" class="size-4" />
          </.link>
        </div>
      </footer>
    </article>
    """
  end

  @doc "A campaign difficulty for display: `:hardcore` → `\"Hardcore\"`."
  def difficulty_label(nil), do: "–"
  def difficulty_label(difficulty), do: difficulty |> to_string() |> String.capitalize()

  defp difficulty_tone(difficulty, false) when difficulty in [:hardcore, :insanity], do: "error"
  defp difficulty_tone(_difficulty, _archived?), do: "default"

  defp blank?(value), do: value in [nil, ""]
end
