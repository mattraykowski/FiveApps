defmodule FiveApps.Campaigns.CrewMember do
  @moduledoc """
  A member of a campaign's crew, including species, status flags, and leader designation.
  """

  use Ash.Resource,
    otp_app: :five_apps,
    domain: FiveApps.Campaigns,
    extensions: [AshJsonApi.Resource],
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "crew_members"
    repo FiveApps.Repo
  end

  json_api do
    type "crew_member"
  end

  actions do
    defaults [:read]

    create :create do
      accept [
        :name,
        :species_name,
        :campaign_id,
        :is_kia,
        :is_sick_bay,
        :species_id,
        :species_subtype_id
      ]

      argument :weapons, {:array, :map}, default: []

      change manage_relationship(:weapons, type: :direct_control)
      change FiveApps.Campaigns.Changes.SyncSpeciesSubtype
    end

    update :update do
      accept [
        :name,
        :species_name,
        :background,
        :motivation,
        :class,
        :gear,
        :notes,
        :reactions,
        :speed,
        :combat,
        :toughness,
        :savvy,
        :luck,
        :experience,
        :is_leader,
        :is_kia,
        :is_sick_bay,
        :species_id,
        :species_subtype_id
      ]

      require_atomic? false

      change FiveApps.Campaigns.Changes.EnsureSingleLeader
      change FiveApps.Campaigns.Changes.SyncSpeciesSubtype
    end

    destroy :destroy do
      accept [:id]

      change cascade_destroy(:weapons, action: :destroy, after_action?: false)
    end
  end

  policies do
    policy action_type(:create) do
      authorize_if {FiveApps.Campaigns.Checks.ActorOwnsParent, attribute: :campaign_id}
    end

    policy action_type([:read, :update, :destroy]) do
      authorize_if relates_to_actor_via([:campaign, :owner])
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      public? true
      allow_nil? false
    end

    attribute :species_name, :string do
      public? true
      allow_nil? true
      source :species
    end

    attribute :background, :string
    attribute :motivation, :string
    attribute :class, :string
    attribute :gear, :string
    attribute :notes, :string

    attribute :reactions, :integer do
      default 0
      public? true
    end

    attribute :speed, :integer do
      default 0
      public? true
    end

    attribute :combat, :integer do
      default 0
      public? true
    end

    attribute :toughness, :integer do
      default 0
      public? true
    end

    attribute :savvy, :integer do
      default 0
      public? true
    end

    attribute :luck, :integer do
      default 0
      public? true
    end

    attribute :experience, :integer do
      default 0
      public? true
    end

    attribute :is_leader, :boolean do
      default false
      allow_nil? false
      public? true
    end

    attribute :is_kia, :boolean do
      default false
      allow_nil? false
      public? true
    end

    attribute :is_sick_bay, :boolean do
      default false
      allow_nil? false
      public? true
    end

    timestamps()
  end

  relationships do
    belongs_to :campaign, FiveApps.Campaigns.Campaign
    has_many :weapons, FiveApps.Campaigns.Weapon

    belongs_to :species, FiveApps.Campaigns.Species do
      allow_nil? true
      attribute_type :uuid
    end

    belongs_to :species_subtype, FiveApps.Campaigns.SpeciesSubtype do
      allow_nil? true
      attribute_type :uuid
    end
  end
end
