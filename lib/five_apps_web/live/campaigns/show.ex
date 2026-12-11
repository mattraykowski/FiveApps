defmodule FiveAppsWeb.Campaigns.Show do
  @moduledoc """
  Campaign detail page: campaign settings, crew roster, and world record sheet.
  """

  use FiveAppsWeb, :live_view

  alias FiveApps.Campaigns
  alias FiveApps.Helpers.NameGenerator

  def mount(%{"id" => id}, _session, socket) do
    case Campaigns.get_campaign(id, actor: socket.assigns.current_user) do
      {:ok, _campaign} ->
        mount_campaign(fetch_campaign(id, socket.assigns.current_user), socket)

      {:error, _not_found} ->
        {:ok,
         socket
         |> put_flash(:error, "Campaign not found")
         |> push_navigate(to: ~p"/campaigns")}
    end
  end

  defp mount_campaign(campaign, socket) do
    form =
      Campaigns.form_to_update_campaign(campaign,
        actor: socket.assigns.current_user,
        forms: [
          ship: [
            type: :single,
            resource: FiveApps.Campaigns.Ship,
            create_action: :create,
            update_action: :update,
            data: campaign.ship
          ],
          stash: [
            resource: FiveApps.Campaigns.Stash,
            create_action: :create,
            update_action: :update,
            data: campaign.stash
          ]
        ]
      )
      |> AshPhoenix.Form.ensure_can_submit!()

    crew_member_form =
      AshPhoenix.Form.for_create(FiveApps.Campaigns.CrewMember, :create,
        actor: socket.assigns.current_user
      )
      |> to_form()

    # Load species options for dropdown
    {:ok, species_list} = Campaigns.list_species()
    species_options = Enum.map(species_list, fn s -> {s.name, s.id} end)

    socket =
      socket
      |> assign(:active_tab, "general")
      |> assign(:show_kia, false)
      |> assign(:show_sick_bay, true)
      |> assign(:show_crew_modal, false)
      |> assign(:show_edit_modal, false)
      |> assign(:show_delete_modal, false)
      |> assign(:show_weapon_modal, false)
      |> assign(:crew_member_to_delete, nil)
      |> assign(:crew_member_to_edit, nil)
      |> assign(:crew_member_for_weapon, nil)
      |> assign(:weapon_to_edit, nil)
      |> assign(:campaign, campaign)
      |> assign(:page_title, campaign.name)
      |> assign(:form, to_form(form))
      |> assign(:crew_member_form, crew_member_form)
      |> assign(:edit_crew_member_form, nil)
      |> assign(:weapon_form, nil)
      # Species-related assigns
      |> assign(:species_options, species_options)
      |> assign(:species_list, species_list)
      |> assign(:subtype_options, [])
      |> assign(:show_subtype_dropdown, false)
      # World-related assigns
      |> assign(:show_world_modal, false)
      |> assign(:world_form, nil)
      |> assign(:world_to_edit, nil)
      |> assign(:show_delete_world_modal, false)
      |> assign(:world_to_delete, nil)
      |> assign(:show_patron_modal, false)
      |> assign(:world_for_patron, nil)
      |> assign(:patron_form, nil)
      |> assign(:show_rival_modal, false)
      |> assign(:world_for_rival, nil)
      |> assign(:rival_form, nil)

    {:ok, socket}
  end

  @tabs ~w(general crew worlds turns)

  def handle_params(params, _uri, socket) do
    tab = if params["tab"] in @tabs, do: params["tab"], else: "general"
    {:noreply, assign(socket, :active_tab, tab)}
  end

  def handle_event("validate", %{"form" => form_data}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.validate(form, form_data)
      end)

    {:noreply, socket}
  end

  def handle_event("save", %{"form" => form_data}, socket) do
    case AshPhoenix.Form.submit(socket.assigns.form, params: form_data) do
      {:ok, _} ->
        {:noreply,
         socket
         |> put_flash(:info, "Campaign updated successfully")}

      {:error, form} ->
        {:noreply,
         socket |> assign(:form, form) |> put_flash(:error, "Failed to update campaign")}
    end
  end

  def handle_event("toggle_crew_filter", %{"crew" => toggle_filter}, socket) do
    show_kia = socket.assigns.show_kia
    show_sick_bay = socket.assigns.show_sick_bay

    {show_kia, show_sick_bay} =
      case toggle_filter do
        "kia" -> {not show_kia, show_sick_bay}
        "sick-bay" -> {show_kia, not show_sick_bay}
        _ -> {show_kia, show_sick_bay}
      end

    {:noreply, assign(socket, show_kia: show_kia, show_sick_bay: show_sick_bay)}
  end

  def handle_event("generate_ship_name", _params, socket) do
    new_name = NameGenerator.generate_ship_name()

    form =
      AshPhoenix.Form.update_form(socket.assigns.form, [:ship], fn ship_form ->
        params = Map.merge(ship_form.params || %{}, %{"name" => new_name})
        AshPhoenix.Form.validate(ship_form, params)
      end)

    {:noreply, assign(socket, :form, form)}
  end

  def handle_event("open_crew_modal", _params, socket) do
    crew_member_form =
      AshPhoenix.Form.for_create(FiveApps.Campaigns.CrewMember, :create,
        actor: socket.assigns.current_user
      )
      |> to_form()

    {:noreply,
     assign(socket,
       show_crew_modal: true,
       crew_member_form: crew_member_form,
       show_subtype_dropdown: false,
       subtype_options: []
     )}
  end

  def handle_event("close_crew_modal", _params, socket) do
    {:noreply, assign(socket, show_crew_modal: false)}
  end

  def handle_event("validate_crew_member", %{"form" => form_data}, socket) do
    crew_member_form = AshPhoenix.Form.validate(socket.assigns.crew_member_form, form_data)

    # Check if species was selected and update subtype options
    species_id = form_data["species_id"]

    {show_subtype_dropdown, subtype_options} =
      subtype_state(socket.assigns.species_list, species_id)

    {:noreply,
     assign(socket,
       crew_member_form: crew_member_form,
       show_subtype_dropdown: show_subtype_dropdown,
       subtype_options: subtype_options
     )}
  end

  def handle_event("save_crew_member", %{"form" => form_data}, socket) do
    form_data_with_campaign = Map.put(form_data, "campaign_id", socket.assigns.campaign.id)

    case AshPhoenix.Form.submit(socket.assigns.crew_member_form, params: form_data_with_campaign) do
      {:ok, _crew_member} ->
        # Reload the campaign with updated crew members
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> assign(:show_crew_modal, false)
         |> put_flash(:info, "Crew member added successfully")}

      {:error, form} ->
        {:noreply,
         socket
         |> assign(:crew_member_form, form)
         |> put_flash(:error, "Failed to add crew member")}
    end
  end

  def handle_event("open_delete_modal", %{"crew_member_id" => crew_member_id}, socket) do
    crew_member = Enum.find(socket.assigns.campaign.crew_members, &(&1.id == crew_member_id))

    {:noreply, assign(socket, show_delete_modal: true, crew_member_to_delete: crew_member)}
  end

  def handle_event("close_delete_modal", _params, socket) do
    {:noreply, assign(socket, show_delete_modal: false, crew_member_to_delete: nil)}
  end

  def handle_event("confirm_delete_crew_member", _params, socket) do
    crew_member = socket.assigns.crew_member_to_delete

    case Campaigns.delete_crew_member!(crew_member.id, actor: socket.assigns.current_user) do
      :ok ->
        # Reload the campaign with updated crew members
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> assign(:show_delete_modal, false)
         |> assign(:crew_member_to_delete, nil)
         |> put_flash(:info, "Crew member deleted successfully")}

      _error ->
        {:noreply,
         socket
         |> assign(:show_delete_modal, false)
         |> assign(:crew_member_to_delete, nil)
         |> put_flash(:error, "Failed to delete crew member")}
    end
  end

  def handle_event("open_edit_modal", %{"crew_member_id" => crew_member_id}, socket) do
    crew_member = Enum.find(socket.assigns.campaign.crew_members, &(&1.id == crew_member_id))

    edit_form =
      AshPhoenix.Form.for_update(crew_member, :update, actor: socket.assigns.current_user)
      |> to_form()

    # Determine if subtype dropdown should be shown for current species
    {show_subtype_dropdown, subtype_options} =
      subtype_state(socket.assigns.species_list, crew_member.species_id)

    {:noreply,
     assign(socket,
       show_edit_modal: true,
       crew_member_to_edit: crew_member,
       edit_crew_member_form: edit_form,
       show_subtype_dropdown: show_subtype_dropdown,
       subtype_options: subtype_options
     )}
  end

  def handle_event("close_edit_modal", _params, socket) do
    {:noreply,
     assign(socket, show_edit_modal: false, crew_member_to_edit: nil, edit_crew_member_form: nil)}
  end

  def handle_event("validate_edit_crew_member", %{"form" => form_data}, socket) do
    edit_form = AshPhoenix.Form.validate(socket.assigns.edit_crew_member_form, form_data)

    # Check if species was changed and update subtype options
    species_id = form_data["species_id"]

    {show_subtype_dropdown, subtype_options} =
      subtype_state(socket.assigns.species_list, species_id)

    {:noreply,
     assign(socket,
       edit_crew_member_form: edit_form,
       show_subtype_dropdown: show_subtype_dropdown,
       subtype_options: subtype_options
     )}
  end

  def handle_event("save_edit_crew_member", %{"form" => form_data}, socket) do
    case AshPhoenix.Form.submit(socket.assigns.edit_crew_member_form, params: form_data) do
      {:ok, _crew_member} ->
        # Reload the campaign with updated crew members
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> assign(:show_edit_modal, false)
         |> assign(:crew_member_to_edit, nil)
         |> assign(:edit_crew_member_form, nil)
         |> put_flash(:info, "Crew member updated successfully")}

      {:error, form} ->
        {:noreply,
         socket
         |> assign(:edit_crew_member_form, form)
         |> put_flash(:error, "Failed to update crew member")}
    end
  end

  # Weapon Management Event Handlers

  def handle_event("open_weapon_modal", %{"crew_member_id" => crew_member_id}, socket) do
    crew_member = Enum.find(socket.assigns.campaign.crew_members, &(&1.id == crew_member_id))

    weapon_form =
      AshPhoenix.Form.for_create(FiveApps.Campaigns.Weapon, :create,
        actor: socket.assigns.current_user
      )
      |> to_form()

    {:noreply,
     assign(socket,
       show_weapon_modal: true,
       crew_member_for_weapon: crew_member,
       weapon_to_edit: nil,
       weapon_form: weapon_form
     )}
  end

  def handle_event("close_weapon_modal", _params, socket) do
    {:noreply,
     assign(socket,
       show_weapon_modal: false,
       crew_member_for_weapon: nil,
       weapon_to_edit: nil,
       weapon_form: nil
     )}
  end

  def handle_event("validate_weapon", %{"form" => form_data}, socket) do
    weapon_form = AshPhoenix.Form.validate(socket.assigns.weapon_form, form_data)
    {:noreply, assign(socket, weapon_form: weapon_form)}
  end

  def handle_event("save_weapon", %{"form" => form_data}, socket) do
    crew_member = socket.assigns.crew_member_for_weapon
    form_data_with_crew_member = Map.put(form_data, "crew_member_id", crew_member.id)

    case AshPhoenix.Form.submit(socket.assigns.weapon_form, params: form_data_with_crew_member) do
      {:ok, _weapon} ->
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> assign(:show_weapon_modal, false)
         |> assign(:crew_member_for_weapon, nil)
         |> assign(:weapon_form, nil)
         |> put_flash(:info, "Weapon added successfully")}

      {:error, form} ->
        {:noreply,
         socket
         |> assign(:weapon_form, form)
         |> put_flash(:error, "Failed to add weapon")}
    end
  end

  def handle_event(
        "open_edit_weapon_modal",
        %{"weapon_id" => weapon_id, "crew_member_id" => crew_member_id},
        socket
      ) do
    crew_member = Enum.find(socket.assigns.campaign.crew_members, &(&1.id == crew_member_id))
    weapon = Enum.find(crew_member.weapons, &(&1.id == weapon_id))

    weapon_form =
      AshPhoenix.Form.for_update(weapon, :update, actor: socket.assigns.current_user)
      |> to_form()

    {:noreply,
     assign(socket,
       show_weapon_modal: true,
       crew_member_for_weapon: crew_member,
       weapon_to_edit: weapon,
       weapon_form: weapon_form
     )}
  end

  def handle_event(
        "delete_weapon",
        %{"weapon_id" => weapon_id, "crew_member_id" => _crew_member_id},
        socket
      ) do
    case Campaigns.delete_weapon(weapon_id, actor: socket.assigns.current_user) do
      :ok ->
        campaign =
          fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> put_flash(:info, "Weapon deleted successfully")}

      {:error, _error} ->
        {:noreply,
         socket
         |> put_flash(:error, "Failed to delete weapon")}
    end
  end

  # World Management Event Handlers

  def handle_event("open_world_modal", _params, socket) do
    world_form =
      AshPhoenix.Form.for_create(FiveApps.Campaigns.World, :create,
        actor: socket.assigns.current_user
      )
      |> to_form()

    {:noreply, assign(socket, show_world_modal: true, world_form: world_form, world_to_edit: nil)}
  end

  def handle_event("close_world_modal", _params, socket) do
    {:noreply, assign(socket, show_world_modal: false, world_form: nil, world_to_edit: nil)}
  end

  def handle_event("validate_world", %{"form" => form_data}, socket) do
    world_form = AshPhoenix.Form.validate(socket.assigns.world_form, form_data)
    {:noreply, assign(socket, world_form: world_form)}
  end

  def handle_event("save_world", %{"form" => form_data}, socket) do
    form_data_with_campaign = Map.put(form_data, "campaign_id", socket.assigns.campaign.id)
    verb = if socket.assigns.world_to_edit, do: "updated", else: "added"

    case AshPhoenix.Form.submit(socket.assigns.world_form, params: form_data_with_campaign) do
      {:ok, _world} ->
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> assign(:show_world_modal, false)
         |> assign(:world_form, nil)
         |> assign(:world_to_edit, nil)
         |> put_flash(:info, "World #{verb} successfully")}

      {:error, form} ->
        {:noreply,
         socket
         |> assign(:world_form, form)
         |> put_flash(:error, "Failed to save world")}
    end
  end

  def handle_event("open_edit_world_modal", %{"world_id" => world_id}, socket) do
    world = Enum.find(socket.assigns.campaign.worlds, &(&1.id == world_id))

    world_form =
      AshPhoenix.Form.for_update(world, :update, actor: socket.assigns.current_user)
      |> to_form()

    {:noreply,
     assign(socket,
       show_world_modal: true,
       world_to_edit: world,
       world_form: world_form
     )}
  end

  def handle_event("open_delete_world_modal", %{"world_id" => world_id}, socket) do
    world = Enum.find(socket.assigns.campaign.worlds, &(&1.id == world_id))

    {:noreply, assign(socket, show_delete_world_modal: true, world_to_delete: world)}
  end

  def handle_event("close_delete_world_modal", _params, socket) do
    {:noreply, assign(socket, show_delete_world_modal: false, world_to_delete: nil)}
  end

  def handle_event("confirm_delete_world", _params, socket) do
    world = socket.assigns.world_to_delete

    case Campaigns.delete_world(world, actor: socket.assigns.current_user) do
      :ok ->
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> assign(:show_delete_world_modal, false)
         |> assign(:world_to_delete, nil)
         |> put_flash(:info, "World deleted successfully")}

      {:error, _error} ->
        {:noreply,
         socket
         |> assign(:show_delete_world_modal, false)
         |> assign(:world_to_delete, nil)
         |> put_flash(:error, "Failed to delete world")}
    end
  end

  # Local Patron Event Handlers

  def handle_event("open_patron_modal", %{"world_id" => world_id}, socket) do
    world = Enum.find(socket.assigns.campaign.worlds, &(&1.id == world_id))

    patron_form =
      AshPhoenix.Form.for_create(FiveApps.Campaigns.LocalPatron, :create,
        actor: socket.assigns.current_user
      )
      |> to_form()

    {:noreply,
     assign(socket,
       show_patron_modal: true,
       world_for_patron: world,
       patron_form: patron_form
     )}
  end

  def handle_event("close_patron_modal", _params, socket) do
    {:noreply,
     assign(socket,
       show_patron_modal: false,
       world_for_patron: nil,
       patron_form: nil
     )}
  end

  def handle_event("validate_patron", %{"form" => form_data}, socket) do
    patron_form = AshPhoenix.Form.validate(socket.assigns.patron_form, form_data)
    {:noreply, assign(socket, patron_form: patron_form)}
  end

  def handle_event("save_patron", %{"form" => form_data}, socket) do
    world = socket.assigns.world_for_patron
    form_data_with_world = Map.put(form_data, "world_id", world.id)

    case AshPhoenix.Form.submit(socket.assigns.patron_form, params: form_data_with_world) do
      {:ok, _patron} ->
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> assign(:show_patron_modal, false)
         |> assign(:world_for_patron, nil)
         |> assign(:patron_form, nil)
         |> put_flash(:info, "Patron added successfully")}

      {:error, form} ->
        {:noreply,
         socket
         |> assign(:patron_form, form)
         |> put_flash(:error, "Failed to add patron")}
    end
  end

  def handle_event("delete_patron", %{"patron_id" => patron_id, "world_id" => _world_id}, socket) do
    # Find the patron across all worlds
    patron =
      socket.assigns.campaign.worlds
      |> Enum.flat_map(& &1.local_patrons)
      |> Enum.find(&(&1.id == patron_id))

    case Campaigns.delete_local_patron(patron, actor: socket.assigns.current_user) do
      :ok ->
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> put_flash(:info, "Patron deleted successfully")}

      {:error, _error} ->
        {:noreply,
         socket
         |> put_flash(:error, "Failed to delete patron")}
    end
  end

  # Local Rival Event Handlers

  def handle_event("open_rival_modal", %{"world_id" => world_id}, socket) do
    world = Enum.find(socket.assigns.campaign.worlds, &(&1.id == world_id))

    rival_form =
      AshPhoenix.Form.for_create(FiveApps.Campaigns.LocalRival, :create,
        actor: socket.assigns.current_user
      )
      |> to_form()

    {:noreply,
     assign(socket,
       show_rival_modal: true,
       world_for_rival: world,
       rival_form: rival_form
     )}
  end

  def handle_event("close_rival_modal", _params, socket) do
    {:noreply,
     assign(socket,
       show_rival_modal: false,
       world_for_rival: nil,
       rival_form: nil
     )}
  end

  def handle_event("validate_rival", %{"form" => form_data}, socket) do
    rival_form = AshPhoenix.Form.validate(socket.assigns.rival_form, form_data)
    {:noreply, assign(socket, rival_form: rival_form)}
  end

  def handle_event("save_rival", %{"form" => form_data}, socket) do
    world = socket.assigns.world_for_rival
    form_data_with_world = Map.put(form_data, "world_id", world.id)

    case AshPhoenix.Form.submit(socket.assigns.rival_form, params: form_data_with_world) do
      {:ok, _rival} ->
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> assign(:show_rival_modal, false)
         |> assign(:world_for_rival, nil)
         |> assign(:rival_form, nil)
         |> put_flash(:info, "Rival added successfully")}

      {:error, form} ->
        {:noreply,
         socket
         |> assign(:rival_form, form)
         |> put_flash(:error, "Failed to add rival")}
    end
  end

  def handle_event("delete_rival", %{"rival_id" => rival_id, "world_id" => _world_id}, socket) do
    # Find the rival across all worlds
    rival =
      socket.assigns.campaign.worlds
      |> Enum.flat_map(& &1.local_rivals)
      |> Enum.find(&(&1.id == rival_id))

    case Campaigns.delete_local_rival(rival, actor: socket.assigns.current_user) do
      :ok ->
        campaign = fetch_campaign(socket.assigns.campaign.id, socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(:campaign, campaign)
         |> put_flash(:info, "Rival deleted successfully")}

      {:error, _error} ->
        {:noreply,
         socket
         |> put_flash(:error, "Failed to delete rival")}
    end
  end

  # Private helper functions

  # Returns {show_subtype_dropdown?, subtype_options} for the selected species.
  defp subtype_state(_species_list, species_id) when species_id in [nil, ""], do: {false, []}

  defp subtype_state(species_list, species_id) do
    case Enum.find(species_list, &(&1.id == species_id)) do
      %{has_subtypes: true} ->
        {:ok, subtypes} = Campaigns.list_species_subtypes(species_id)
        {true, Enum.map(subtypes, &{&1.name, &1.id})}

      _ ->
        {false, []}
    end
  end

  defp fetch_campaign(id, actor) do
    Campaigns.get_campaign!(id,
      actor: actor,
      load: [
        :ship,
        :stash,
        crew_members: [:weapons, :species, :species_subtype],
        worlds: [:local_patrons, :local_rivals]
      ]
    )
  end

  defp filter_crew_members(crew_members, show_kia, show_sick_bay) do
    Enum.filter(crew_members, fn crew_member ->
      (show_kia or not crew_member.is_kia) and (show_sick_bay or not crew_member.is_sick_bay)
    end)
  end

  defp format_species(crew_member) do
    cond do
      crew_member.species && crew_member.species_subtype ->
        "#{crew_member.species.name} (#{crew_member.species_subtype.name})"

      crew_member.species ->
        crew_member.species.name

      crew_member.species_name ->
        crew_member.species_name

      true ->
        "Unknown"
    end
  end
end
