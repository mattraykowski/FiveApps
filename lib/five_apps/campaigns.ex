defmodule FiveApps.Campaigns do
  @moduledoc """
  Ash domain for Five Parsecs campaigns: crew, ship, stash, weapons, worlds, and species.
  """

  use Ash.Domain,
    otp_app: :five_apps,
    extensions: [AshAdmin.Domain, AshPhoenix, AshJsonApi.Domain]

  admin do
    show? true
  end

  json_api do
    routes do
      base_route "/campaigns", FiveApps.Campaigns.Campaign do
        post :create, route: "/"
        get :read, route: "/"
      end
    end
  end

  resources do
    resource FiveApps.Campaigns.Campaign do
      define :list_campaigns, action: :read
      define :get_campaign, action: :read, get_by: [:id]
      define :create_campaign, action: :create
      define :update_campaign, action: :update
      define :delete_campaign, action: :destroy
    end

    resource FiveApps.Campaigns.CrewMember do
      define :create_crew_member, action: :create
      define :get_crew_member, action: :read, get_by: [:id]
      define :update_crew_member, action: :update
      define :delete_crew_member, action: :destroy
    end

    resource FiveApps.Campaigns.Stash
    resource FiveApps.Campaigns.Ship

    resource FiveApps.Campaigns.Weapon do
      define :create_weapon, action: :create
      define :update_weapon, action: :update
      define :delete_weapon, action: :destroy
    end

    resource FiveApps.Campaigns.World do
      define :list_worlds, action: :read
      define :get_world, action: :read, get_by: [:id]
      define :create_world, action: :create
      define :update_world, action: :update
      define :delete_world, action: :destroy
    end

    resource FiveApps.Campaigns.LocalPatron do
      define :create_local_patron, action: :create
      define :update_local_patron, action: :update
      define :delete_local_patron, action: :destroy
    end

    resource FiveApps.Campaigns.LocalRival do
      define :create_local_rival, action: :create
      define :update_local_rival, action: :update
      define :delete_local_rival, action: :destroy
    end

    resource FiveApps.Campaigns.Species do
      define :list_species, action: :read
      define :get_species, action: :read, get_by: [:id]
    end

    resource FiveApps.Campaigns.SpeciesSubtype do
      define :list_species_subtypes, action: :by_species, args: [:species_id]
      define :list_all_species_subtypes, action: :read
    end
  end
end
