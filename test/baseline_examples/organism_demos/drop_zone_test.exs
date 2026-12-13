defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.DropZoneTest do
  use ExUnit.Case, async: true

  alias Armature.Catalogue.BaselineExamples.OrganismDemos.DropZone

  for {bytes, words} <- [
        {1, "1 byte"},
        {999, "999 bytes"},
        {1_000, "1 KB"},
        {999_999, "1000 KB"},
        {1_000_000, "1.0 MB"}
      ] do
    test "a file of #{bytes} bytes is sized in words" do
      assert DropZone.upload_size(unquote(bytes)) == unquote(words)
    end
  end

  for {error, words} <- [
        not_accepted: "Only a PDF, image or text file can be attached.",
        too_large: "This file is larger than 2 MB.",
        too_many_files: "Attach up to three files.",
        external_client_failure: "This file could not be attached."
      ] do
    test "the upload error #{error} is put in words" do
      assert DropZone.upload_words(unquote(error)) == unquote(words)
    end
  end
end
