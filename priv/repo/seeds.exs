# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     FiveApps.Repo.insert!(%FiveApps.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

# Reference data (idempotent: existing rows are left alone)
Code.require_file("seeds/species_seeds.exs", __DIR__)
