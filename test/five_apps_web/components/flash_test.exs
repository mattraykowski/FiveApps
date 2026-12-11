defmodule FiveAppsWeb.Components.FlashTest do
  use ExUnit.Case, async: true

  import Phoenix.Component
  import Phoenix.LiveViewTest
  import FiveAppsWeb.DaisyUIComponents.Alert

  test "info flash uses the success container colours with a matching border" do
    assigns = %{flash: %{"info" => "Crew member updated successfully"}}
    html = rendered_to_string(~H|<.flash kind={:info} title="Success" flash={@flash} />|)

    assert html =~ "Crew member updated successfully"
    assert html =~ "bg-success-container"
    assert html =~ "border-success"
    assert html =~ ~s(role="alert")
    refute html =~ "alert-success"
  end

  test "error flash uses the error container colours" do
    assigns = %{flash: %{"error" => "Failed to save world"}}
    html = rendered_to_string(~H|<.flash kind={:error} title="Error" flash={@flash} />|)

    assert html =~ "Failed to save world"
    assert html =~ "bg-error-container"
    assert html =~ "border-error"
  end
end
