defmodule FiveAppsWeb.Components.RecordSheet do
  @moduledoc """
  App-level components for the "Frontier Terminal & Record Sheet" design system.

  These cover the record-sheet patterns that DaisyUI has no equivalent for:
  panels, stat boxes, status badges, page headers and filter chips. Every class
  here uses the theme-aware colour roles from `assets/css/app.css`, so the same
  markup renders correctly in both the Starship Terminal (dark) and Printed
  Sheet (light) themes. See `DESIGN.md` sections 4 and 7.
  """

  use Phoenix.Component

  import FiveAppsWeb.DaisyUIComponents.Icon
  import FiveAppsWeb.DaisyUIComponents.Modal, only: [modal: 1]

  alias Phoenix.HTML.Form
  alias Phoenix.LiveView.JS

  # ---------------------------------------------------------------------------
  # Panel
  # ---------------------------------------------------------------------------

  @doc """
  A section container: `surface-container-low` with a hairline border.

  Pass `chamfer` for the clipped top-right corner. Use it on the main panel of a
  view only. The header (title, caption, actions) renders only when a title is
  given.

  ## Examples

      <.panel title="Local Patrons" caption="Active contacts on this world.">
        <:actions><.button>Add Patron</.button></:actions>
        ...
      </.panel>
  """
  attr :title, :string, default: nil
  attr :caption, :string, default: nil
  attr :chamfer, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :actions
  slot :inner_block, required: true

  def panel(assigns) do
    ~H"""
    <section
      class={[
        "bg-surface-container-low border border-outline-variant rounded-md p-5 flex flex-col gap-4",
        @chamfer && "chamfer-tr",
        @class
      ]}
      {@rest}
    >
      <header
        :if={@title}
        class="flex flex-wrap items-start justify-between gap-3 border-b border-outline-variant pb-3"
      >
        <div class="flex flex-col gap-0.5">
          <h2 class="font-headline text-headline-md uppercase tracking-wide text-on-surface">
            {@title}
          </h2>
          <p :if={@caption} class="font-body text-body-sm text-on-surface-variant">{@caption}</p>
        </div>
        <div :if={@actions != []} class="flex items-center gap-2">
          {render_slot(@actions)}
        </div>
      </header>
      {render_slot(@inner_block)}
    </section>
    """
  end

  # ---------------------------------------------------------------------------
  # Stat box
  # ---------------------------------------------------------------------------

  @doc """
  A boxed record-sheet stat: uppercase micro-label over a large tabular number.

  * `size`: `"sm"` (cards), `"md"` (dashboards) or `"lg"` (editable sheets).
  * `tone`: `"default"`, `"primary"` (notable bonus such as Combat),
    `"secondary"` (Luck), `"error"` (danger such as a Hardcore difficulty) or
    `"muted"` (derived totals such as XP; darker box).
  * Pass `field` instead of `value` for the editable variant: the box becomes a
    `<label>` wrapping a borderless number input bound to the form field.

  ## Examples

      <.stat_box label="React" value={@crew.reactions} />
      <.stat_box label="Combat" value="+1" tone="primary" />
      <.stat_box label="Reactions" field={@form[:reactions]} />
  """
  attr :label, :string, required: true
  attr :value, :any, default: nil
  attr :field, Phoenix.HTML.FormField, default: nil
  attr :size, :string, default: nil, values: [nil, "sm", "md", "lg"]
  attr :tone, :string, default: "default", values: ~w(default primary secondary muted error)
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(min max step disabled readonly)

  def stat_box(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    assigns =
      assigns
      |> assign(:size, assigns.size || "lg")
      |> assign(:id, field.id)
      |> assign(:name, field.name)
      |> assign(:input_value, Form.normalize_value("number", field.value))

    ~H"""
    <label class={[
      box_class(@tone),
      "p-3 flex flex-col items-center gap-1 focus-within:border-primary",
      @class
    ]}>
      <span class="font-label text-label-sm uppercase tracking-wider text-on-surface-variant">
        {@label}
      </span>
      <input
        type="number"
        id={@id}
        name={@name}
        value={@input_value}
        class={[
          "w-full min-w-0 text-center bg-transparent border-0 p-0 font-headline tabular-nums",
          "focus:outline-none focus:ring-0",
          value_size(@size),
          value_tone(@tone)
        ]}
        {@rest}
      />
    </label>
    """
  end

  def stat_box(assigns) do
    assigns = assign(assigns, :size, assigns.size || "sm")

    ~H"""
    <div
      class={[box_class(@tone), "p-2 flex flex-col items-center gap-0.5 text-center", @class]}
      {@rest}
    >
      <span class="font-label text-label-sm uppercase tracking-wider text-on-surface-variant">
        {@label}
      </span>
      <span class={["font-headline tabular-nums", value_size(@size), value_tone(@tone)]}>
        {@value}
      </span>
    </div>
    """
  end

  defp box_class("muted"), do: ["bg-surface-container", "border border-outline-variant rounded"]

  defp box_class(_tone),
    do: ["bg-surface-container-lowest", "border border-outline-variant rounded"]

  defp value_size("sm"), do: "text-headline-sm"
  defp value_size("md"), do: "text-headline-md"
  defp value_size("lg"), do: "text-headline-lg"

  defp value_tone("primary"), do: "text-primary"
  defp value_tone("secondary"), do: "text-secondary"
  defp value_tone("error"), do: "text-error"
  defp value_tone(_tone), do: "text-on-surface"

  # ---------------------------------------------------------------------------
  # Status badge
  # ---------------------------------------------------------------------------

  @neutral "bg-surface-container-highest text-on-surface-variant border border-outline-variant"
  @caution "bg-primary-container text-on-primary-container"
  @danger "bg-error-container text-on-error-container"
  @good "bg-success-container text-on-success-container"

  @statuses %{
    leader: {"Leader", @caution, "hero-star-solid"},
    sick_bay: {"Sick Bay", @danger, "hero-heart-solid"},
    kia: {"KIA", @neutral, nil},
    ready: {"Ready", @good, nil},
    creating: {"Creating", @caution, nil},
    active: {"Active", @good, nil},
    abandoned: {"Abandoned", @neutral, nil},
    no_license: {"No License", @neutral, nil},
    license_required: {"License Required", @caution, nil},
    permit_held: {"Permit Held", @good, nil},
    invaded: {"Invaded", @danger, nil},
    available: {"Available", @good, nil},
    planned: {"Planned", @neutral, nil}
  }

  @doc """
  A pill-shaped status tag. The colour and icon come from the status, following
  the domain state map in `DESIGN.md` section 7.

  Statuses: #{@statuses |> Map.keys() |> Enum.sort() |> Enum.map_join(", ", &"`#{inspect(&1)}`")}.

  ## Examples

      <.status_badge status={:leader} />
      <.status_badge status={:sick_bay} label="Sick Bay • 2 Turns" />
  """
  attr :status, :atom, required: true, values: Map.keys(@statuses)
  attr :label, :string, default: nil, doc: "overrides the default label"
  attr :class, :any, default: nil
  attr :rest, :global

  def status_badge(assigns) do
    {default_label, colours, icon} = Map.fetch!(@statuses, assigns.status)

    assigns =
      assign(assigns,
        text: assigns.label || default_label,
        colours: colours,
        icon_name: icon
      )

    ~H"""
    <span
      role="status"
      class={[
        "inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full whitespace-nowrap",
        "font-label text-label-sm uppercase tracking-wider",
        @colours,
        @class
      ]}
      {@rest}
    >
      <.icon :if={@icon_name} name={@icon_name} class="size-3.5" />
      {@text}
    </span>
    """
  end

  # ---------------------------------------------------------------------------
  # Empty state
  # ---------------------------------------------------------------------------

  @doc """
  A dashed placeholder for an empty list or a filter with no matches.

  ## Examples

      <.empty_state>No crew members yet.</.empty_state>
  """
  attr :class, :any, default: nil
  slot :inner_block, required: true

  def empty_state(assigns) do
    ~H"""
    <div class={[
      "rounded-md border border-dashed border-outline-variant bg-surface-container-low/60 px-5 py-8 text-center",
      "font-body text-body-md text-on-surface-variant",
      @class
    ]}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  # ---------------------------------------------------------------------------
  # Dialog
  # ---------------------------------------------------------------------------

  @doc """
  A modal dialog on the raised surface (DESIGN.md section 4): `surface-container-high`,
  1px `outline` border, titled header above a hairline, and a square close button.
  Opens when rendered; render it with `:if` and pass `on_cancel` to clear the
  assign that shows it.

  `tone="danger"` adds a warning mark for destructive confirmations. Put the
  buttons in `<.dialog_actions>` (inside the form, for form dialogs).

  ## Examples

      <.dialog :if={@show_edit} id="edit-crew" title="Edit Crew Member"
        size="lg" on_cancel={JS.push("close_edit_modal")}>
        <.simple_form ...>
          ...
          <.dialog_actions>...</.dialog_actions>
        </.simple_form>
      </.dialog>
  """
  attr :id, :string, required: true
  attr :title, :string, required: true
  attr :tone, :string, default: "default", values: ~w(default danger)
  attr :size, :string, default: "md", values: ~w(md lg)
  attr :on_cancel, JS, default: %JS{}
  slot :inner_block, required: true

  def dialog(assigns) do
    ~H"""
    <.modal id={@id} show closeable={false} on_cancel={@on_cancel} aria-labelledby={"#{@id}-title"}>
      <:modal_box class={dialog_box_class(@size)}>
        <header class="flex items-center justify-between gap-3 border-b border-outline-variant pb-3 mb-4">
          <div class="flex items-center gap-2.5 min-w-0">
            <.icon
              :if={@tone == "danger"}
              name="hero-exclamation-triangle"
              class="size-6 shrink-0 text-error"
            />
            <h2
              id={"#{@id}-title"}
              class="font-headline text-headline-md uppercase tracking-wide text-on-surface"
            >
              {@title}
            </h2>
          </div>
          <button
            type="button"
            aria-label="Close"
            phx-click={JS.exec("data-cancel", to: "##{@id}")}
            class="size-9 shrink-0 inline-flex items-center justify-center rounded border border-outline-variant bg-surface-container-low text-on-surface-variant hover:border-primary hover:text-primary transition-colors duration-state-change focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-secondary"
          >
            <.icon name="hero-x-mark" class="size-4" />
          </button>
        </header>
        {render_slot(@inner_block)}
      </:modal_box>
    </.modal>
    """
  end

  defp dialog_box_class(size) do
    width = if size == "lg", do: "w-11/12 max-w-3xl", else: "w-11/12 max-w-lg"
    "bg-surface-container-high border border-outline rounded-md shadow-none p-5 sm:p-6 " <> width
  end

  @doc "The right-aligned action row at the foot of a dialog: Cancel, then the main action."
  attr :class, :any, default: nil
  slot :inner_block, required: true

  def dialog_actions(assigns) do
    ~H"""
    <div class={[
      "flex flex-wrap items-center justify-end gap-2 pt-4 mt-2 border-t border-outline-variant",
      @class
    ]}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc """
  A titled group of form fields: a fieldset whose legend is an uppercase
  micro-label over a hairline.
  """
  attr :title, :string, required: true
  attr :class, :any, default: nil
  slot :inner_block, required: true

  def form_section(assigns) do
    ~H"""
    <fieldset class={["flex flex-col gap-3 mt-4", @class]}>
      <legend class="w-full mb-3 pb-1.5 border-b border-outline-variant font-label text-label-sm uppercase tracking-wider text-on-surface-variant">
        {@title}
      </legend>
      {render_slot(@inner_block)}
    </fieldset>
    """
  end

  # ---------------------------------------------------------------------------
  # Icon button
  # ---------------------------------------------------------------------------

  @doc """
  A square bordered icon button (DESIGN.md section 4). `label` is required: it
  becomes the accessible name and tooltip. Hover turns `primary`, or `error`
  with `danger`. `size="sm"` is for table rows.

  ## Examples

      <.icon_button icon="hero-pencil-square" label="Edit Kestrel IV" phx-click="edit" />
  """
  attr :icon, :string, required: true
  attr :label, :string, required: true
  attr :danger, :boolean, default: false
  attr :size, :string, default: "md", values: ~w(sm md)
  attr :rest, :global

  def icon_button(assigns) do
    ~H"""
    <button
      type="button"
      aria-label={@label}
      title={@label}
      class={[
        "inline-flex items-center justify-center rounded border border-outline-variant bg-surface-container-low text-on-surface-variant",
        "transition-colors duration-state-change ease-state-change",
        "focus-visible:outline-2 focus-visible:outline-offset-2",
        if(@size == "sm", do: "size-7", else: "size-9"),
        if(@danger,
          do: "hover:border-error hover:text-error focus-visible:outline-error",
          else: "hover:border-primary hover:text-primary focus-visible:outline-secondary"
        )
      ]}
      {@rest}
    >
      <.icon name={@icon} class={if @size == "sm", do: "size-3.5", else: "size-4"} />
    </button>
    """
  end

  # ---------------------------------------------------------------------------
  # Page header
  # ---------------------------------------------------------------------------

  @doc """
  The page title block: a `headline-lg` uppercase title with an optional summary
  line, right-aligned actions, and a hairline rule beneath.

  ## Examples

      <.page_header title="Crew Roster">
        <:subtitle>6 Total Personnel • 5 Active Duty • 1 Memorialized</:subtitle>
        <:actions><.button>Add Crew Member</.button></:actions>
      </.page_header>
  """
  attr :title, :string, required: true
  attr :class, :any, default: nil
  slot :subtitle
  slot :actions

  def page_header(assigns) do
    ~H"""
    <div class={[
      "flex flex-col sm:flex-row sm:items-end justify-between gap-4 pb-4 border-b border-outline-variant",
      @class
    ]}>
      <div class="flex flex-col gap-1 min-w-0">
        <h1 class="font-headline text-headline-lg uppercase tracking-wide text-on-surface">
          {@title}
        </h1>
        <p :if={@subtitle != []} class="font-body text-body-md text-on-surface-variant">
          {render_slot(@subtitle)}
        </p>
      </div>
      <div :if={@actions != []} class="flex flex-wrap items-center gap-2">
        {render_slot(@actions)}
      </div>
    </div>
    """
  end

  # ---------------------------------------------------------------------------
  # Filter chip
  # ---------------------------------------------------------------------------

  @doc """
  A toggleable view filter. The active chip is tinted `primary`. Inactive chips
  show their `tone` colour on hover. Passing `count` appends it to the label.

  ## Examples

      <.filter_chip label="Sick Bay" count={1} tone="error" active={@filter == :sick_bay}
        phx-click="filter" phx-value-by="sick_bay" />
  """
  attr :label, :string, required: true
  attr :count, :integer, default: nil
  attr :active, :boolean, default: false
  attr :tone, :string, default: "primary", values: ~w(primary error outline)
  attr :class, :any, default: nil
  attr :rest, :global

  def filter_chip(assigns) do
    ~H"""
    <button
      type="button"
      aria-pressed={to_string(@active)}
      class={[
        "px-3 py-1.5 rounded border font-label text-label-sm uppercase tracking-wider",
        "transition-colors duration-state-change ease-state-change",
        "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-secondary",
        if(@active,
          do: "border-primary bg-primary/15 text-primary",
          else: ["border-outline-variant text-on-surface-variant", chip_hover(@tone)]
        ),
        @class
      ]}
      {@rest}
    >
      {@label}{if @count, do: " (#{@count})"}
    </button>
    """
  end

  defp chip_hover("primary"), do: "hover:border-primary hover:text-on-surface"
  defp chip_hover("error"), do: "hover:border-error hover:text-on-surface"
  defp chip_hover("outline"), do: "hover:border-outline hover:text-on-surface"
end
