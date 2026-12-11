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
      code: "SYS-02 • Fantasy",
      name: "Five Leagues From the Borderlands",
      status: :planned,
      description:
        "Fantasy warband campaigns: adventurers, settlements and the threats " <>
          "gathering across the borderlands."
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
