defmodule FiveApps.Campaigns.SpeciesSubtype do
  @moduledoc """
  A subtype of a species that has subtypes, such as Primary Aliens or Strange Characters.
  """

  use Ash.Resource,
    otp_app: :five_apps,
    domain: FiveApps.Campaigns,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "species_subtypes"
    repo FiveApps.Repo
  end

  actions do
    defaults [:read]

    read :by_species do
      argument :species_id, :uuid, allow_nil?: false
      filter expr(species_id == ^arg(:species_id))
    end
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

    attribute :sort_order, :integer do
      public? true
      allow_nil? false
    end

    timestamps()
  end

  relationships do
    belongs_to :species, FiveApps.Campaigns.Species do
      allow_nil? false
    end
  end

  identities do
    identity :unique_species_code, [:species_id, :code]
  end
end
