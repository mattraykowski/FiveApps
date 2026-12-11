defmodule FiveAppsWeb.Components.CrewTest do
  use ExUnit.Case, async: true

  import Phoenix.Component
  import Phoenix.LiveViewTest
  import FiveAppsWeb.Components.Crew

  defp crew(attrs \\ %{}) do
    Map.merge(
      %{
        id: "c1",
        name: "Mira Vance",
        class: "Bounty Hunter",
        species: %{name: "Primary Alien"},
        species_subtype: %{name: "K'Erin"},
        species_name: nil,
        reactions: 1,
        speed: 4,
        combat: 1,
        toughness: 4,
        savvy: 0,
        luck: 2,
        experience: 12,
        background: "Military Brat",
        motivation: nil,
        gear: "Flak Screen",
        notes: "Owes the Unity a favour.",
        is_leader: false,
        is_kia: false,
        is_sick_bay: false,
        weapons: []
      },
      attrs
    )
  end

  defp render_card(member) do
    assigns = %{member: member}
    rendered_to_string(~H"<.crew_card crew_member={@member} />")
  end

  describe "crew_card/1" do
    test "renders identity line, record-sheet stats and details" do
      html = render_card(crew())

      assert html =~ "Mira Vance"
      assert html =~ "Primary Alien (K&#39;Erin) • Bounty Hunter"
      assert html =~ ~s(id="crew-member-c1")

      for label <- ~w(React Speed Combat Tough Savvy Luck XP), do: assert(html =~ label)

      # Five Parsecs notation: speed in inches, combat and savvy as modifiers
      assert html =~ ~r/>\s*4&quot;\s*</
      assert html =~ ~r/>\s*\+1\s*</
      assert html =~ ~r/>\s*\+0\s*</
      assert html =~ "Military Brat"
      assert html =~ "Flak Screen"
      assert html =~ "Owes the Unity a favour."
      assert html =~ "No weapons equipped"
      assert html =~ ~s(phx-click="open_edit_modal")
      assert html =~ ~s(phx-click="open_delete_modal")
      assert html =~ ~s(phx-click="open_weapon_modal")
    end

    test "default card is chamfered with a hairline border and no status badges" do
      html = render_card(crew())

      assert html =~ "chamfer-tr"
      assert html =~ "border-outline-variant"
      refute html =~ ~s(role="status")
    end

    test "leader card gets the primary border and LEADER badge" do
      html = render_card(crew(%{is_leader: true}))

      assert html =~ "border-2 border-primary"
      assert html =~ "Leader"
      assert html =~ "chamfer-tr"
    end

    test "sick bay card gets the error border and SICK BAY badge" do
      html = render_card(crew(%{is_sick_bay: true}))

      assert html =~ "border-error"
      assert html =~ "Sick Bay"
    end

    test "KIA card is memorialized: dashed, muted, struck-through, not chamfered" do
      html = render_card(crew(%{is_kia: true, is_leader: true, is_sick_bay: true}))

      assert html =~ "border-dashed"
      assert html =~ "line-through"
      refute html =~ "chamfer-tr"
      # every status still gets its badge
      assert html =~ "KIA"
      assert html =~ "Leader"
      assert html =~ "Sick Bay"
    end

    test "falls back to species_name and omits a missing class" do
      html =
        render_card(
          crew(%{species: nil, species_subtype: nil, species_name: "Human", class: nil})
        )

      assert html =~ "Human"
      refute html =~ " • "
    end

    test "lists weapons in a record-sheet table" do
      weapon = %{
        id: "w1",
        name: "Military Rifle",
        range: "24",
        shot: 1,
        damage: 0,
        traits: "Heavy"
      }

      html = render_card(crew(%{weapons: [weapon]}))

      assert html =~ "Military Rifle"
      assert html =~ ~r/>\s*24&quot;\s*</
      assert html =~ ~r/>\s*\+0\s*</
      assert html =~ "Heavy"
      assert html =~ ~s(phx-click="open_edit_weapon_modal")
      assert html =~ ~s(phx-click="delete_weapon")
      refute html =~ "No weapons equipped"
    end
  end

  describe "crew_manifest/1" do
    test "lists crew with status badges, identity and a stat brief" do
      roster = [
        crew(%{is_leader: true, weapons: [%{name: "Military Rifle"}]}),
        crew(%{id: "c2", name: "Talia Orlov", is_sick_bay: true})
      ]

      assigns = %{roster: roster}
      html = rendered_to_string(~H"<.crew_manifest crew_members={@roster} />")

      assert html =~ "Mira Vance"
      assert html =~ "Talia Orlov"
      assert html =~ "Leader"
      assert html =~ "Sick Bay"
      assert html =~ "Military Rifle"
      assert html =~ "CS +1 • T4"
    end

    test "says so when the roster is empty" do
      assigns = %{}
      assert rendered_to_string(~H"<.crew_manifest crew_members={[]} />") =~ "No crew members yet"
    end
  end

  describe "helpers" do
    test "species_label/1" do
      assert species_label(crew()) == "Primary Alien (K'Erin)"
      assert species_label(crew(%{species_subtype: nil})) == "Primary Alien"
      assert species_label(crew(%{species: nil, species_name: "Human"})) == "Human"
      assert species_label(crew(%{species: nil, species_name: nil})) == "Unknown"
    end

    test "range_label/1 adds inches to numeric ranges only" do
      assert range_label("24") == ~s(24")
      assert range_label("Brawl") == "Brawl"
      assert range_label(nil) == "–"
    end

    test "crew_counts/1 and crew_summary/1" do
      roster = [
        crew(),
        crew(%{is_leader: true}),
        crew(%{is_sick_bay: true}),
        crew(%{is_kia: true, is_sick_bay: true})
      ]

      counts = crew_counts(roster)
      assert counts == %{total: 4, active: 2, sick_bay: 1, kia: 1}

      assert crew_summary(counts) ==
               "4 Total Personnel • 2 Active Duty • 1 In Sick Bay • 1 Memorialized"

      assert crew_summary(crew_counts([crew()])) == "1 Total Personnel • 1 Active Duty"
    end

    test "modifier/1 formats signed bonuses" do
      assert modifier(0) == "+0"
      assert modifier(2) == "+2"
      assert modifier(-1) == "-1"
      assert modifier(nil) == "–"
    end
  end
end
