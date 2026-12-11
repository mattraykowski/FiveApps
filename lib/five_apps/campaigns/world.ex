defmodule FiveApps.Campaigns.World do
  @moduledoc """
  A world record sheet visited during a campaign, with its patrons and rivals.
  """

  use Ash.Resource,
    otp_app: :five_apps,
    domain: FiveApps.Campaigns,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "worlds"
    repo FiveApps.Repo
  end

  actions do
    defaults [:read]

    create :create do
      accept [
        :name,
        :traits,
        :license_requirement,
        :invading_force,
        :war_progress,
        :notes,
        :campaign_id
      ]
    end

    update :update do
      accept [
        :name,
        :traits,
        :license_requirement,
        :invading_force,
        :war_progress,
        :notes
      ]

      require_atomic? false
    end

    destroy :destroy do
      change cascade_destroy(:local_patrons, action: :destroy, after_action?: false)
      change cascade_destroy(:local_rivals, action: :destroy, after_action?: false)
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

    attribute :traits, :string do
      public? true
    end

    attribute :license_requirement, :atom do
      public? true
      default :no
      allow_nil? false
      constraints one_of: [:no, :yes, :yes_and_obtained]
    end

    attribute :invading_force, :string do
      public? true
    end

    attribute :war_progress, :string do
      public? true
    end

    attribute :notes, :string do
      public? true
    end

    timestamps()
  end

  relationships do
    belongs_to :campaign, FiveApps.Campaigns.Campaign
    has_many :local_patrons, FiveApps.Campaigns.LocalPatron
    has_many :local_rivals, FiveApps.Campaigns.LocalRival
  end
end
