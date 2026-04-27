# developer-storybook

A Roblox Studio plugin for browsing and rendering Foundation component stories, modeled on Roblox's internal Developer Storybook plugin.

## Overview

Developer Storybook discovers `.story` ModuleScripts in the open place and renders them in a dock widget alongside their controls, settings, theme, and platform options. It mirrors the layout and behavior of the Developer Storybook plugin shipped inside `roblox-client-tracker/BuiltInPlugins/DeveloperStorybook`, but is rebuilt on top of public packages — [`React`](https://github.com/jsdotlua/react-lua), [`ReactRoblox`](https://github.com/jsdotlua/react-lua), [`Foundation`](https://create.roblox.com/store/asset/115449346/Foundation-Component-Library), and [`Charm`](https://github.com/littensy/charm) — so it can be installed into any project.

## Motivation

This started as a side-question on [`studio-discover#24`](https://github.com/morgann1/studio-discover/issues/24): which storybook plugin actually plays nicely with Foundation? UI Labs, Flipbook, and Hoarcekat all need workarounds because Foundation expects a `FoundationProvider`, a matching React copy, and tokens that aren't propagated by a generic React-Roblox host. I'd been getting by with a patched fork of UI Labs, which kept breaking on every Foundation update.

The cleaner answer turned out to be the storybook plugin Roblox uses internally — `BuiltInPlugins/DeveloperStorybook` in [`Roblox-Client-Tracker`](https://github.com/MaximumADHD/Roblox-Client-Tracker) — which was already built around Foundation. That plugin is closed-source and pulls heavily on internal-only packages (`Framework`, `StudioFoundation`, `TestLoader`, `DeveloperFramework`), so this repo is a port: same layout and story API, rebuilt against public packages.

## Usage

### Writing a story

A `.story` ModuleScript can return a single story or a map of named sub-stories. The plugin discovers it automatically once it lives anywhere under `ReplicatedStorage`, `StarterGui`, `ServerScriptService`, or another scanned service.

```luau
local Packages = script.Parent.Parent
local React = require(Packages.React)
local Foundation = require(Packages.Foundation)
local Button = Foundation.Button
local InputSize = Foundation.Enums.InputSize

return {
    summary = "Standard button variants.",
    controls = {
        text = "Click me",
        isDisabled = false,
    },
    stories = {
        Standard = function(props)
            return React.createElement(Button, {
                text = props.controls.text,
                isDisabled = props.controls.isDisabled,
                size = InputSize.Medium,
            })
        end,
    },
}
```

A `.storybook` sibling is optional. When present it can configure grouping, story-tree roots, and per-story transforms:

```luau
return {
    group = "Foundation/Inputs",
    mapStory = function(story)
        return story
    end,
}
```

### Controls

Each key in `controls` becomes a UI affordance:
- `boolean` → checkbox
- `{ "a", "b", "c" }` → dropdown (first item is the default)
- `string` / `number` → text input

The current control values are forwarded to the rendered story via `props.controls` and re-render the story when changed.

### Settings, theme, and platform

The top bar exposes a Theme dropdown, Platform dropdown, Reduced Motion toggle, Preferred Transparency slider, and Scale slider. All of these are written to `props.theme`, `props.platform`, and `props.settings` on the rendered story so adaptive components can react to them.

## Installation

Build locally until a release is cut:

```bash
lute run install   # fetch wally + sourcemap
lute run build     # produces DeveloperStorybook.rbxm
```

Drop the resulting `DeveloperStorybook.rbxm` into `%LocalAppData%/Roblox/Plugins/` (Windows) or `~/Documents/Roblox/Plugins/` (macOS). Studio picks it up on next launch.

## Acknowledgements

The behavior, layout, and story API are directly modeled on Roblox's internal Developer Storybook plugin shipped inside [`roblox-client-tracker`](https://github.com/MaximumADHD/Roblox-Client-Tracker/tree/roblox/BuiltInPlugins/DeveloperStorybook). Foundation tokens and components are courtesy of [Roblox/Foundation](https://create.roblox.com/store/asset/115449346/Foundation-Component-Library).
