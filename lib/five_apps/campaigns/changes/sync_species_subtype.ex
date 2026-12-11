defmodule FiveApps.Campaigns.Changes.SyncSpeciesSubtype do
  @moduledoc """
  Keeps a crew member's species subtype consistent with its species.

  - When the species changes and no new subtype is given, the old subtype is
    cleared (it belonged to the previous species).
  - When the species or subtype changes, the result is validated: species with
    subtypes (Primary Alien, Strange Character) require one that belongs to
    them; species without subtypes, or no species at all, must have none.

  Records whose species and subtype are not changing are left alone, so
  unrelated updates never fail on older data.
  """

  use Ash.Resource.Change

  alias Ash.Changeset
  alias FiveApps.Campaigns.Species
  alias FiveApps.Campaigns.SpeciesSubtype

  @impl true
  def change(changeset, _opts, _context) do
    changeset
    |> clear_stale_subtype()
    |> validate_subtype()
  end

  defp clear_stale_subtype(changeset) do
    if Changeset.changing_attribute?(changeset, :species_id) and
         not Changeset.changing_attribute?(changeset, :species_subtype_id) do
      Changeset.force_change_attribute(changeset, :species_subtype_id, nil)
    else
      changeset
    end
  end

  defp validate_subtype(changeset) do
    if Changeset.changing_attribute?(changeset, :species_id) or
         Changeset.changing_attribute?(changeset, :species_subtype_id) do
      species_id = Changeset.get_attribute(changeset, :species_id)
      subtype_id = Changeset.get_attribute(changeset, :species_subtype_id)

      case check(fetch(Species, species_id), fetch(SpeciesSubtype, subtype_id)) do
        :ok ->
          changeset

        {:error, message} ->
          Changeset.add_error(changeset, field: :species_subtype_id, message: message)
      end
    else
      changeset
    end
  end

  defp check(:not_found, _subtype), do: {:error, "species not found"}
  defp check(nil, nil), do: :ok
  defp check(nil, _subtype), do: {:error, "requires a species"}
  defp check(%Species{has_subtypes: false}, nil), do: :ok

  defp check(%Species{has_subtypes: false, name: name}, _),
    do: {:error, "#{name} has no subtypes"}

  defp check(%Species{has_subtypes: true, name: name}, nil),
    do: {:error, "is required for #{name}"}

  defp check(%Species{id: id}, %SpeciesSubtype{species_id: id}), do: :ok
  defp check(%Species{name: name}, _subtype), do: {:error, "does not belong to #{name}"}

  defp fetch(_resource, nil), do: nil

  defp fetch(resource, id) do
    case Ash.get(resource, id, authorize?: false) do
      {:ok, record} -> record
      {:error, _} -> :not_found
    end
  end
end
