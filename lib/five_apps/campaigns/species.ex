defmodule FiveApps.Campaigns.Species do
  @moduledoc """
  A playable species (reference data seeded from the rulebook).
  """

  use Ash.Resource,
    otp_app: :five_apps,
    domain: FiveApps.Campaigns,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "species"
    repo FiveApps.Repo
  end

  actions do
    defaults [:read]
  end

  preparations do
    prepare build(sort: [sort_order: :asc])
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      public? true
      allow_nil? false
    end

    attribute :code, :string do
      public? true
      allow_nil? false
    end

    attribute :has_subtypes, :boolean do
      public? true
      allow_nil? false
      default false
    end

    attribute :sort_order, :integer do
      public? true
      allow_nil? false
    end

    timestamps()
  end

  relationships do
    has_many :subtypes, FiveApps.Campaigns.SpeciesSubtype
  end

  identities do
    identity :unique_name, [:name]
    identity :unique_code, [:code]
  end
end
