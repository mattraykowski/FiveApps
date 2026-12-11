defmodule FiveAppsWeb.Layouts do
  @moduledoc """
  This module holds different layouts used by your application.

  See the `layouts` directory for all templates available.
  The "root" layout is a skeleton rendered as part of the
  application router. The "app" layout is rendered as component
  in regular views and live views.
  """
  use FiveAppsWeb, :html

  embed_templates "layouts/*"

  @dev_routes Application.compile_env(:five_apps, :dev_routes, false)

  @doc """
  Renders the app shell: the sticky command bar from DESIGN.md section 5 and
  the page container.

  Campaign pages pass `campaign` (shown after the wordmark) and `:nav` items,
  which render as the campaign navigation (desktop row and mobile sub-nav).

  ## Examples

      <Layouts.app flash={@flash} current_user={@current_user}>
        <h1>Content</h1>
      </Layouts.app>

      <Layouts.app {assigns}>
        <:nav patch={~p"/campaigns/\#{@campaign.id}?tab=crew"} active>Crew Roster</:nav>
        ...
      </Layouts.app>
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :current_user, :any, default: nil, doc: "the signed-in user, if any"
  attr :campaign, :any, default: nil, doc: "the campaign shown in the command bar"

  slot :nav, doc: "campaign navigation items" do
    attr :patch, :string
    attr :navigate, :string
    attr :active, :boolean
  end

  slot :inner_block, required: true

  def app(assigns) do
    assigns = assign(assigns, :dev_routes, @dev_routes)

    ~H"""
    <div class="min-h-screen flex flex-col">
      <header class="sticky top-0 z-30 border-b border-outline-variant bg-surface-container-low">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 h-16 flex items-center justify-between gap-4">
          <div class="flex items-center gap-3 min-w-0">
            <.link navigate="/" class="flex items-center gap-2.5 shrink-0" aria-label="Five Apps home">
              <.logo />
              <span class={[
                "font-headline text-headline-sm uppercase tracking-wider text-on-surface",
                @campaign && "hidden sm:inline"
              ]}>
                Five Apps
              </span>
            </.link>
            <%= if @campaign do %>
              <span class="text-outline-variant" aria-hidden="true">/</span>
              <span class="font-headline text-headline-sm uppercase tracking-wide text-primary truncate">
                {@campaign.name}
              </span>
            <% end %>
          </div>

          <nav
            :if={@nav != []}
            id="campaign-nav"
            aria-label="Campaign navigation"
            class="hidden md:flex items-center gap-1"
          >
            <.link
              :for={item <- @nav}
              patch={item[:patch]}
              navigate={item[:navigate]}
              aria-current={item[:active] && "page"}
              class={[
                "px-3.5 py-2 rounded border font-label text-label-lg uppercase tracking-wider",
                "transition-colors duration-state-change ease-state-change",
                if(item[:active],
                  do: "bg-surface-container-high border-primary text-primary",
                  else: "border-transparent text-on-surface-variant hover:text-on-surface"
                )
              ]}
            >
              {render_slot(item)}
            </.link>
          </nav>

          <div class="flex items-center gap-2 shrink-0">
            <.theme_toggle />
            <%= if @current_user do %>
              <.link
                navigate="/campaigns"
                class="hidden sm:inline-flex items-center gap-1.5 px-3 py-1.5 rounded border border-outline-variant font-label text-label-sm uppercase tracking-wider text-on-surface hover:border-primary hover:text-primary transition-colors duration-state-change"
              >
                <.icon name="hero-rectangle-stack" class="size-4" /> Campaigns
              </.link>
              <.user_menu current_user={@current_user} dev_routes={@dev_routes} />
            <% else %>
              <.link
                href="/sign-in"
                class="inline-flex items-center px-3 py-1.5 rounded border border-outline-variant font-label text-label-sm uppercase tracking-wider text-on-surface hover:border-primary hover:text-primary"
              >
                Sign In
              </.link>
              <.link
                href="/register"
                class="hidden sm:inline-flex items-center px-3 py-1.5 rounded bg-primary text-on-primary font-label text-label-sm uppercase tracking-wider hover:opacity-90"
              >
                Sign Up
              </.link>
            <% end %>
          </div>
        </div>

        <nav
          :if={@nav != []}
          aria-label="Mobile campaign navigation"
          class={["md:hidden border-t border-outline-variant grid", mobile_cols(length(@nav))]}
        >
          <.link
            :for={item <- @nav}
            patch={item[:patch]}
            navigate={item[:navigate]}
            aria-current={item[:active] && "page"}
            class={[
              "py-2.5 text-center border-b-2 font-label text-label-sm uppercase tracking-wider",
              if(item[:active],
                do: "border-primary text-primary",
                else: "border-transparent text-on-surface-variant"
              )
            ]}
          >
            {render_slot(item)}
          </.link>
        </nav>
      </header>

      <main class="flex-1 w-full max-w-7xl mx-auto px-4 sm:px-6 py-6 flex flex-col gap-6">
        {render_slot(@inner_block)}
      </main>
    </div>

    <.flash_group flash={@flash} />
    """
  end

  # Literal classes so Tailwind generates them.
  defp mobile_cols(1), do: "grid-cols-1"
  defp mobile_cols(2), do: "grid-cols-2"
  defp mobile_cols(3), do: "grid-cols-3"
  defp mobile_cols(4), do: "grid-cols-4"
  defp mobile_cols(_), do: "grid-cols-5"

  @doc "The chamfered data-slate logo with five dice pips."
  attr :class, :string, default: "size-[26px]"

  def logo(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" fill="none" aria-hidden="true">
      <path
        d="M4 2H22L30 10V30H4V2Z"
        class="fill-surface-container-lowest stroke-primary"
        stroke-width="2"
      />
      <circle cx="11" cy="11" r="2" class="fill-primary" />
      <circle cx="21" cy="11" r="2" class="fill-primary" />
      <circle cx="16" cy="16" r="2" class="fill-secondary" />
      <circle cx="11" cy="21" r="2" class="fill-primary" />
      <circle cx="21" cy="21" r="2" class="fill-primary" />
    </svg>
    """
  end

  attr :current_user, :any, required: true
  attr :dev_routes, :boolean, default: false

  defp user_menu(assigns) do
    ~H"""
    <.dropdown align="end">
      <div
        tabindex="0"
        role="button"
        aria-label="Account menu"
        class="size-9 inline-flex items-center justify-center rounded border border-outline-variant bg-surface-container-lowest font-label text-label-lg uppercase text-on-surface hover:border-primary hover:text-primary cursor-pointer"
      >
        {friendly_user_letter(@current_user)}
      </div>
      <ul
        tabindex="0"
        class="menu dropdown-content z-40 mt-2 w-60 p-2 rounded-md border border-outline bg-surface-container-high"
      >
        <li class="menu-title">
          <span class="font-label text-label-sm uppercase tracking-wider text-on-surface-variant">
            Signed in as
          </span>
          <span class="font-body text-body-sm text-on-surface truncate">{@current_user.email}</span>
        </li>
        <li class="sm:hidden"><.link navigate="/campaigns">Campaigns</.link></li>
        <%= if @dev_routes do %>
          <li><a href="/admin">Admin</a></li>
          <li><a href="/dev/mailbox">Mailbox</a></li>
          <li><a href="/dev/design">Design System</a></li>
        <% end %>
        <li><a href="/sign-out">Sign Out</a></li>
      </ul>
    </.dropdown>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div
      role="group"
      aria-label="Theme"
      class="relative flex items-center rounded-full border border-outline-variant bg-surface-container-lowest"
    >
      <div class="absolute w-1/3 h-full rounded-full border border-outline-variant bg-surface-container-high left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 transition-[left] duration-surface-enter ease-surface-enter" />

      <button
        type="button"
        aria-label="Use system theme"
        phx-click={JS.dispatch("phx:set-theme", detail: %{theme: "system"})}
        class="relative flex p-2 cursor-pointer w-1/3 text-on-surface-variant hover:text-on-surface"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4" />
      </button>

      <button
        type="button"
        aria-label="Use Printed Sheet (light) theme"
        phx-click={JS.dispatch("phx:set-theme", detail: %{theme: "light"})}
        class="relative flex p-2 cursor-pointer w-1/3 text-on-surface-variant hover:text-on-surface"
      >
        <.icon name="hero-sun-micro" class="size-4" />
      </button>

      <button
        type="button"
        aria-label="Use Starship Terminal (dark) theme"
        phx-click={JS.dispatch("phx:set-theme", detail: %{theme: "dark"})}
        class="relative flex p-2 cursor-pointer w-1/3 text-on-surface-variant hover:text-on-surface"
      >
        <.icon name="hero-moon-micro" class="size-4" />
      </button>
    </div>
    """
  end

  def friendly_user_letter(nil), do: "?"

  def friendly_user_letter(user) do
    user.email
    |> Ash.CiString.value()
    |> String.capitalize()
    |> String.first()
  end
end
