defmodule FiveAppsWeb.Components.CampaignsTest do
  use ExUnit.Case, async: true

  import Phoenix.Component
  import Phoenix.LiveViewTest
  import FiveAppsWeb.Components.Campaigns

  defp campaign(attrs \\ %{}) do
    Map.merge(
      %{
        id: "c1",
        name: "The Kestrel Syndicate",
        description: "Fringe crew working the Kestrel run.",
        status: :active,
        difficulty: :hardcore,
        turn_number: 7,
        story_points: 4,
        victory: "Play 20 campaign turns",
        crew_members: [%{id: "m1"}, %{id: "m2"}],
        worlds: [%{id: "w1", name: "Dustfall"}, %{id: "w2", name: "Kestrel IV"}]
      },
      attrs
    )
  end

  defp render_card(campaign) do
    assigns = %{campaign: campaign}
    rendered_to_string(~H|<.campaign_card campaign={@campaign} href="/campaigns/c1" />|)
  end

  describe "campaign_card/1" do
    test "shows the campaign's identity, status, stats and victory condition" do
      html = render_card(campaign())

      assert html =~ ~s(id="campaign-c1")
      assert html =~ "The Kestrel Syndicate"
      assert html =~ "Fringe crew working the Kestrel run."
      assert html =~ ~s(role="status")
      assert html =~ "Active"
      assert html =~ "Turn"
      assert html =~ ~r/>\s*7\s*</
      assert html =~ "Story Pts"
      assert html =~ ~r/>\s*4\s*</
      assert html =~ "Hardcore"
      assert html =~ "text-error"
      assert html =~ "Victory Condition"
      assert html =~ "Play 20 campaign turns"
    end

    test "footer shows crew size and the latest world, with open and delete actions" do
      html = render_card(campaign())

      assert html =~ "2 Crew"
      assert html =~ "Kestrel IV"
      refute html =~ "Dustfall"
      assert html =~ ~s(href="/campaigns/c1")
      assert html =~ "Open Log"
      assert html =~ ~s(phx-click="open_delete_campaign_modal")
      assert html =~ ~s(phx-value-id="c1")
      assert html =~ ~s(aria-label="Delete The Kestrel Syndicate")
    end

    test "leaves out empty optional details" do
      html =
        render_card(campaign(%{description: nil, victory: nil, worlds: [], crew_members: []}))

      refute html =~ "Victory Condition"
      assert html =~ "0 Crew"
      assert html =~ "No worlds logged"
    end

    test "an abandoned campaign is dimmed and opened as an archive" do
      html = render_card(campaign(%{status: :abandoned}))

      assert html =~ "Abandoned"
      assert html =~ "opacity-80"
      assert html =~ "Open Archive"
    end
  end

  describe "difficulty_label/1" do
    test "capitalises the difficulty" do
      assert difficulty_label(:challenging) == "Challenging"
      assert difficulty_label(nil) == "–"
    end
  end
end
