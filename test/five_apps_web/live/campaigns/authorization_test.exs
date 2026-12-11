defmodule FiveAppsWeb.Campaigns.AuthorizationTest do
  use FiveAppsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import FiveApps.Generator
  alias FiveApps.Campaigns

  setup %{conn: conn} do
    owner = generate(user())
    {:ok, campaign} = Campaigns.create_campaign(%{name: "Private Run"}, actor: owner)
    %{conn: conn, owner: owner, campaign: campaign}
  end

  test "the campaign list shows only the signed-in user's campaigns", %{
    conn: conn,
    owner: owner
  } do
    other = generate(user())
    {:ok, _} = Campaigns.create_campaign(%{name: "Other's Run"}, actor: other)

    {:ok, _view, html} = live(log_in_user(conn, owner), ~p"/campaigns")

    assert html =~ "Private Run"
    refute html =~ "Other's Run"
  end

  test "another user's campaign can't be opened, and redirects to the list", %{
    conn: conn,
    campaign: campaign
  } do
    conn = log_in_user(conn, generate(user()))

    assert {:error, {:live_redirect, %{to: "/campaigns", flash: flash}}} =
             live(conn, ~p"/campaigns/#{campaign.id}")

    assert flash["error"] == "Campaign not found"
  end

  test "the owner can open their campaign", %{conn: conn, owner: owner, campaign: campaign} do
    {:ok, _view, html} = live(log_in_user(conn, owner), ~p"/campaigns/#{campaign.id}")
    assert html =~ "Private Run"
  end
end
