# developer-storybook

A Roblox Studio plugin for browsing and rendering [Foundation](https://create.roblox.com/store/asset/115449346/Foundation-Component-Library) component stories, modeled on Roblox's internal Developer Storybook plugin.

## Overview

It's a storybook plugin that finds `.story` ModuleScripts in the open place and renders them inside a dock widget. Built on [React](https://github.com/jsdotlua/react-lua), [Foundation](https://create.roblox.com/store/asset/115449346/Foundation-Component-Library), and [Charm](https://github.com/littensy/charm), so it installs into any project without pulling in any internal Roblox packages.

## Motivation

This started as a side-question on [`studio-discover#24`](https://github.com/morgann1/studio-discover/issues/24): which storybook plugin actually plays nicely with Foundation? UI Labs, Flipbook, and Hoarcekat all need workarounds because Foundation expects a `FoundationProvider`, a matching React copy, and tokens that aren't propagated by a generic React-Roblox host. I'd been getting by with a patched fork of UI Labs ([`morgann1/ui-labs-foundation-patch`](https://github.com/morgann1/ui-labs-foundation-patch)), but it's a bit jank since a few components don't render (they rely on `plugin:GetPluginComponent`, which is locked behind the RobloxScript capability that third-party plugins don't have), and the fork kept breaking on every Foundation update.

The cleaner answer turned out to be the storybook plugin Roblox uses internally, `BuiltInPlugins/DeveloperStorybook` in [`Roblox-Client-Tracker`](https://github.com/MaximumADHD/Roblox-Client-Tracker), which was already built around Foundation. That plugin is closed-source and leans pretty heavily on internal-only packages (`Framework`, `StudioFoundation`, `TestLoader`, `DeveloperFramework`), so this repo is a port that keeps the same layout and story API but rebuilds it against public packages.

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

A `.storybook` sibling is optional. When it's there, it can configure grouping, story-tree roots, and per-story transforms:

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

The current control values are forwarded to the rendered story via `props.controls`, and the story re-renders whenever they change.

### Settings, theme, and platform

The top bar has a Theme dropdown, Platform dropdown, Reduced Motion toggle, Preferred Transparency slider, and Scale slider. Each one is forwarded onto `props.theme`, `props.platform`, and `props.settings` so adaptive components can react.

## Installation

No release yet, so you'll need to build it locally:

```bash
lute run install
lute run build
```

That produces `DeveloperStorybook.rbxm`. Drop it into `%LocalAppData%/Roblox/Plugins/` (Windows) or `~/Documents/Roblox/Plugins/` (macOS) and reload Studio.
