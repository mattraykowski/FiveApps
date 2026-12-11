# Seeds for Species and SpeciesSubtype reference data (Five Parsecs From Home
# core rules: crew types, Primary Aliens and Strange Characters).
#
# Loaded by priv/repo/seeds.exs (and so by `mix setup` / `mix ecto.setup`).
# Run on its own with: mix run priv/repo/seeds/species_seeds.exs
#
# Idempotent: rows are matched by code and existing rows are left untouched.
# Species and SpeciesSubtype only expose read actions, so rows are inserted
# directly through the repo.

alias FiveApps.Campaigns.Species
alias FiveApps.Campaigns.SpeciesSubtype
alias FiveApps.Repo

species = [
  {"Baseline Human", "baseline_human", false, []},
  {"Primary Alien", "primary_alien", true,
   [
     {"Engineer", "engineer"},
     {"K'Erin", "kerin"},
     {"Soulless", "soulless"},
     {"Precursor", "precursor"},
     {"Feral", "feral"},
     {"Swift", "swift"}
   ]},
  {"Bot", "bot", false, []},
  {"Strange Character", "strange_character", true,
   [
     {"De-converted", "de_converted"},
     {"Unity Agent", "unity_agent"},
     {"Mysterious Past", "mysterious_past"},
     {"Hakshan", "hakshan"},
     {"Stalker", "stalker"},
     {"Hulker", "hulker"},
     {"Hopeful Rookie", "hopeful_rookie"},
     {"Genetic Uplift", "genetic_uplift"},
     {"Mutant", "mutant"},
     {"Assault Bot", "assault_bot"},
     {"Manipulator", "manipulator"},
     {"Primitive", "primitive"},
     {"Feeler", "feeler"},
     {"Emo-suppressed", "emo_suppressed"},
     {"Minor Alien", "minor_alien"},
     {"Traveler", "traveler"},
     {"Empath", "empath"},
     {"Bio-upgrade", "bio_upgrade"}
   ]}
]

# Returns {record, :created | :existing}
find_or_insert = fn schema, lookup, attrs ->
  case Repo.get_by(schema, lookup) do
    nil -> {Repo.insert!(struct(schema, Map.put(attrs, :id, Ash.UUID.generate()))), :created}
    existing -> {existing, :existing}
  end
end

results =
  for {{name, code, has_subtypes, subtypes}, species_order} <- Enum.with_index(species, 1) do
    {record, species_status} =
      find_or_insert.(Species, [code: code], %{
        name: name,
        code: code,
        has_subtypes: has_subtypes,
        sort_order: species_order
      })

    subtype_statuses =
      for {{subtype_name, subtype_code}, subtype_order} <- Enum.with_index(subtypes, 1) do
        {_subtype, status} =
          find_or_insert.(SpeciesSubtype, [species_id: record.id, code: subtype_code], %{
            species_id: record.id,
            name: subtype_name,
            code: subtype_code,
            sort_order: subtype_order
          })

        status
      end

    [species_status | subtype_statuses]
  end

counts = results |> List.flatten() |> Enum.frequencies()

IO.puts(
  "Species seeds: #{Map.get(counts, :created, 0)} rows created, " <>
    "#{Map.get(counts, :existing, 0)} already present."
)
