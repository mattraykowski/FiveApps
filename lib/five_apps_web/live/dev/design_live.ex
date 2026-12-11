defmodule FiveAppsWeb.Dev.DesignLive do
  @moduledoc """
  Dev-only living style guide for the design system in `DESIGN.md`.

  Renders every colour role, the type scale and the record-sheet components so
  they can be checked in both themes. Mounted at `/dev/design` when
  `:dev_routes` is enabled.
  """

  use FiveAppsWeb, :live_view

  @accents ~w(primary primary-container secondary secondary-container tertiary tertiary-container)
  @status ~w(error error-container success success-container)
  @surfaces ~w(surface surface-container-lowest surface-container-low surface-container
               surface-container-high surface-container-highest outline outline-variant)

  # Literal class strings so Tailwind's scanner generates every utility.
  @type_scale [
    {"display-lg", "font-display text-display-lg uppercase", "Five Apps"},
    {"headline-lg", "font-headline text-headline-lg uppercase", "Crew Roster"},
    {"headline-md", "font-headline text-headline-md uppercase", "Local Patrons"},
    {"headline-sm", "font-headline text-headline-sm uppercase", "Mira Vance"},
    {"title-md", "font-title text-title-md", "Emphasised body title"},
    {"body-md", "font-body text-body-md", "Default body text for notes and descriptions."},
    {"body-sm", "font-body text-body-sm", "Captions, hints and sub-lines under names."},
    {"label-lg", "font-label text-label-lg uppercase", "Add Crew Member"},
    {"label-sm", "font-label text-label-sm uppercase", "Combat Skill"},
    {"mono-sm", "font-mono text-mono-sm", "SECTOR 04 • HULL 18 / 20"}
  ]

  @filters [
    {:all, "All", 6, "primary"},
    {:leader, "Leader", 1, "primary"},
    {:sick_bay, "Sick Bay", 1, "error"},
    {:kia, "KIA", 1, "outline"}
  ]

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "Design System",
       accents: @accents,
       status: @status,
       surfaces: @surfaces,
       type_scale: @type_scale,
       filters: @filters,
       filter: :all,
       form: to_form(%{"reactions" => "2", "name" => "Mira Vance"}, as: :crew)
     )}
  end

  def handle_event("filter", %{"by" => by}, socket) do
    filter = Enum.find_value(@filters, :all, fn {key, _, _, _} -> to_string(key) == by && key end)
    {:noreply, assign(socket, :filter, filter)}
  end

  # Inline style: Tailwind can't detect interpolated class names like "bg-#{role}".
  defp swatch_style(role), do: "background-color: var(--color-#{role})"

  defp role_name(role) do
    role |> String.split("-") |> Enum.map_join(" ", &String.capitalize/1)
  end
end
