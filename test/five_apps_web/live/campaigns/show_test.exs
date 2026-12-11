defmodule FiveAppsWeb.Campaigns.ShowTest do
  use FiveAppsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import FiveApps.Generator
  import FiveApps.SpeciesFixtures
  alias FiveApps.Campaigns

  describe "crew member leader toggle" do
    setup %{conn: conn} do
      # Create user and log them in
      user = generate(user())

      conn =
        conn
        |> log_in_user(user)

      # Create campaign with crew members
      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      {:ok, crew_a} =
        Campaigns.create_crew_member(
          %{
            name: "Alice",
            species_name: "Human",
            campaign_id: campaign.id
          },
          actor: user
        )

      {:ok, crew_b} =
        Campaigns.create_crew_member(
          %{
            name: "Bob",
            species_name: "Alien",
            campaign_id: campaign.id
          },
          actor: user
        )

      %{conn: conn, user: user, campaign: campaign, crew_a: crew_a, crew_b: crew_b}
    end
  end

  describe "crew member status editing" do
    setup %{conn: conn} do
      user = generate(user())

      conn =
        conn
        |> log_in_user(user)

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      campaign =
        Campaigns.get_campaign!(campaign.id,
          actor: user,
          load: [:ship, :stash, crew_members: [:weapons]]
        )

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Test Member",
            species_name: "Human",
            campaign_id: campaign.id
          },
          actor: user
        )

      %{conn: conn, user: user, campaign: campaign, crew_member: crew_member}
    end

    # T017: Test edit modal shows is_kia checkbox
    test "edit modal shows is_kia checkbox", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      # Click crew tab
      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Open edit modal
      view
      |> element(
        "button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']"
      )
      |> render_click()

      # Assert is_kia checkbox is present
      assert view |> has_element?("input[type='checkbox'][name='form[is_kia]']")
    end

    # T018: Test edit modal shows is_sick_bay checkbox
    test "edit modal shows is_sick_bay checkbox", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      view
      |> element(
        "button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']"
      )
      |> render_click()

      assert view |> has_element?("input[type='checkbox'][name='form[is_sick_bay]']")
    end

    # T019: Test can mark crew member as KIA via edit form
    test "edit form covers every stat, including luck and experience", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}?tab=crew")

      view
      |> element(
        "button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']"
      )
      |> render_click()

      assert has_element?(view, "#edit-crew-member-modal", "Edit Crew Member")

      for stat <- ~w(reactions speed combat toughness savvy luck experience) do
        assert has_element?(view, "input[type=number][name='form[#{stat}]']")
      end

      view
      |> element("form[phx-submit='save_edit_crew_member']")
      |> render_submit(%{form: %{luck: 2, experience: 7}})

      updated = Campaigns.get_crew_member!(crew_member.id, authorize?: false)
      assert updated.luck == 2
      assert updated.experience == 7
    end

    test "can mark crew member as KIA via edit form", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      view
      |> element(
        "button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']"
      )
      |> render_click()

      view
      |> element("form[phx-submit='save_edit_crew_member']")
      |> render_submit(%{form: %{is_kia: "true"}})

      updated_crew_member = Campaigns.get_crew_member!(crew_member.id, authorize?: false)
      assert updated_crew_member.is_kia == true
    end

    # T020: Test can mark crew member as In Sick Bay via edit form
    test "can mark crew member as In Sick Bay via edit form", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      view
      |> element(
        "button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']"
      )
      |> render_click()

      view
      |> element("form[phx-submit='save_edit_crew_member']")
      |> render_submit(%{form: %{is_sick_bay: "true"}})

      updated_crew_member = Campaigns.get_crew_member!(crew_member.id, authorize?: false)
      assert updated_crew_member.is_sick_bay == true
    end

    # T021: Test can mark crew member with both statuses via edit form
    test "can mark crew member with both statuses via edit form", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      view
      |> element(
        "button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']"
      )
      |> render_click()

      view
      |> element("form[phx-submit='save_edit_crew_member']")
      |> render_submit(%{form: %{is_kia: "true", is_sick_bay: "true"}})

      updated_crew_member = Campaigns.get_crew_member!(crew_member.id, authorize?: false)
      assert updated_crew_member.is_kia == true
      assert updated_crew_member.is_sick_bay == true
    end
  end

  describe "crew member status badges" do
    setup %{conn: conn} do
      user = generate(user())

      conn =
        conn
        |> log_in_user(user)

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      campaign =
        Campaigns.get_campaign!(campaign.id,
          actor: user,
          load: [:ship, :stash, crew_members: [:weapons]]
        )

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Test Member",
            species_name: "Human",
            campaign_id: campaign.id
          },
          actor: user
        )

      %{conn: conn, user: user, campaign: campaign, crew_member: crew_member}
    end

    # T029: Test KIA crew member shows KIA badge on card
    test "KIA crew member shows KIA badge on card", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member,
      user: user
    } do
      # Mark crew member as KIA
      {:ok, _updated} = Campaigns.update_crew_member(crew_member, %{is_kia: true}, actor: user)

      # Reload campaign with updated crew members
      campaign =
        Campaigns.get_campaign!(campaign.id,
          actor: user,
          load: [:ship, :stash, crew_members: [:weapons]]
        )

      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      # Click crew tab
      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Toggle KIA filter on to make KIA crew members visible
      view |> element("[phx-click='toggle_crew_filter'][phx-value-crew='kia']") |> render_click()

      # Assert KIA badge is present on the crew member card
      assert view |> has_element?("[role=status]", "KIA")
    end

    # T030: Test Sick Bay crew member shows Sick Bay badge on card
    test "Sick Bay crew member shows Sick Bay badge on card", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member,
      user: user
    } do
      # Mark crew member as In Sick Bay
      {:ok, _updated} =
        Campaigns.update_crew_member(crew_member, %{is_sick_bay: true}, actor: user)

      # Reload campaign with updated crew members
      campaign =
        Campaigns.get_campaign!(campaign.id,
          actor: user,
          load: [:ship, :stash, crew_members: [:weapons]]
        )

      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      # Click crew tab
      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Assert Sick Bay badge is present on the crew member card
      assert view |> has_element?("[role=status]", "Sick Bay")
    end

    # T031: Test crew member with no status shows no status badges
    test "crew member with no status shows no status badges", %{
      conn: conn,
      campaign: campaign,
      crew_member: _crew_member
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      # Click crew tab
      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Assert no KIA or Sick Bay badges are present
      refute view |> has_element?("[role=status]", "KIA")
      refute view |> has_element?("[role=status]", "Sick Bay")
    end

    # T032: Test crew member with both statuses shows both badges
    test "crew member with both statuses shows both badges", %{
      conn: conn,
      campaign: campaign,
      crew_member: crew_member,
      user: user
    } do
      # Mark crew member with both statuses
      {:ok, _updated} =
        Campaigns.update_crew_member(crew_member, %{is_kia: true, is_sick_bay: true}, actor: user)

      # Reload campaign with updated crew members
      campaign =
        Campaigns.get_campaign!(campaign.id,
          actor: user,
          load: [:ship, :stash, crew_members: [:weapons]]
        )

      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      # Click crew tab
      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Toggle KIA filter on to make crew member visible
      # (they have both statuses, so they're visible if either filter is on)
      view |> element("[phx-click='toggle_crew_filter'][phx-value-crew='kia']") |> render_click()

      # Assert both badges are present
      assert view |> has_element?("[role=status]", "KIA")
      assert view |> has_element?("[role=status]", "Sick Bay")
    end
  end

  describe "crew member filtering" do
    setup %{conn: conn} do
      user = generate(user())

      conn =
        conn
        |> log_in_user(user)

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      campaign =
        Campaigns.get_campaign!(campaign.id,
          actor: user,
          load: [:ship, :stash, crew_members: [:weapons]]
        )

      # Create crew members with different statuses
      {:ok, active_crew} =
        Campaigns.create_crew_member(
          %{name: "Active Member", species_name: "Human", campaign_id: campaign.id},
          actor: user
        )

      {:ok, kia_crew} =
        Campaigns.create_crew_member(
          %{name: "KIA Member", species_name: "Human", campaign_id: campaign.id, is_kia: true},
          actor: user
        )

      {:ok, sick_bay_crew} =
        Campaigns.create_crew_member(
          %{
            name: "Sick Bay Member",
            species_name: "Human",
            campaign_id: campaign.id,
            is_sick_bay: true
          },
          actor: user
        )

      {:ok, both_status_crew} =
        Campaigns.create_crew_member(
          %{
            name: "Both Status Member",
            species_name: "Human",
            campaign_id: campaign.id,
            is_kia: true,
            is_sick_bay: true
          },
          actor: user
        )

      # Reload campaign with all crew members
      campaign =
        Campaigns.get_campaign!(campaign.id,
          actor: user,
          load: [:ship, :stash, crew_members: [:weapons]]
        )

      %{
        conn: conn,
        user: user,
        campaign: campaign,
        active_crew: active_crew,
        kia_crew: kia_crew,
        sick_bay_crew: sick_bay_crew,
        both_status_crew: both_status_crew
      }
    end

    # T043: Test default filter state shows only active crew members
    test "default filter state shows only active and sick bay crew members", %{
      conn: conn,
      campaign: campaign
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      html = render(view)

      # Default: show_kia = false, show_sick_bay = true
      assert html =~ "Active Member"
      refute html =~ "KIA Member"
      assert html =~ "Sick Bay Member"
      # Hidden because has KIA status (KIA filter takes precedence)
      refute html =~ "Both Status Member"
    end

    # T049: filter state persists when navigating between tabs
    test "filter choices are kept when switching to another tab and back", %{
      conn: conn,
      campaign: campaign
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}?tab=crew")

      view |> element("button[phx-value-crew='kia']") |> render_click()
      view |> element("button[phx-value-crew='sick-bay']") |> render_click()

      view |> element("#campaign-nav a", "Worlds") |> render_click()
      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      assert has_element?(view, "button[phx-value-crew='kia'][aria-pressed=true]")
      assert has_element?(view, "button[phx-value-crew='sick-bay'][aria-pressed=false]")

      html = render(view)
      assert html =~ "KIA Member"
      refute html =~ "Sick Bay Member"
    end

    test "roster header summarises the crew and the filter chips show counts", %{
      conn: conn,
      campaign: campaign
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}?tab=crew")

      assert has_element?(view, "h1", "Crew Roster")

      assert render(view) =~
               "4 Total Personnel • 1 Active Duty • 1 In Sick Bay • 2 Memorialized"

      assert has_element?(
               view,
               "button[phx-value-crew='kia'][aria-pressed=false]",
               "KIA (2)"
             )

      assert has_element?(
               view,
               "button[phx-value-crew='sick-bay'][aria-pressed=true]",
               "Sick Bay (1)"
             )

      view |> element("button[phx-value-crew='kia']") |> render_click()
      assert has_element?(view, "button[phx-value-crew='kia'][aria-pressed=true]")
    end

    # T044: Test toggling KIA filter on shows KIA crew members
    test "toggling KIA filter on shows KIA crew members", %{conn: conn, campaign: campaign} do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Toggle KIA filter on
      view |> element("[phx-click='toggle_crew_filter'][phx-value-crew='kia']") |> render_click()

      html = render(view)

      # Now: show_kia = true, show_sick_bay = true
      assert html =~ "Active Member"
      assert html =~ "KIA Member"
      assert html =~ "Sick Bay Member"
      assert html =~ "Both Status Member"
    end

    # T045: Test toggling KIA filter off hides KIA crew members
    test "toggling KIA filter off hides KIA crew members", %{conn: conn, campaign: campaign} do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Toggle KIA filter on
      view |> element("[phx-click='toggle_crew_filter'][phx-value-crew='kia']") |> render_click()

      # Toggle KIA filter off again
      view |> element("[phx-click='toggle_crew_filter'][phx-value-crew='kia']") |> render_click()

      html = render(view)

      # Back to: show_kia = false, show_sick_bay = true
      assert html =~ "Active Member"
      refute html =~ "KIA Member"
      assert html =~ "Sick Bay Member"
      # Hidden because has KIA status (KIA filter takes precedence)
      refute html =~ "Both Status Member"
    end

    # T046: Test toggling Sick Bay filter off hides Sick Bay crew members
    test "toggling Sick Bay filter off hides Sick Bay crew members", %{
      conn: conn,
      campaign: campaign
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Toggle Sick Bay filter off
      view
      |> element("[phx-click='toggle_crew_filter'][phx-value-crew='sick-bay']")
      |> render_click()

      html = render(view)

      # Now: show_kia = false, show_sick_bay = false
      assert html =~ "Active Member"
      refute html =~ "KIA Member"
      refute html =~ "Sick Bay Member"
      # Hidden because has sick bay status
      refute html =~ "Both Status Member"
    end

    # T047: Test toggling Sick Bay filter on shows Sick Bay crew members
    test "toggling Sick Bay filter on shows Sick Bay crew members", %{
      conn: conn,
      campaign: campaign
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Toggle Sick Bay filter off first
      view
      |> element("[phx-click='toggle_crew_filter'][phx-value-crew='sick-bay']")
      |> render_click()

      # Toggle Sick Bay filter on again
      view
      |> element("[phx-click='toggle_crew_filter'][phx-value-crew='sick-bay']")
      |> render_click()

      html = render(view)

      # Back to: show_kia = false, show_sick_bay = true
      assert html =~ "Active Member"
      refute html =~ "KIA Member"
      assert html =~ "Sick Bay Member"
      # Hidden because has KIA status (KIA filter takes precedence)
      refute html =~ "Both Status Member"
    end

    # T048: Test both filters off shows only active crew members
    test "both filters off shows only active crew members", %{conn: conn, campaign: campaign} do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Toggle Sick Bay filter off
      view
      |> element("[phx-click='toggle_crew_filter'][phx-value-crew='sick-bay']")
      |> render_click()

      html = render(view)

      # Now: show_kia = false, show_sick_bay = false
      assert html =~ "Active Member"
      refute html =~ "KIA Member"
      refute html =~ "Sick Bay Member"
      refute html =~ "Both Status Member"
    end

    # T049: Test both filters on shows all crew members
    test "both filters on shows all crew members", %{conn: conn, campaign: campaign} do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      # Toggle KIA filter on
      view |> element("[phx-click='toggle_crew_filter'][phx-value-crew='kia']") |> render_click()

      html = render(view)

      # Now: show_kia = true, show_sick_bay = true
      assert html =~ "Active Member"
      assert html =~ "KIA Member"
      assert html =~ "Sick Bay Member"
      assert html =~ "Both Status Member"
    end
  end

  describe "editing crew member species" do
    setup %{conn: conn} do
      species = seed_species()
      user = generate(user())
      conn = log_in_user(conn, user)

      {:ok, campaign} = Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      kerin =
        Enum.find(Campaigns.list_all_species_subtypes!(), &(&1.code == "kerin"))

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Kira",
            campaign_id: campaign.id,
            species_id: species.primary_alien.id,
            species_subtype_id: kerin.id
          },
          actor: user
        )

      Map.merge(species, %{conn: conn, campaign: campaign, crew_member: crew_member})
    end

    defp open_edit_modal(conn, campaign, crew_member) do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")
      view |> element("#campaign-nav a", "Crew Roster") |> render_click()

      view
      |> element(
        "button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']"
      )
      |> render_click()

      view
    end

    test "edit modal marks the subtype as required", ctx do
      view = open_edit_modal(ctx.conn, ctx.campaign, ctx.crew_member)

      assert has_element?(
               view,
               "#edit-crew-member-modal select[name='form[species_subtype_id]'][required]"
             )
    end

    test "changing species to one without subtypes clears the old subtype", ctx do
      view = open_edit_modal(ctx.conn, ctx.campaign, ctx.crew_member)

      # The subtype dropdown is hidden for Bot, so no subtype is submitted
      html =
        view
        |> element("form[phx-submit='save_edit_crew_member']")
        |> render_submit(%{form: %{species_id: ctx.bot.id}})

      updated = Campaigns.get_crew_member!(ctx.crew_member.id, authorize?: false)
      assert updated.species_id == ctx.bot.id
      assert updated.species_subtype_id == nil
      assert html =~ "Bot"
      # The card's identity line shows the species with no stale "(Swift)" subtype
      assert has_element?(view, "#crew-member-#{ctx.crew_member.id} p", ~r/^\s*Bot(\s•|\s*$)/)
      refute has_element?(view, "#crew-member-#{ctx.crew_member.id}", "Bot (")
    end

    test "saving a species that needs a subtype without one is rejected", ctx do
      view = open_edit_modal(ctx.conn, ctx.campaign, ctx.crew_member)

      html =
        view
        |> element("form[phx-submit='save_edit_crew_member']")
        |> render_submit(%{form: %{species_id: ctx.primary_alien.id, species_subtype_id: ""}})

      assert html =~ "is required for Primary Alien"

      assert Campaigns.get_crew_member!(ctx.crew_member.id, authorize?: false).species_subtype_id !=
               nil
    end
  end

  describe "world record messages" do
    setup %{conn: conn} do
      user = generate(user())
      conn = log_in_user(conn, user)
      {:ok, campaign} = Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)
      %{conn: conn, user: user, campaign: campaign}
    end

    test "adding a world says it was added", %{conn: conn, campaign: campaign} do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")
      view |> element("#campaign-nav a", "Worlds") |> render_click()
      view |> element("button[phx-click='open_world_modal']") |> render_click()

      html =
        view
        |> element("form[phx-submit='save_world']")
        |> render_submit(%{form: %{name: "Dustfall"}})

      assert html =~ "World added successfully"
    end

    test "editing a world says it was updated", %{conn: conn, user: user, campaign: campaign} do
      {:ok, world} =
        Campaigns.create_world(%{name: "Dustfall", campaign_id: campaign.id}, actor: user)

      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")
      view |> element("#campaign-nav a", "Worlds") |> render_click()

      view
      |> element("button[phx-click='open_edit_world_modal'][phx-value-world_id='#{world.id}']")
      |> render_click()

      html =
        view
        |> element("form[phx-submit='save_world']")
        |> render_submit(%{form: %{traits: "Arid"}})

      assert html =~ "World updated successfully"
      refute html =~ "World added successfully"
    end

    test "worlds tab shows a summary header and a sheet per world", %{
      conn: conn,
      user: user,
      campaign: campaign
    } do
      {:ok, view, html} = live(conn, ~p"/campaigns/#{campaign.id}?tab=worlds")

      assert has_element?(view, "h1", "Worlds")
      assert html =~ "No worlds logged yet"

      {:ok, world} =
        Campaigns.create_world(
          %{name: "Dustfall", traits: "Arid, Busy Markets", campaign_id: campaign.id},
          actor: user
        )

      {:ok, _patron} =
        Campaigns.create_local_patron(%{name: "Fixer", world_id: world.id}, actor: user)

      {:ok, view, html} = live(conn, ~p"/campaigns/#{campaign.id}?tab=worlds")

      assert html =~ "1 World Logged • 1 Patron • 0 Rivals"
      assert has_element?(view, "#world-#{world.id} h2", "Dustfall")
      assert has_element?(view, "#world-#{world.id} li", "Busy Markets")
      assert has_element?(view, "#world-#{world.id}", "Fixer")
    end
  end

  describe "overview" do
    setup %{conn: conn} do
      user = generate(user())
      conn = log_in_user(conn, user)
      {:ok, campaign} = Campaigns.create_campaign(%{name: "Kestrel Syndicate"}, actor: user)

      {:ok, _leader} =
        Campaigns.create_crew_member(
          %{name: "Mira Vance", species_name: "Human", campaign_id: campaign.id},
          actor: user
        )

      {:ok, _world} =
        Campaigns.create_world(
          %{name: "Dustfall", traits: "Arid", campaign_id: campaign.id},
          actor: user
        )

      %{conn: conn, user: user, campaign: campaign}
    end

    test "lays out the summary, ship, stash, crew manifest and latest world", %{
      conn: conn,
      campaign: campaign
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      assert has_element?(view, "section.chamfer-tr h1", "Campaign Log")
      assert has_element?(view, "input[type=number][name='form[turn_number]']")
      assert has_element?(view, "input[type=number][name='form[story_points]']")
      assert has_element?(view, "input[name='form[ship][name]']")
      assert has_element?(view, "input[type=number][name='form[ship][hull]']")
      assert has_element?(view, "input[type=number][name='form[stash][credits]']")
      assert has_element?(view, "#crew-manifest", "Mira Vance")
      assert has_element?(view, "#crew-manifest a[href$='?tab=crew']")
      assert has_element?(view, "#latest-world", "Dustfall")
      assert has_element?(view, "#latest-world a[href$='?tab=worlds']")
    end

    test "saving updates the campaign, ship and stash and refreshes the header", %{
      conn: conn,
      campaign: campaign
    } do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      html =
        view
        |> element("form[phx-submit='save']")
        |> render_submit(%{
          form: %{
            name: "Kestrel Collective",
            turn_number: 7,
            story_points: 4,
            ship: %{name: "Rusty Sparrow", hull: 18},
            stash: %{credits: 1450}
          }
        })

      assert html =~ "Campaign updated successfully"

      updated = Campaigns.get_campaign!(campaign.id, authorize?: false, load: [:ship, :stash])
      assert updated.name == "Kestrel Collective"
      assert updated.turn_number == 7
      assert updated.story_points == 4
      assert updated.ship.name == "Rusty Sparrow"
      assert updated.ship.hull == 18
      assert updated.stash.credits == 1450

      assert page_title(view) =~ "Kestrel Collective"
      assert has_element?(view, "header span", "Kestrel Collective")

      view
      |> element("form[phx-submit='save']")
      |> render_submit(%{form: %{turn_number: 8, ship: %{hull: 17}}})

      again = Campaigns.get_campaign!(campaign.id, authorize?: false, load: [:ship])
      assert again.name == "Kestrel Collective"
      assert again.turn_number == 8
      assert again.ship.hull == 17
      assert again.ship.name == "Rusty Sparrow"
    end

    test "generates a ship name", %{conn: conn, campaign: campaign} do
      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

      view |> element("button[phx-click='generate_ship_name']") |> render_click()

      [value] =
        view
        |> render()
        |> Floki.parse_document!()
        |> Floki.attribute("input[name='form[ship][name]']", "value")

      assert value != ""
    end
  end

  describe "campaign navigation" do
    setup %{conn: conn} do
      user = generate(user())
      {:ok, campaign} = Campaigns.create_campaign(%{name: "Nav Campaign"}, actor: user)
      %{conn: log_in_user(conn, user), campaign: campaign}
    end

    test "tabs are driven by the tab param", %{conn: conn, campaign: campaign} do
      {:ok, view, html} = live(conn, ~p"/campaigns/#{campaign.id}")

      assert html =~ "Nav Campaign"
      assert has_element?(view, "#campaign-nav a[aria-current=page]", "Overview")

      view |> element("#campaign-nav a", "Worlds") |> render_click()

      assert_patch(view, ~p"/campaigns/#{campaign.id}?tab=worlds")
      assert has_element?(view, "#campaign-nav a[aria-current=page]", "Worlds")

      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}?tab=crew")
      assert has_element?(view, "#campaign-nav a[aria-current=page]", "Crew Roster")

      {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}?tab=bogus")
      assert has_element?(view, "#campaign-nav a[aria-current=page]", "Overview")
    end
  end
end
