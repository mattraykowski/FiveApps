defmodule FiveAppsWeb.Components.WorldsTest do
  use ExUnit.Case, async: true

  import Phoenix.Component
  import Phoenix.LiveViewTest
  import FiveAppsWeb.Components.Worlds

  defp world(attrs \\ %{}) do
    Map.merge(
      %{
        id: "w1",
        name: "Kestrel IV",
        traits: "Busy Markets, Dangerous",
        license_requirement: :yes_and_obtained,
        invading_force: nil,
        war_progress: nil,
        notes: "Fringe mining colony.",
        local_patrons: [],
        local_rivals: []
      },
      attrs
    )
  end

  defp render_sheet(world) do
    assigns = %{world: world}
    rendered_to_string(~H"<.world_sheet world={@world} />")
  end

  describe "world_sheet/1" do
    test "renders the dossier: name, license badge, trait boxes, notes and actions" do
      html = render_sheet(world())

      assert html =~ ~s(id="world-w1")
      assert html =~ "Kestrel IV"
      assert html =~ "Permit Held"
      assert html =~ "Busy Markets"
      assert html =~ "Dangerous"
      assert html =~ "Fringe mining colony."
      assert html =~ ~s(phx-click="open_edit_world_modal")
      assert html =~ ~s(phx-click="open_delete_world_modal")
      assert html =~ ~s(phx-click="open_patron_modal")
      assert html =~ ~s(phx-click="open_rival_modal")
      assert html =~ "No known patrons on this world"
      assert html =~ "No known rivals on this world"
      refute html =~ "Invasion Status"
    end

    test "license badge follows the license requirement" do
      assert render_sheet(world(%{license_requirement: :no})) =~ "No License"
      assert render_sheet(world(%{license_requirement: :yes})) =~ "License Required"
    end

    test "invasion status gets an error-bordered block and an Invaded badge" do
      html = render_sheet(world(%{invading_force: "Swarm", war_progress: "Stage 2"}))

      assert html =~ "Invasion Status"
      assert html =~ "Invaded"
      assert html =~ "Swarm"
      assert html =~ "Stage 2"
      assert html =~ "border-error"
    end

    test "lists patrons and rivals as entries with remove buttons" do
      html =
        render_sheet(
          world(%{
            local_patrons: [%{id: "p1", name: "Corporate Fixer", benefit: "+1 credit per job"}],
            local_rivals: [%{id: "r1", rival_type: "Criminal Gang", notes: "Owed money"}]
          })
        )

      assert html =~ "Corporate Fixer"
      assert html =~ "+1 credit per job"
      assert html =~ "Criminal Gang"
      assert html =~ "Owed money"
      assert html =~ ~s(phx-click="delete_patron")
      assert html =~ ~s(phx-click="delete_rival")
      refute html =~ "No known patrons"
    end

    test "omits traits and notes when blank" do
      html = render_sheet(world(%{traits: nil, notes: ""}))

      refute html =~ "Traits"
      refute html =~ "Notes"
    end
  end

  describe "world_brief/1" do
    test "summarises a world with traits, badges and contact names" do
      assigns = %{
        world:
          world(%{
            invading_force: "Swarm",
            local_patrons: [%{id: "p1", name: "Corporate Fixer"}],
            local_rivals: [%{id: "r1", rival_type: "Criminal Gang"}]
          })
      }

      html =
        rendered_to_string(~H|<.world_brief world={@world} href="/campaigns/1?tab=worlds" />|)

      assert html =~ "Kestrel IV"
      assert html =~ "Permit Held"
      assert html =~ "Invaded"
      assert html =~ "Busy Markets"
      assert html =~ "Local Patrons (1)"
      assert html =~ "Corporate Fixer"
      assert html =~ "Local Rivals (1)"
      assert html =~ "Criminal Gang"
      assert html =~ ~s(href="/campaigns/1?tab=worlds")
    end
  end

  describe "helpers" do
    test "trait_list/1 splits on commas and newlines" do
      assert trait_list("Busy Markets, Dangerous") == ["Busy Markets", "Dangerous"]
      assert trait_list("Arid\nMining colony,,") == ["Arid", "Mining colony"]
      assert trait_list(nil) == []
    end

    test "license_status/1 maps to status badges" do
      assert license_status(:no) == :no_license
      assert license_status(:yes) == :license_required
      assert license_status(:yes_and_obtained) == :permit_held
    end

    test "worlds_summary/1 counts worlds, patrons and rivals" do
      worlds = [
        world(%{local_patrons: [%{id: "p1"}], local_rivals: [%{id: "r1"}, %{id: "r2"}]}),
        world(%{id: "w2"})
      ]

      assert worlds_summary(worlds) == "2 Worlds Logged • 1 Patron • 2 Rivals"
      assert worlds_summary([world()]) == "1 World Logged • 0 Patrons • 0 Rivals"
    end
  end
end
