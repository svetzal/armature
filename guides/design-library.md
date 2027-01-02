# Design library

`design/Armature.fig` is Armature as an [OpenPencil](https://openpencil.dev)
library. People and agents use it to design screens, and to work out components
before anyone writes code.

Design intent moves in one direction:

1. **OpenPencil** holds what Armature should become.
2. **Armature** makes it real. From then on, the code is the reference.
3. **Applications** use the code, and design their screens with the library.

The file is in the repository, not in the Hex package.

## What the file holds

Each level of Armature has a page: Tokens, Atoms, Layouts, Molecules, Organisms
and Templates. Each component has one section, with its purpose, its function
and the components it uses. The Examples page shows whole screens in light and
dark. The Proposals page is where new work starts.

| In the library | In Armature |
| --- | --- |
| Component `Icon button` | Function `icon_button` |
| Part `Side nav/Link` | Markup inside `side_nav`, with no function of its own |
| Variable `accent` | Token `--armature-accent` |
| Variable `derived/…` | A value the stylesheet calculates |
| Colour modes Light and Dark | `data-armature-theme` |
| Size modes Fine pointer and Coarse pointer | `@media (pointer: coarse)` |
| Variant `State` | A state such as `:hover`, or an attribute such as `disabled` |
| Slot | A slot of the function component |

The status of a section says where the component is:

| Status | Meaning |
| --- | --- |
| None | An idea. It stays on the Proposals page. |
| Ready for dev | The design is agreed. Build it in Armature. |
| Completed | It is in Armature. Where the two differ, the code is correct. |

## Design an application

### Connect the library

1. Create the application's own document, for example `design/App.fig` in its
   repository.
2. In that document, select **Assets**, then **Manage libraries**, then **Add
   library file**.
3. Select `design/Armature.fig`.

A person does this once for each document. OpenPencil has no agent tool for it.
OpenPencil keeps a relative path, so each person needs the two repositories in
the same places relative to each other. If a document lists the library but
cannot read its components, open `Armature.fig` once in OpenPencil.

### Design a screen

1. Insert a template, such as `App shell`.
2. Replace what is in its slots.
3. Change words, variants and properties. Do not detach a component or change
   its layers, because the code cannot follow.
4. When something is missing, build it in the application's document from
   Armature components and variables. That is a registered extension in code.
5. If an unrelated application would want it too, [propose it](#propose-a-component).

When Armature publishes a new version, **Manage libraries** lists it under
**Updates**. Nothing in the document changes until you accept it.

### Use the application's own colours

OpenPencil locks the variables of a library in the documents that use it. To
design in the application's colours, build a copy of the library from the
application's stylesheet, and connect the document to the copy instead.

Run these commands in the Armature repository. Replace `../app`, `example` and
`Example` with your own.

```bash
mkdir -p tmp
cp design/Armature.fig ../app/design/Library.fig
mix run --no-start scripts/design-tokens.exs ../app/assets/css/tokens.css > tmp/tokens.json
openpencil tool call import_design_tokens ../app/design/Library.fig --args-file tmp/tokens.json -w
openpencil libraries publish ../app/design/Library.fig --id example --name "Example"
```

The script reads the selectors that the [token guide](tokens.md) lists and
ignores others. The copy is a build product: do not edit it. Close it in
OpenPencil, then run the commands again when Armature or the stylesheet
changes. Keep the same library ID.

## Propose a component

1. On the Proposals page, copy the template section and name it after the
   component.
2. Compose the component from the levels below it. Use variables for every
   colour, size and font.
3. Draw every state that applies: hover, focus, active, selected, disabled,
   invalid, empty, loading and error. Check it in Light and Dark.
4. Write what the component is for, its keys, and what assistive technology
   announces.
5. When the design is agreed, set the section to **Ready for dev**.

To build it in Armature, follow `AGENTS.md`. A new component also changes
`UX-CONTRACT.md`. When the component is in `main`:

1. Compare the section with the catalogue, and correct the section where they
   differ.
2. Move the section to the page of its level.
3. Set it to **Completed**.
4. [Publish the library](#publish-the-library).

## Keep the library and the code together

### Update the tokens

The stylesheet is the source of every token value. After you change a token in
`priv/static/armature.css`, close `Armature.fig` in OpenPencil and run:

```bash
mkdir -p tmp
mix run --no-start scripts/design-tokens.exs > tmp/tokens.json
openpencil tool call import_design_tokens design/Armature.fig --args-file tmp/tokens.json -w
```

The import matches variables by name and deletes nothing. When you remove a
token, delete its variable by hand.

### Publish the library

Applications see only what is published. In OpenPencil, select **Assets**,
**Manage libraries**, **Publish library**. Or save and close the file, then run:

```bash
openpencil libraries publish design/Armature.fig --id armature --name "Armature" \
  --description "What changed"
```

Close the file first because the command replaces it on disk. If it is open,
OpenPencil warns that the file changed, and the next save there removes the
published version.

Never change the library ID. Never delete a component and draw it again:
applications find components by key, and a new drawing has a new key. Edit the
one that is there.

## For agents

Use the OpenPencil MCP server, or the `openpencil` command from
`@open-pencil/cli`.

- Give `document_id` in every call. People have other documents open.
- In an application's document, find components with `list_components` and
  `source: "libraries"`. Insert them with `insert_library_component`. Each
  description names the function that it stands for.
- Give variants as `variant_values`, for example `{"Variant": "Secondary"}`. A
  wrong name or value gives the default variant and no error, so look at the
  result.
- In JSX, refer to a component by its ID. A name can find a deleted one.
- Do not change the padding of an instance. Its row layout breaks. Use a
  variant.
- To give a nested instance a fixed width, put it in a frame of that width and
  let it fill the frame. A width set on the instance is lost in the
  application's document.
- Close and reopen the file after you save, and look again. An instance that
  fills its parent can go back to its component's own width. To keep the width,
  set it to fixed, resize it to the width it should have, then set it to fill.
- Export an image and look at it, in Light and Dark, before you say that a
  design is done.
- Before you publish, insert the components you changed in a test document, and
  compare them with the library.

## Known limits

- The Coarse pointer mode changes the size variables, but instances already on
  the page keep their height.
- A design file holds pictures of states, not behaviour. Keys, focus order and
  announcements are in the [component guide](components.md) and
  `UX-CONTRACT.md`.
- Some components are drawn directly where the code composes them. For example,
  the links of `Side nav` are its own part, not the `Link` atom.
