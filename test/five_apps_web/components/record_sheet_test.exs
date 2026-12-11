defmodule FiveAppsWeb.Components.RecordSheetTest do
  use ExUnit.Case, async: true

  import Phoenix.Component
  import Phoenix.LiveViewTest
  import FiveAppsWeb.Components.RecordSheet

  describe "panel/1" do
    test "renders title, caption, actions and content" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.panel title="Local Patrons" caption="Active contacts.">
          <:actions><button>Add Patron</button></:actions>
          <p>Body</p>
        </.panel>
        """)

      assert html =~ "Local Patrons"
      assert html =~ "Active contacts."
      assert html =~ "Add Patron"
      assert html =~ "<p>Body</p>"
      assert html =~ "bg-surface-container-low"
      refute html =~ "chamfer-tr"
    end

    test "chamfer adds the clipped corner and no header when untitled" do
      assigns = %{}
      html = rendered_to_string(~H"<.panel chamfer>Body</.panel>")

      assert html =~ "chamfer-tr"
      refute html =~ "<header"
    end
  end

  describe "stat_box/1" do
    test "renders an uppercase label over a tabular value" do
      assigns = %{}
      html = rendered_to_string(~H|<.stat_box label="React" value={2} />|)

      assert html =~ "React"
      assert html =~ ~r/>\s*2\s*</
      assert html =~ "tabular-nums"
      assert html =~ "uppercase"
      assert html =~ "text-headline-sm"
    end

    test "size and tone change the value style; muted changes the box" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.stat_box label="Combat" value="+1" size="lg" tone="primary" />
        <.stat_box label="XP" value={12} tone="muted" />
        <.stat_box label="Difficulty" value="Hardcore" tone="error" />
        """)

      assert html =~ "text-error"

      assert html =~ "text-headline-lg"
      assert html =~ "text-primary"
      assert html =~ "bg-surface-container "
    end

    test "editable stat box renders a number input bound to the form field" do
      form = to_form(%{"reactions" => "3"}, as: :crew)
      assigns = %{form: form}

      html = rendered_to_string(~H|<.stat_box label="Reactions" field={@form[:reactions]} />|)

      assert html =~ ~s(type="number")
      assert html =~ ~s(name="crew[reactions]")
      assert html =~ ~s(value="3")
      assert html =~ "<label"
    end
  end

  describe "status_badge/1" do
    test "renders the label, role and status colours for each status" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.status_badge status={:leader} />
        <.status_badge status={:sick_bay} />
        <.status_badge status={:kia} />
        <.status_badge status={:permit_held} />
        <.status_badge status={:planned} />
        """)

      assert html =~ "Planned"

      assert html =~ "Leader"
      assert html =~ "Sick Bay"
      assert html =~ "KIA"
      assert html =~ "Permit Held"
      assert html =~ ~s(role="status")
      assert html =~ "bg-primary-container"
      assert html =~ "bg-error-container"
      assert html =~ "bg-surface-container-highest"
      assert html =~ "bg-success-container"
      assert html =~ "rounded-full"
      assert html =~ "hero-star-solid"
    end

    test "label can be overridden" do
      assigns = %{}

      html =
        rendered_to_string(~H|<.status_badge status={:sick_bay} label="Sick Bay • 2 Turns" />|)

      assert html =~ "Sick Bay • 2 Turns"
    end
  end

  describe "empty_state/1" do
    test "renders a dashed placeholder" do
      assigns = %{}
      html = rendered_to_string(~H"<.empty_state>No crew yet.</.empty_state>")

      assert html =~ "No crew yet."
      assert html =~ "border-dashed"
    end
  end

  describe "dialog/1" do
    test "renders a titled modal on the raised surface" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.dialog id="crew-dialog" title="Edit Crew Member">
          <p>Body</p>
        </.dialog>
        """)

      assert html =~ ~s(id="crew-dialog")
      assert html =~ "Edit Crew Member"
      assert html =~ "<p>Body</p>"
      assert html =~ "bg-surface-container-high"
      assert html =~ "border-outline"
      assert html =~ ~s(aria-labelledby="crew-dialog-title")
      refute html =~ "hero-exclamation-triangle"
    end

    test "danger tone adds the warning mark" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.dialog id="delete-dialog" title="Delete Crew Member" tone="danger">Sure?</.dialog>
        """)

      assert html =~ "hero-exclamation-triangle"
      assert html =~ "text-error"
    end
  end

  describe "form_section/1 and dialog_actions/1" do
    test "form_section is a fieldset with an uppercase legend" do
      assigns = %{}
      html = rendered_to_string(~H|<.form_section title="Stats">
  <p>Fields</p>
</.form_section>|)

      assert html =~ "<fieldset"
      assert html =~ "<legend"
      assert html =~ "Stats"
      assert html =~ "uppercase"
    end

    test "dialog_actions right-aligns the buttons above a hairline" do
      assigns = %{}
      html = rendered_to_string(~H"<.dialog_actions><button>Save</button></.dialog_actions>")

      assert html =~ "justify-end"
      assert html =~ "border-t"
      assert html =~ "<button>Save</button>"
    end
  end

  describe "icon_button/1" do
    test "is a labelled square button; danger hovers in error" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.icon_button icon="hero-trash" label="Delete Kestrel IV" danger phx-click="x" />
        """)

      assert html =~ ~s(aria-label="Delete Kestrel IV")
      assert html =~ ~s(type="button")
      assert html =~ "hero-trash"
      assert html =~ "hover:border-error"
      assert html =~ ~s(phx-click="x")
    end
  end

  describe "page_header/1" do
    test "renders title, subtitle and actions above a rule" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.page_header title="Crew Roster">
          <:subtitle>6 Total Personnel</:subtitle>
          <:actions><button>Add Member</button></:actions>
        </.page_header>
        """)

      assert html =~ "<h1"
      assert html =~ "Crew Roster"
      assert html =~ "6 Total Personnel"
      assert html =~ "Add Member"
      assert html =~ "text-headline-lg"
      assert html =~ "border-b"
    end
  end

  describe "filter_chip/1" do
    test "active chip is pressed and tinted; count is shown" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.filter_chip label="Sick Bay" count={1} active phx-click="toggle" />
        """)

      assert html =~ "Sick Bay (1)"
      assert html =~ ~s(aria-pressed="true")
      assert html =~ ~s(phx-click="toggle")
      assert html =~ "bg-primary/15"
      assert html =~ ~s(type="button")
    end

    test "inactive chip is not pressed and uses the hover tone" do
      assigns = %{}
      html = rendered_to_string(~H|<.filter_chip label="KIA" tone="error" />|)

      assert html =~ ~s(aria-pressed="false")
      assert html =~ "hover:border-error"
      refute html =~ "bg-primary/15"
    end
  end
end
