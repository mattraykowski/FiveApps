defmodule FiveAppsWeb.Home.Index do
  @moduledoc """
  Landing page for signed-out visitors: what the app is, the game systems it
  supports, and the way in. Signed-in users go straight to their campaigns.
  """

  use FiveAppsWeb, :live_view

  on_mount {FiveAppsWeb.LiveUserAuth, :live_user_optional}

  @game_systems [
    %{
      code: "SYS-01 • Sci-Fi",
      name: "Five Parsecs From Home",
      status: :available,
      description:
        "Solo sci-fi skirmish campaigns. Track crew rosters, sick bay recovery, " <>
          "ship debt, the stash, and the patrons and rivals on every world."
    },
    %{
      code: "SYS-02 • Colony",
      name: "Five Parsecs: Planetfall",
      status: :planned,
      description:
        "Builds on Five Parsecs: found a colony on an uncharted world, then " <>
          "track its growth, research and the expeditions you send out."
    },
    %{
      code: "SYS-03 • Platoon",
      name: "Five Parsecs: Tactics",
      status: :planned,
      description:
        "Builds on Five Parsecs: larger engagements with squads, vehicles " <>
          "and support assets under one force roster."
    },
    %{
      code: "SYS-04 • Fantasy",
      name: "Five Leagues From the Borderlands",
      status: :planned,
      description:
        "Fantasy warband campaigns: adventurers, settlements and the threats " <>
          "gathering across the borderlands."
    },
    %{
      code: "SYS-05 • Expedition",
      name: "Forgotten Ruin",
      status: :planned,
      description:
        "Modern soldiers stranded in a fantasy far future: squad survival, " <>
          "supplies and mission logs."
    }
  ]

  def mount(_params, _session, socket) do
    if socket.assigns.current_user do
      {:ok, redirect(socket, to: ~p"/campaigns")}
    else
      {:ok, assign(socket, page_title: "Wargame Companion", game_systems: @game_systems)}
    end
  end
end
