--!strict

export type MapStoryDefinition = (StoryDefinition) -> StoryDefinition
export type MapStory = (Story) -> Story

export type Storybook = {
	group: string?,
	storyRoots: { Instance }?,
	roact: any?,
	reactRoblox: any?,
	react: any?,
	definition: StoryDefinition?,
	mapDefinition: MapStoryDefinition?,
	mapStory: MapStory?,
	exclude: { string }?,
}

export type StoryDefinition = {
	name: string?,
	summary: string?,
	props: { [any]: any },
	story: Story?,
	stories: { [string | number]: SubStory }?,
	source: ModuleScript?,
	create: ((StoryProps) -> ())?,
	destroy: ((StoryProps) -> ())?,
	roact: any?,
	react: any?,
	controls: StoryControls?,
}

export type DeprecatedLifecycleFunction = (Instance) -> () -> ()

export type Story = Instance | any | DeprecatedLifecycleFunction

export type SubStory = Story | {
	name: string?,
	summary: string?,
	story: Story,
}

export type StoryItem = {
	Name: string,
	Icon: string,
	Path: string?,
	Children: { StoryItem },
	Storybook: Storybook?,
	Script: ModuleScript?,
	StorybookLoadError: string?,
}

export type StoryProps = {
	controls: StoryControls,
	setControls: (StoryControls) -> (),
	theme: string,
	definition: StoryDefinition,
}

export type ValueArray = { string | number }

export type Settings = {
	reducedMotion: boolean,
	preferredTransparency: number,
	preferredTextSize: EnumItem,
	scale: number,
}

export type StoryControls = { [string]: boolean | number | string | ValueArray }

export type PropTypeQualifier = "Array" | "Interface"

export type PropType = {
	Qualifier: PropTypeQualifier,
	Props: { Prop },
}

export type Prop = {
	Name: string,
	Type: string | PropType,
	IsOptional: boolean,
	Default: any?,
	Comment: string?,
}

return {
	PropTypeQualifiers = {
		Array = "Array" :: PropTypeQualifier,
		Interface = "Interface" :: PropTypeQualifier,
	},
}
