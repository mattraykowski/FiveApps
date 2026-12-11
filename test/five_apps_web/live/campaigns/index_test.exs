defmodule FiveAppsWeb.Campaigns.IndexTest do
  use FiveAppsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import FiveApps.Generator
  alias FiveApps.Campaigns

  setup %{conn: conn} do
    user = generate(user())
    %{conn: log_in_user(conn, user), user: user}
  end

  test "shows an empty state when there are no campaigns", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/campaigns")

    assert has_element?(view, "h1", "Campaign Logs")
    assert render(view) =~ "No campaigns yet"
  end

  test "lists campaigns as cards that open the campaign", %{conn: conn, user: user} do
    {:ok, campaign} = Campaigns.create_campaign(%{name: "Kestrel Syndicate"}, actor: user)

    {:ok, view, _html} = live(conn, ~p"/campaigns")

    assert has_element?(view, "#campaign-#{campaign.id} h2", "Kestrel Syndicate")
    assert has_element?(view, "#campaign-#{campaign.id} [role=status]", "Creating")

    assert has_element?(
             view,
             "#campaign-#{campaign.id} a[href='/campaigns/#{campaign.id}']",
             "Open Log"
           )
  end

  test "lists the most recently updated campaign first", %{conn: conn, user: user} do
    {:ok, older} = Campaigns.create_campaign(%{name: "Older Run"}, actor: user)
    {:ok, _newer} = Campaigns.create_campaign(%{name: "Newer Run"}, actor: user)
    {:ok, _} = Campaigns.update_campaign(older, %{turn_number: 2}, actor: user)

    {:ok, _view, html} = live(conn, ~p"/campaigns")

    names =
      html
      |> Floki.parse_document!()
      |> Floki.find("article h2")
      |> Enum.map(&String.trim(Floki.text(&1)))

    assert names == ["Older Run", "Newer Run"]
  end

  test "creates a campaign from the New Campaign dialog", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/campaigns")

    refute has_element?(view, "#create-campaign-modal")
    view |> element("button", "New Campaign") |> render_click()
    assert has_element?(view, "#create-campaign-modal")

    assert {:error, {:live_redirect, %{to: "/campaigns/" <> _id}}} =
             view
             |> form("#create-campaign-modal form", form: %{name: "Red Dust Marauders"})
             |> render_submit()
  end

  test "deletes a campaign after confirming", %{conn: conn, user: user} do
    {:ok, campaign} = Campaigns.create_campaign(%{name: "Doomed Run"}, actor: user)

    {:ok, view, _html} = live(conn, ~p"/campaigns")

    view
    |> element("#campaign-#{campaign.id} button[phx-click='open_delete_campaign_modal']")
    |> render_click()

    assert has_element?(view, "#delete-campaign-modal", "Doomed Run")

    view |> element("#delete-campaign-modal button", "Delete Campaign") |> render_click()

    refute has_element?(view, "#campaign-#{campaign.id}")
    assert render(view) =~ "Campaign deleted successfully"
  end
end
