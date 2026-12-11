defmodule FiveAppsWeb.AuthOverrides do
  @moduledoc """
  Restyles the AshAuthentication Phoenix pages (sign in, register, password
  reset, confirmation and magic link) with the Five Apps design system from
  `DESIGN.md`: a chamfered record-sheet panel on the terminal grid, label-sm
  field labels, token-coloured inputs and Rajdhani uppercase buttons.

  Listed before `AshAuthentication.Phoenix.Overrides.Default` in the router, so
  anything not set here falls back to the defaults.

  See https://hexdocs.pm/ash_authentication_phoenix/ui-overrides.html
  """

  use AshAuthentication.Phoenix.Overrides

  alias AshAuthentication.Phoenix.{
    Components,
    ConfirmLive,
    MagicSignInLive,
    ResetLive,
    SignInLive
  }

  @page_class "grid min-h-screen place-items-center px-4 py-10"

  @panel_class """
  w-full max-w-md bg-surface-container-low border border-outline-variant rounded-md
  p-6 chamfer-tr flex flex-col gap-2
  """

  @heading_class "font-headline text-headline-sm uppercase tracking-wide text-on-surface mb-1"

  @button_class """
  mt-5 w-full inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded
  font-label text-label-lg uppercase tracking-wider cursor-pointer
  transition-opacity duration-state-change disabled:opacity-60
  """

  @primary_button_class @button_class <> " bg-primary text-on-primary hover:opacity-90"

  @input_base_class """
  block w-full px-3 py-2 rounded bg-surface-container-lowest border text-on-surface
  font-body text-body-md placeholder:text-on-surface-variant/60 focus:outline-none
  focus:ring-1
  """

  @flash_class "text-error text-center font-body text-body-sm"

  # Pages -----------------------------------------------------------------

  for live <- [SignInLive, ResetLive, ConfirmLive, MagicSignInLive] do
    override live do
      set :root_class, @page_class
    end
  end

  # Panels ----------------------------------------------------------------

  override Components.SignIn do
    set :root_class, @panel_class
    set :strategy_class, "w-full"
    set :authentication_error_container_class, @flash_class
    set :authentication_error_text_class, ""
  end

  override Components.Reset do
    set :root_class, @panel_class
    set :strategy_class, "w-full"
  end

  # The page an emailed magic link opens.
  override Components.MagicLink.SignIn do
    set :root_class, @panel_class
    set :strategy_class, "w-full"
  end

  override Components.MagicLink.Form do
    set :label_class, @heading_class
  end

  override Components.Confirm do
    set :root_class, @panel_class
    set :strategy_class, "w-full"
  end

  override Components.Banner do
    set :root_class, "w-full flex justify-center pb-4 mb-2 border-b border-outline-variant"
    set :href_class, "inline-flex items-center gap-3"
    set :href_url, "/"
    set :image_url, nil
    set :dark_image_url, nil
    set :text, "Five Apps"
    set :text_class, "font-headline text-headline-md uppercase tracking-wider text-on-surface"
  end

  override Components.HorizontalRule do
    set :root_class, "relative my-4"
    set :hr_inner_class, "w-full border-t border-outline-variant"

    set :text_inner_class,
        "px-2 bg-surface-container-low font-mono text-mono-sm uppercase text-on-surface-variant"
  end

  # Password forms --------------------------------------------------------

  override Components.Password do
    set :interstitial_class, "flex flex-row justify-between gap-2 mt-2 font-body text-body-sm"
    set :toggler_class, "flex-none text-secondary hover:underline"
  end

  for form <- [
        Components.Password.SignInForm,
        Components.Password.RegisterForm,
        Components.Password.ResetForm,
        Components.Reset.Form
      ] do
    override form do
      set :label_class, @heading_class
      set :slot_class, "my-2"
    end
  end

  override Components.Password.Input do
    set :field_class, "mt-3 flex flex-col gap-1.5"
    set :label_class, "font-label text-label-sm uppercase tracking-wider text-on-surface-variant"

    set :input_class,
        @input_base_class <> " border-outline-variant focus:border-secondary focus:ring-secondary"

    set :input_class_with_error,
        @input_base_class <> " border-error focus:border-error focus:ring-error"

    set :submit_class, @primary_button_class
    set :identity_input_label, "Email Address"
    set :identity_input_placeholder, "you@example.com"
    set :error_ul, "text-error font-body text-body-sm mt-1"
  end

  # Magic link and confirmation -------------------------------------------

  override Components.MagicLink do
    set :root_class, "mt-2"
    set :label_class, @heading_class
  end

  # The page a magic link opens: its button is the only action.
  # (The request form on the sign-in page uses Password.Input's submit.)
  override Components.MagicLink.Input do
    set :submit_class, @primary_button_class
    set :submit_label, "Sign In"
  end

  override Components.Confirm.Input do
    set :submit_class, @primary_button_class
  end
end
