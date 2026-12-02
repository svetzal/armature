defmodule Armature.Tokens.Token do
  @moduledoc """
  One entry in the token contract: a CSS custom property, its group, its role
  and, for colour tokens, the contrast pairs it must satisfy.

  `contrast` is always present. It is empty for tokens without a contrast
  requirement, including every non-colour token.
  """
  @enforce_keys [:name, :group, :role]
  defstruct [:name, :group, :role, contrast: []]

  @type group :: :colour | :typography | :space | :shape | :motion | :control
  @type contrast_pair :: %{background: String.t(), ratio: number()}
  @type t :: %__MODULE__{
          name: String.t(),
          group: group(),
          role: String.t(),
          contrast: [contrast_pair()]
        }
end
