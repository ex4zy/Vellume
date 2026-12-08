--!strict
-- Vellum: ink-styled and flat UI for Roblox. Require from a LocalScript.
-- Tabs, sections and a tabless window's Content share the same widget methods.
-- Use Layout = "Panel" for tabless windows. HUD stays visible when the window is hidden.
-- Widget Set(value, silent) calls Callback on change unless silent is true.
-- Input commits on focus loss; Slider reports changes while dragging; Dropdown:Set(nil) clears it.
-- Progress accepts 0..100. A notification with Duration <= 0 stays until dismissed.
-- Dropdowns open in a floating overlay so they are never clipped by a ScrollingFrame.
-- Sections collapse, windows shade and resize, HUD keeps its own saved position.
-- layout.json (positions), settings.json (theme, size, active tab) and config.json (every widget value).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")

export type InkOptions = { Bend: number?, Roughness: number?, Width: number? }
export type ThemeOptions = {
	Background: Color3?,
	Panel: Color3?,
	Inset: Color3?,
	Text: Color3?,
	MutedText: Color3?,
	Border: Color3?,
	Accent: Color3?,
	AccentLight: Color3?,
	Success: Color3?,
	Warning: Color3?,
	SurfaceTransparency: number?,
	BorderTransparency: number?,
	Decorations: boolean?,
}
export type HUDOptions = { Title: string?, Text: string?, RichText: boolean?, Size: Vector2? }
export type WindowOptions = {
	Title: string?,
	Subtitle: string?,
	Size: Vector2?,
	Layout: ("Tabs" | "Panel")?,
	Style: ("Ink" | "Flat")?,
	HUD: HUDOptions?,
	StartVisible: boolean?,
	Parent: PlayerGui?,
	DisplayOrder: number?,
	ToggleKey: Enum.KeyCode?,
	ShowLauncher: boolean?,
	ShowShade: boolean?,
	Resizable: boolean?,
	Backdrop: boolean?,
	Motion: boolean?,
	Ink: InkOptions?,
	Theme: ThemeOptions?,
	PersistKey: string?,
}
export type Tone = "Info" | "Success" | "Warning"
export type NoticeOptions = { Text: string, Tone: Tone?, Duration: number? }
export type RowOptions = { Weights: { number }, Gap: number? }
export type GridOptions = { Columns: number, CellHeight: number?, MinCellWidth: number?, Gap: number? }
export type ButtonOptions = {
	Text: string,
	Description: string?,
	Variant: ("Default" | "Primary" | "Ghost")?,
	Disabled: boolean?,
	Selected: boolean?,
	Hint: string?,
	RichText: boolean?,
	Callback: (() -> ())?,
}
export type ToggleOptions = {
	Text: string,
	Id: string?,
	Default: boolean?,
	Checkbox: boolean?,
	Hint: string?,
	Callback: ((boolean) -> ())?,
}
export type SliderOptions = {
	Text: string,
	Id: string?,
	Min: number?,
	Max: number?,
	Step: number?,
	Default: number?,
	Unit: string?,
	Variant: ("Normal" | "Hairline" | "Chunky")?,
	Hint: string?,
	Callback: ((number) -> ())?,
}
export type InputOptions = {
	Text: string?,
	Id: string?,
	Default: string?,
	Placeholder: string?,
	Multiline: boolean?,
	Hint: string?,
	Callback: ((string) -> ())?,
	OnSubmit: ((string) -> ())?,
}
export type DropdownOptions = {
	Text: string,
	Id: string?,
	Options: { string },
	Default: string?,
	Placeholder: string?,
	Hint: string?,
	Callback: ((string?) -> ())?,
}
export type MultiDropdownOptions = {
	Text: string,
	Id: string?,
	Options: { string },
	Default: { string }?,
	Placeholder: string?,
	Hint: string?,
	Callback: (({ string }) -> ())?,
}
export type Keybind = { Key: Enum.KeyCode?, Button: Enum.UserInputType? }
export type KeybindOptions = {
	Text: string,
	Id: string?,
	Default: Keybind?,
	Hint: string?,
	Callback: ((Keybind) -> ())?,
}
export type ProgressOptions = { Text: string, Id: string?, Default: number? }
export type ConfigValues = { [string]: any }

export type Handle = { Instance: GuiObject, Destroy: (self: Handle) -> () }
export type ValueHandle<T> = {
	Instance: GuiObject,
	Get: (self: ValueHandle<T>) -> T,
	Set: (self: ValueHandle<T>, value: T, silent: boolean?) -> (),
	Destroy: (self: ValueHandle<T>) -> (),
}
export type ButtonHandle = {
	Instance: TextButton,
	SetDisabled: (self: ButtonHandle, disabled: boolean) -> (),
	SetSelected: (self: ButtonHandle, selected: boolean) -> (),
	SetText: (self: ButtonHandle, text: string) -> (),
	Destroy: (self: ButtonHandle) -> (),
}
export type LabelHandle = {
	Instance: GuiObject,
	SetText: (self: LabelHandle, text: string) -> (),
	Destroy: (self: LabelHandle) -> (),
}
export type BadgeHandle = {
	Instance: GuiObject,
	SetText: (self: BadgeHandle, text: string) -> (),
	SetTone: (self: BadgeHandle, tone: Tone?) -> (),
	Destroy: (self: BadgeHandle) -> (),
}
export type DropdownHandle = {
	Instance: GuiObject,
	Get: (self: DropdownHandle) -> string?,
	Set: (self: DropdownHandle, value: string?, silent: boolean?) -> (),
	SetOptions: (self: DropdownHandle, options: { string }, default: string?) -> (),
	Destroy: (self: DropdownHandle) -> (),
}
export type MultiDropdownHandle = {
	Instance: GuiObject,
	Get: (self: MultiDropdownHandle) -> { string },
	Set: (self: MultiDropdownHandle, value: { string }, silent: boolean?) -> (),
	SetOptions: (self: MultiDropdownHandle, options: { string }, default: { string }?) -> (),
	Destroy: (self: MultiDropdownHandle) -> (),
}
export type HUDHandle = {
	Instance: TextButton,
	SetText: (self: HUDHandle, text: string) -> (),
}
export type RowHandle = {
	Instance: Frame,
	Columns: { Container },
	Destroy: (self: RowHandle) -> (),
}
export type Container = {
	Instance: GuiObject,
	Destroy: (self: Container) -> (),
	Section: (self: Container, title: string, hint: string?) -> Container,
	Row: (self: Container, options: RowOptions) -> RowHandle,
	Grid: (self: Container, options: GridOptions) -> Container,
	Label: (self: Container, text: string, richText: boolean?) -> LabelHandle,
	Badge: (self: Container, text: string, tone: Tone?) -> BadgeHandle,
	Separator: (self: Container) -> Handle,
	Custom: (self: Container, height: number) -> Frame,
	Button: (self: Container, options: ButtonOptions) -> ButtonHandle,
	Toggle: (self: Container, options: ToggleOptions) -> ValueHandle<boolean>,
	Slider: (self: Container, options: SliderOptions) -> ValueHandle<number>,
	Input: (self: Container, options: InputOptions) -> ValueHandle<string>,
	Dropdown: (self: Container, options: DropdownOptions) -> DropdownHandle,
	MultiDropdown: (self: Container, options: MultiDropdownOptions) -> MultiDropdownHandle,
	Keybind: (self: Container, options: KeybindOptions) -> ValueHandle<Keybind>,
	Progress: (self: Container, options: ProgressOptions) -> ValueHandle<number>,
}
export type Window = {
	Instance: ScreenGui,
	Content: Container?,
	HUD: HUDHandle?,
	Tab: (self: Window, name: string) -> Container,
	SelectTab: (self: Window, name: string) -> (),
	GetActiveTab: (self: Window) -> string?,
	SetVisible: (self: Window, visible: boolean) -> (),
	IsVisible: (self: Window) -> boolean,
	SetSize: (self: Window, size: Vector2) -> (),
	SetInk: (self: Window, options: InkOptions) -> (),
	SetTheme: (self: Window, options: ThemeOptions?) -> (),
	SaveConfig: (self: Window, name: string, values: ConfigValues) -> boolean,
	LoadConfig: (self: Window, name: string) -> ConfigValues?,
	Notify: (self: Window, options: NoticeOptions) -> Handle,
	Destroy: (self: Window) -> (),
}

type Properties = { [string]: any }
type InkSettings = { Bend: number, Roughness: number, Width: number }
type ThemeSettings = {
	Colors: { [string]: Color3 },
	SurfaceTransparency: number,
	BorderTransparency: number,
	Decorations: boolean,
}
type PaintValues = { [string]: string | number }
type Paint = { Values: PaintValues, Tween: Tween? }
type Tint = (string, number) -> ()
type PointerUpdate = (Vector2) -> ()
type BeginGesture = (GuiObject, InputObject, PointerUpdate, ScrollingFrame?, PointerUpdate?) -> boolean
-- Widget values of one window, saved in config.json inside its title folder.
type WidgetStore = {
	Read: (key: string) -> any,
	Write: (key: string, value: any) -> (),
	Claim: (explicit: string?, hint: string?) -> string,
}
type Context = {
	Flat: boolean,
	Overlay: Frame,
	Ink: InkSettings,
	Theme: ThemeSettings,
	Paint: { [Instance]: Paint },
	Refresh: { [Instance]: () -> () },
	Redraw: { [Frame]: () -> () },
	Seed: number,
	Motion: boolean,
	HintsEnabled: boolean,
	Store: WidgetStore?,
	Adjust: { [GuiObject]: (number) -> () },
	BeginGesture: BeginGesture,
	Tweens: typeof(setmetatable({} :: { [Instance]: Tween }, { __mode = "k" })),
	Flushers: { [Instance]: () -> () },
	Popovers: { [Instance]: () -> () },
	Hints: { [Instance]: () -> () },
}

local DEFAULT_COLORS: { [string]: Color3 } = table.freeze({
	Night = Color3.fromHex("100c17"),
	Panel = Color3.fromHex("20172d"),
	Inset = Color3.fromHex("0f0a17"),
	Hover = Color3.fromHex("66458e"),
	Ink = Color3.fromHex("c5a3e4"),
	Strong = Color3.fromHex("e0c2fc"),
	Violet = Color3.fromHex("784abd"),
	Purple = Color3.fromHex("b180e4"),
	Bright = Color3.fromHex("dfbdf9"),
	Primary = Color3.fromHex("553478"),
	PrimaryHover = Color3.fromHex("69428f"),
	Checked = Color3.fromHex("623d8b"),
	Text = Color3.fromHex("f3eaf7"),
	Muted = Color3.fromHex("c6b7d1"),
	Dim = Color3.fromHex("a093ad"),
	Shadow = Color3.fromHex("06030b"),
	Success = Color3.fromHex("a0e7b6"),
	Warning = Color3.fromHex("f1d188"),
	Backdrop = Color3.fromHex("2a1b3c"),
	Header = Color3.fromHex("38264e"),
	Heading = Color3.fromHex("593d72"),
	Focus = Color3.fromHex("2c1d3e"),
	Far = Color3.fromHex("382a49"),
	Near = Color3.fromHex("2b1d3b"),
})

local FLAT_THEME: ThemeOptions = table.freeze({
	Background = Color3.fromHex("141b23"),
	Panel = Color3.fromHex("2c3a46"),
	Inset = Color3.fromHex("202b35"),
	Text = Color3.fromHex("dbe7ec"),
	MutedText = Color3.fromHex("9eb1bc"),
	Border = Color3.fromHex("3e5360"),
	Accent = Color3.fromHex("46c1a9"),
	AccentLight = Color3.fromHex("98e7d9"),
})

local Vellum = {}
local FULL = UDim2.fromScale(1, 1)
local HALFWAY = Vector2.new(0.5, 0.5)
local MONO = Enum.Font.Code
local PIXEL = Enum.Font.Arcade
local HOVER_TWEEN = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local CURTAIN_TWEEN = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local CURTAIN_TIME = 0.3
local INK_DEFAULTS = { Bend = 4, Roughness = 1, Width = 1.25 }
local EDGE_BIAS = { 1, -0.72, -0.88, 0.64 }

local function fade(base: number, extra: number): number
	return base + (1 - base) * extra
end

local function applyPaint(context: Context, object: Instance, binding: Paint, changes: PaintValues?, animated: boolean?)
	if (animated or changes == nil) and binding.Tween then
		local previous = binding.Tween
		binding.Tween = nil
		previous:Cancel()
	end
	local theme = context.Theme
	local values: Properties = {}
	for property, value in changes or binding.Values do
		if type(value) == "string" then
			values[property] = theme.Colors[value]
		else
			values[property] = fade(value, if property == "Transparency" then theme.BorderTransparency else theme.SurfaceTransparency)
		end
	end
	if animated and context.Motion then
		local tween = TweenService:Create(object, HOVER_TWEEN, values)
		binding.Tween = tween
		tween.Completed:Once(function()
			if binding.Tween == tween then binding.Tween = nil end
			tween:Destroy()
		end)
		tween:Play()
	else
		local target: any = object
		for property, value in values do target[property] = value end
	end
end

local function paint(context: Context, object: Instance, changes: PaintValues, animated: boolean?)
	local binding = context.Paint[object]
	if not binding then
		binding = { Values = {} }
		context.Paint[object] = binding
		object.Destroying:Once(function() context.Paint[object] = nil end)
	end
	for property, value in changes do binding.Values[property] = value end
	applyPaint(context, object, binding, changes, animated)
end

local function watchTheme(context: Context, object: Instance, refresh: () -> ())
	context.Refresh[object] = refresh
	object.Destroying:Once(function() context.Refresh[object] = nil end)
	refresh()
end

local function applyTheme(context: Context, theme: ThemeSettings)
	context.Theme = theme
	for object, binding in context.Paint do
		if object.Parent then applyPaint(context, object, binding) end
	end
	for object, refresh in context.Refresh do
		if object.Parent then refresh() end
	end
end

local function make(className: string, parent: Instance?, properties: Properties, context: Context?): any
	local instance: any = Instance.new(className)
	local visuals: PaintValues? = nil
	for property, value in pairs(properties) do
		if context and ((type(value) == "string" and (property == "Color" or property:sub(-6) == "Color3"))
			or (property == "BackgroundTransparency" and value ~= 1) or property == "Transparency") then
			local changes = visuals or {}
			changes[property] = value
			visuals = changes
		else
			instance[property] = value
		end
	end
	if context and visuals then paint(context, instance, visuals) end
	instance.Parent = parent
	return instance
end

local function frame(parent: Instance, name: string, properties: Properties, context: Context?): Frame
	properties.Name = name
	properties.BorderSizePixel = 0
	if properties.BackgroundTransparency == nil then
		properties.BackgroundTransparency = 1
	end
	return make("Frame", parent, properties, context)
end

local function textLabel(context: Context, parent: Instance, text: string, properties: Properties): TextLabel
	properties.BackgroundTransparency = properties.BackgroundTransparency or 1
	properties.BorderSizePixel = 0
	properties.Font = properties.Font or (if context.Flat then Enum.Font.Gotham else MONO)
	properties.TextColor3 = properties.TextColor3 or "Text"
	properties.TextSize = properties.TextSize or 13
	properties.TextXAlignment = properties.TextXAlignment or Enum.TextXAlignment.Left
	properties.TextTruncate = properties.TextTruncate or Enum.TextTruncate.AtEnd
	properties.Text = text
	return make("TextLabel", parent, properties, context)
end

local function textButton(context: Context, parent: Instance, text: string, properties: Properties): TextButton
	properties.BackgroundTransparency = properties.BackgroundTransparency or 1
	properties.BorderSizePixel = 0
	properties.Active = true
	properties.AutoButtonColor = false
	properties.Selectable = true
	properties.Font = properties.Font or (if context.Flat then Enum.Font.GothamBold else MONO)
	properties.TextColor3 = "Text"
	properties.TextSize = properties.TextSize or (if context.Flat then 12 else 13)
	properties.TextTruncate = Enum.TextTruncate.AtEnd
	properties.Text = text
	return make("TextButton", parent, properties, context)
end

local function list(parent: Instance, gap: number, direction: Enum.FillDirection?): UIListLayout
	return make("UIListLayout", parent, {
		FillDirection = direction or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
	})
end

local function watchHeight(host: Frame, layout: UIGridStyleLayout, sync: ((number) -> ())?)
	local function update()
		local height = layout.AbsoluteContentSize.Y
		host.Size = UDim2.new(host.Size.X.Scale, host.Size.X.Offset, 0, height)
		if sync then sync(height) end
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
	update()
end

local function animate(context: Context, object: Instance, properties: Properties, info: TweenInfo?)
	if not context.Motion then
		local target: any = object
		for property, value in pairs(properties) do
			target[property] = value
		end
		return
	end
	local previous = context.Tweens[object]
	if previous then
		context.Tweens[object] = nil
		previous:Cancel()
		previous:Destroy()
	end
	local tween = TweenService:Create(object, info or HOVER_TWEEN, properties)
	context.Tweens[object] = tween
	tween.Completed:Once(function()
		if context.Tweens[object] == tween then context.Tweens[object] = nil end
		tween:Destroy()
	end)
	tween:Play()
end

local function dismissPopovers(context: Context, except: Instance?)
	for object, dismiss in pairs(context.Popovers) do
		if object ~= except and object.Parent then dismiss() end
	end
end

local function hideHints(context: Context)
	for _, dismiss in pairs(context.Hints) do dismiss() end
end

local function flushFields(context: Context)
	for _, flush in pairs(context.Flushers) do flush() end
end

local function gradient(context: Context, target: GuiObject, first: string, last: string, rotation: number)
	if context.Flat then
		paint(context, target, { BackgroundColor3 = first })
		return
	end
	target.BackgroundColor3 = Color3.new(1, 1, 1)
	local fill: UIGradient = make("UIGradient", target, { Rotation = rotation })
	watchTheme(context, fill, function()
		local colors = context.Theme.Colors
		fill.Color = ColorSequence.new(colors[first], colors[last])
	end)
end

local function finite(value: number): boolean
	return value == value and math.abs(value) < math.huge
end

local function bounded(value: number?, fallback: number, min: number, max: number): number
	return if value ~= nil and finite(value) then math.clamp(value, min, max) else fallback
end

-- Files stay inside a title folder; plain Roblox has no file API.
type FileBridge = { Read: (string) -> string?, Write: (string, string) -> boolean, EnsureFolder: (string) -> () }
type SavedLayout = { [string]: any }
type SettingValue = string | number | boolean
type SettingsValues = { [string]: SettingValue? }
type SavedSettings = { Windows: { [string]: SettingsValues } }
type WindowStorage = {
	Files: FileBridge?,
	Folder: string,
	ConfigFolder: string,
	LayoutPath: string,
	Layout: SavedLayout,
	SettingsPath: string,
	Settings: SavedSettings,
	Preferences: SettingsValues,
	ValuesPath: string,
	Values: { [string]: any },
}

local LAYOUT_FORMAT = 1
local LAYOUT_SAVE_DELAY = 0.2
-- Every window keeps its files in workspace/VellumLib/<Title>/.
local CONFIG_ROOT = "VellumLib"
local CONFIG_FORMAT = 1

local function executorEnvironment(): { [string]: any }
	local loaded, environment = pcall(getfenv, 0)
	local base: { [string]: any } = if loaded and type(environment) == "table" then environment else _G
	local getgenv = base.getgenv
	if type(getgenv) == "function" then
		local ok, shared = pcall(getgenv)
		if ok and type(shared) == "table" then return shared end
	end
	return base
end

local bridgeProbed = false
local bridge: FileBridge? = nil

local function fileBridge(): FileBridge?
	if bridgeProbed then return bridge end
	bridgeProbed = true
	local environment = executorEnvironment()
	local readFile, writeFile, fileExists = environment.readfile, environment.writefile, environment.isfile
	local makeFolder, folderExists = environment.makefolder, environment.isfolder
	if type(readFile) ~= "function" or type(writeFile) ~= "function" or type(makeFolder) ~= "function" then return nil end
	bridge = {
		Read = function(path: string): string?
			if type(fileExists) == "function" then
				local ok, present = pcall(fileExists, path)
				if not ok or present ~= true then return nil end
			end
			local ok, content = pcall(readFile, path)
			return if ok and type(content) == "string" then content else nil
		end,
		Write = function(path: string, content: string): boolean
			local ok, result = pcall(writeFile, path, content)
			return ok and result ~= false
		end,
		EnsureFolder = function(path: string)
			if type(folderExists) == "function" then
				local ok, present = pcall(folderExists, path)
				if ok and present == true then return end
			end
			pcall(makeFolder, path)
		end,
	}
	return bridge
end

local function pathPart(value: string): string
	local function escape(character: string): string
		return string.format("%%%02X", string.byte(character))
	end
	-- Encode forbidden bytes rather than replacing them with a shared placeholder.
	local part = value:gsub('[%%<>:"/\\|?*%c]', escape):gsub("[. ]+$", function(suffix)
		return (suffix:gsub(".", escape))
	end)
	local stem = (part:match("^[^.]*") or ""):gsub(" +$", ""):upper()
	local port = stem:match("^COM(.+)$") or stem:match("^LPT(.+)$")
	if part == "" or stem == "CON" or stem == "PRN" or stem == "AUX" or stem == "NUL"
		or stem == "CONIN$" or stem == "CONOUT$"
		or (port and (port:match("^[1-9]$") or port == "\u{00B9}" or port == "\u{00B2}" or port == "\u{00B3}")) then
		return "%_" .. part
	end
	return part
end

local function readJson(files: FileBridge?, path: string): Properties?
	local content = if files then files.Read(path) else nil
	if not content then return nil end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, content)
	return if ok and type(decoded) == "table" then decoded else nil
end

local function writeJson(files: FileBridge?, path: string, value: unknown): boolean
	if not files then return false end
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, value)
	return ok and type(encoded) == "string" and files.Write(path, encoded)
end

local layoutCache: { [string]: SavedLayout } = {}

local function layoutData(files: FileBridge?, path: string): SavedLayout
	local cached = layoutCache[path]
	if cached then return cached end
	local data: SavedLayout = { Format = LAYOUT_FORMAT }
	for key, value in readJson(files, path) or {} do
		if type(key) == "string" and type(value) == "table" then data[key] = value end
	end
	layoutCache[path] = data
	return data
end

local function savedPosition(storage: WindowStorage, key: string): UDim2?
	local record = storage.Layout[key]
	if type(record) ~= "table" then return nil end
	local x, y = (record :: SavedLayout).X, (record :: SavedLayout).Y
	if type(x) ~= "table" or type(y) ~= "table" then return nil end
	local scaleX, offsetX, scaleY, offsetY = x.Scale, x.Offset, y.Scale, y.Offset
	if type(scaleX) ~= "number" or type(offsetX) ~= "number" or type(scaleY) ~= "number" or type(offsetY) ~= "number" then return nil end
	if not (finite(scaleX) and finite(offsetX) and finite(scaleY) and finite(offsetY)) then return nil end
	return UDim2.new(math.clamp(scaleX, 0, 1), offsetX, math.clamp(scaleY, 0, 1), offsetY)
end

local function storePosition(storage: WindowStorage, key: string, position: UDim2)
	local data = storage.Layout
	local previous = data[key]
	if type(previous) == "table" then
		local x, y = (previous :: SavedLayout).X, (previous :: SavedLayout).Y
		if type(x) == "table" and type(y) == "table"
			and x.Scale == position.X.Scale and x.Offset == position.X.Offset
			and y.Scale == position.Y.Scale and y.Offset == position.Y.Offset then
			return
		end
	end
	data[key] = {
		X = { Scale = position.X.Scale, Offset = position.X.Offset },
		Y = { Scale = position.Y.Scale, Offset = position.Y.Offset },
	}
	if storage.Files and not writeJson(storage.Files, storage.LayoutPath, data) then data[key] = previous end
end

local SETTINGS_COLORS = {
	{ Key = "Accent", Label = "Accent", Role = "Violet" },
	{ Key = "AccentLight", Label = "Highlight", Role = "Bright" },
	{ Key = "Background", Label = "Background", Role = "Night" },
	{ Key = "Panel", Label = "Panels", Role = "Panel" },
	{ Key = "Inset", Label = "Input fields", Role = "Inset" },
	{ Key = "Text", Label = "Main text", Role = "Text" },
	{ Key = "MutedText", Label = "Muted text", Role = "Muted" },
	{ Key = "Border", Label = "Borders", Role = "Ink" },
	{ Key = "Success", Label = "Success", Role = "Success" },
	{ Key = "Warning", Label = "Warning", Role = "Warning" },
}
local settingsCache: { [string]: SavedSettings } = {}

local function settingsData(files: FileBridge?, path: string): SavedSettings
	local cached = settingsCache[path]
	if cached then return cached end
	local data: SavedSettings = { Windows = {} }
	local decoded = readJson(files, path)
	if decoded and type(decoded.Windows) == "table" then
		for key, entry in decoded.Windows do
			if type(key) == "string" and type(entry) == "table" then
				local values: SettingsValues = {}
				for field, value in entry do
					if type(field) == "string" and (type(value) == "string" or type(value) == "boolean"
						or (type(value) == "number" and finite(value))) then values[field] = value end
				end
				data.Windows[key] = values
			end
		end
	end
	settingsCache[path] = data
	return data
end

local valuesCache: { [string]: { [string]: any } } = {}

local function valuesData(files: FileBridge?, path: string): { [string]: any }
	local cached = valuesCache[path]
	if cached then return cached end
	local data: { [string]: any } = {}
	local decoded = readJson(files, path)
	local source: any = if decoded ~= nil then (decoded :: any).Values else nil
	if source == nil then source = decoded end
	if type(source) == "table" then
		for field, value in source :: { [string]: any } do
			if type(field) == "string" and field ~= "Format" then data[field] = value end
		end
	end
	valuesCache[path] = data
	return data
end

local function openStorage(title: string, key: string): WindowStorage
	local files = fileBridge()
	local folder = CONFIG_ROOT .. "/" .. pathPart(title)
	local configFolder = folder .. "/configs"
	if files then
		files.EnsureFolder(CONFIG_ROOT)
		files.EnsureFolder(folder)
		files.EnsureFolder(configFolder)
	end

	local layoutPath = folder .. "/layout.json"
	local layout = layoutData(files, layoutPath)
	local hudKey = key .. ":hud"
	if files and (type(layout[key]) ~= "table" or layout[hudKey] == nil) then
		local legacy = layoutData(files, "vellum_layout.json")
		local changed = false
		for _, slot in { key, hudKey } do
			if type(layout[slot]) ~= "table" and type(legacy[slot]) == "table" then
				layout[slot] = legacy[slot]
				changed = true
			end
		end
		if changed then writeJson(files, layoutPath, layout) end
	end

	local settingsPath = folder .. "/settings.json"
	local settings = settingsData(files, settingsPath)
	local preferences = settings.Windows[key]
	if not preferences then
		-- Migrate only data associated with this key, not the old global theme.
		local previous = if files then settingsData(files, "vellum_settings.json").Windows[key] else nil
		preferences = if previous then table.clone(previous) else {}
		settings.Windows[key] = preferences
		writeJson(files, settingsPath, settings)
	end
	local valuesPath = folder .. "/config.json"
	return {
		Files = files, Folder = folder, ConfigFolder = configFolder,
		LayoutPath = layoutPath, Layout = layout,
		SettingsPath = settingsPath, Settings = settings, Preferences = preferences,
		ValuesPath = valuesPath, Values = valuesData(files, valuesPath),
	}
end

local function storeSettings(storage: WindowStorage?)
	if storage then writeJson(storage.Files, storage.SettingsPath, storage.Settings) end
end

local function parseHexColor(hex: string): Color3?
	local cleaned = hex:match("^%s*#?(%x%x%x%x%x%x)%s*$")
	return if cleaned then Color3.fromHex(cleaned) else nil
end

local function settingFlag(value: SettingValue?, default: boolean): boolean
	return if type(value) == "boolean" then value else default
end

local function settingNumber(value: SettingValue?, default: number): number
	return if type(value) == "number" and finite(value) then value else default
end

local function settingKey(value: SettingValue?, default: Enum.KeyCode?): Enum.KeyCode?
	if value == false then return nil end
	if type(value) == "string" and value ~= "Unknown" then
		for _, key in Enum.KeyCode:GetEnumItems() do
			if key.Name == value then return key :: Enum.KeyCode end
		end
	end
	return default
end

-- Widget keys are the visible label (or an explicit Id), so config.json stays readable.
local function configSlug(hint: string?): string
	local text = if type(hint) == "string" then hint else ""
	text = text:gsub("<[^>]*>", ""):gsub("%s+", " ")
	text = (text:match("^%s*(.-)%s*$") or ""):gsub("%c", "")
	if text == "" then return "widget" end
	if #text > 64 then text = text:sub(1, 64) end
	return text
end

local function sameList(left: { string }, right: { string }): boolean
	if #left ~= #right then return false end
	for index, value in ipairs(left) do
		if right[index] ~= value then return false end
	end
	return true
end

local function stringList(raw: unknown): { string }?
	if type(raw) ~= "table" then return nil end
	local list: { string } = {}
	for _, value in raw :: { any } do
		if type(value) ~= "string" then return nil end
		table.insert(list, value)
	end
	return list
end

local function bindRecord(bind: Keybind): { Key: string?, Button: string? }
	return { Key = if bind.Key then bind.Key.Name else nil, Button = if bind.Button then bind.Button.Name else nil }
end

local function decodeBind(raw: unknown): Keybind?
	if type(raw) ~= "table" then return nil end
	local record = raw :: { [string]: any }
	local bind: Keybind = {}
	if type(record.Key) == "string" then
		for _, key in Enum.KeyCode:GetEnumItems() do
			if key.Name == record.Key then bind.Key = key; break end
		end
	end
	if type(record.Button) == "string" then
		for _, kind in Enum.UserInputType:GetEnumItems() do
			if kind.Name == record.Button then bind.Button = kind; break end
		end
	end
	if bind.Key == nil and bind.Button == nil then return nil end
	return bind
end

-- Restored values reach user callbacks once, so saved state applies to the running app.
local function notifyRestored(root: GuiObject, callback: unknown, value: unknown)
	if type(callback) ~= "function" or not root.Parent then return end
	task.defer(function()
		if not root.Parent then return end
		pcall(callback :: (any) -> (), value)
	end)
end

local function resolveInk(options: InkOptions, previous: InkSettings): InkSettings
	return {
		Bend = bounded(options.Bend, previous.Bend, 0, 10),
		Roughness = bounded(options.Roughness, previous.Roughness, 0, 7),
		Width = bounded(options.Width, previous.Width, 0.75, 3),
	}
end

local function luminance(color: Color3): number
	local function linear(channel: number): number
		return if channel <= 0.04045 then channel / 12.92 else ((channel + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * linear(color.R) + 0.7152 * linear(color.G) + 0.0722 * linear(color.B)
end

local function resolveTheme(options: ThemeOptions, flat: boolean): ThemeSettings
	local colors = table.clone(DEFAULT_COLORS)
	local base: ThemeOptions = if flat then FLAT_THEME else {}
	colors.Night = options.Background or base.Background or colors.Night
	colors.Panel = options.Panel or base.Panel or colors.Panel
	colors.Inset = options.Inset or base.Inset or colors.Inset
	colors.Text = options.Text or base.Text or colors.Text
	colors.Muted = options.MutedText or base.MutedText or colors.Muted
	colors.Success = options.Success or colors.Success
	colors.Warning = options.Warning or colors.Warning
	if flat or options.MutedText then colors.Dim = colors.Muted:Lerp(colors.Panel, 0.24) end

	local accent = options.Accent or base.Accent or colors.Violet
	if flat or options.Accent or options.Panel then
		colors.Hover = accent:Lerp(colors.Panel, 0.28)
		colors.Primary = accent:Lerp(colors.Panel, 0.42)
		colors.PrimaryHover = accent:Lerp(colors.Panel, 0.22)
		colors.Checked = accent:Lerp(colors.Panel, 0.29)
		colors.Header = colors.Panel:Lerp(accent, 0.27)
		colors.Heading = colors.Panel:Lerp(accent, 0.53)
		colors.Far = colors.Panel:Lerp(accent, 0.22)
		colors.Near = colors.Panel:Lerp(accent, 0.12)
	end
	if flat or options.Accent or options.Inset then colors.Focus = colors.Inset:Lerp(accent, 0.25) end
	if flat or options.Background or options.Panel or options.Accent then colors.Backdrop = colors.Night:Lerp(colors.Header, 0.6) end
	if flat or options.Accent then
		local white = Color3.new(1, 1, 1)
		colors.Violet = accent
		colors.Purple = accent:Lerp(white, 0.32)
		colors.Bright = accent:Lerp(white, 0.65)
		colors.Strong = accent:Lerp(white, 0.55)
		colors.Ink = accent:Lerp(white, 0.46)
	end
	local accentLight = options.AccentLight or (if not options.Accent then base.AccentLight else nil)
	if accentLight then
		colors.Purple, colors.Bright, colors.Strong = accentLight, accentLight, accentLight
	end
	if flat then
		local accentLuminance = luminance(accent)
		local light = accentLuminance >= 0.179
		colors.Primary = accent
		colors.PrimaryHover = accent:Lerp(if light then Color3.new(1, 1, 1) else Color3.new(), 0.14)
		colors.OnAccent = if accentLuminance >= 0.25 then Color3.fromHex("0e2424") elseif light then Color3.new() else Color3.new(1, 1, 1)
		colors.Hover = colors.Panel:Lerp(colors.Text, 0.14)
	end
	colors.Ink = options.Border or base.Border or colors.Ink
	return {
		Colors = colors,
		SurfaceTransparency = bounded(options.SurfaceTransparency, 0, 0, 1),
		BorderTransparency = bounded(options.BorderTransparency, 0, 0, 1),
		Decorations = not flat and options.Decorations ~= false,
	}
end

local function toneColor(tone: Tone?): string
	return if tone == "Success" then "Success" elseif tone == "Warning" then "Warning" else "Bright"
end

local function diamond(context: Context, parent: Instance, center: UDim2, size: number, color: string, rotation: number?): Frame
	local mark = frame(parent, "Mark", {
		AnchorPoint = HALFWAY,
		Position = center,
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 0,
		Rotation = rotation or 45,
		ZIndex = 2,
	})
	paint(context, mark, { BackgroundColor3 = color })
	return mark
end

local function segment(pool: { Frame }, index: number, parent: Frame, a: Vector2, b: Vector2, width: number, lengthScale: number): Frame
	local line = pool[index] or frame(parent, "Stroke", { AnchorPoint = HALFWAY, BackgroundTransparency = 0 })
	pool[index] = line
	local middle = (a + b) / 2
	local delta = b - a
	local length = delta.Magnitude * lengthScale + (if lengthScale == 1 then width * 0.35 else 0)
	line.Position = UDim2.fromOffset(middle.X, middle.Y)
	line.Size = UDim2.fromOffset(math.max(1, math.ceil(length)), width)
	line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	line.Visible = true
	return line
end

local function hideUnused(pool: { Frame }, count: number)
	for index = count + 1, #pool do
		pool[index].Visible = false
	end
end

local function tintSegments(pool: { Frame }, color: Color3, transparency: number)
	for _, line in pool do
		line.BackgroundColor3 = color
		line.BackgroundTransparency = transparency
	end
end

local function hatch(context: Context, parent: GuiObject, transparency: number): Frame
	local layer = frame(parent, "Hatch", { Size = FULL, ClipsDescendants = true })
	if context.Flat then return layer end
	local pool: { Frame } = {}
	local function repaint()
		local theme = context.Theme
		tintSegments(pool, theme.Colors.Strong, if theme.Decorations then fade(transparency, theme.SurfaceTransparency) else 1)
	end
	local function draw()
		local size = layer.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			hideUnused(pool, 0)
			return
		end
		local slant = size.Y * 0.82
		local stride = math.max(7, (size.X + slant) / 44)
		local count = math.ceil((size.X + slant) / stride)
		for index = 1, count do
			local x = index * stride
			segment(pool, index, layer, Vector2.new(x, 0), Vector2.new(x - slant, size.Y), 1, 1)
		end
		hideUnused(pool, count)
		repaint()
	end
	watchTheme(context, layer, repaint)
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
	draw()
	return layer
end

local function dashes(context: Context, parent: GuiObject, position: UDim2): Frame
	local layer = frame(parent, "Dashes", { Position = position, Size = UDim2.new(1, 0, 0, 1), ZIndex = 2 })
	if context.Flat then
		watchTheme(context, layer, function()
			layer.BackgroundColor3 = context.Theme.Colors.Ink
			layer.BackgroundTransparency = fade(0.35, context.Theme.BorderTransparency)
		end)
		return layer
	end
	local pool: { Frame } = {}
	local function repaint()
		local theme = context.Theme
		tintSegments(pool, theme.Colors.Ink, fade(0.64, theme.BorderTransparency))
	end
	local function draw()
		local width = layer.AbsoluteSize.X
		local stride = math.max(8, width / 48)
		local count = math.ceil(width / stride)
		for index = 1, count do
			local x = (index - 1) * stride
			segment(pool, index, layer, Vector2.new(x, 0.5), Vector2.new(math.min(x + stride * 0.55, width), 0.5), 1, 1)
		end
		hideUnused(pool, count)
		repaint()
	end
	watchTheme(context, layer, repaint)
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
	draw()
	return layer
end

local function ink(context: Context, parent: GuiObject, echo: boolean?, dashed: boolean?, radius: number?): Tint
	if context.Flat then
		make("UICorner", parent, { CornerRadius = UDim.new(0, radius or 7) })
		local stroke: UIStroke = make("UIStroke", parent, {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Color = "Ink", Transparency = 0.5,
		}, context)
		return function(role, alpha)
			paint(context, stroke, { Color = role, Transparency = alpha })
		end
	end
	local layer = frame(parent, "Ink", { Size = FULL, ZIndex = 6 })
	local main: { Frame } = {}
	local second: { Frame } = {}
	local role, alpha = "Ink", 0.5
	context.Seed += 1
	local seed = context.Seed

	local function repaint()
		local theme = context.Theme
		local color, transparency = theme.Colors[role], fade(alpha, theme.BorderTransparency)
		tintSegments(main, color, transparency)
		tintSegments(second, color, fade(transparency, 0.63))
	end

	-- Use pooled, non-interactive segments so contours survive resizing without image assets.
	local function contour(pool: { Frame }, size: Vector2, pass: number)
		local settings = context.Ink
		local half = (math.min(size.X, size.Y) - 1) / 2
		local width = math.min(math.round(settings.Width), math.floor(half))
		-- Allow for the rotated stroke and integer pixel offsets inside clipped controls.
		local padding = math.min(width / 2 + 1.5, half)
		local inset = math.min(padding + (if pass == 1 then 1 else 3), half)
		local topLeft = Vector2.new(inset, inset)
		local bottomRight = size - topLeft
		local inner = bottomRight - topLeft
		local corners = { topLeft, Vector2.new(bottomRight.X, inset), bottomRight, Vector2.new(inset, bottomRight.Y), topLeft }
		local index = 0
		for side = 1, 4 do
			local first = corners[side]
			local delta = corners[side + 1] - corners[side]
			local length = delta.Magnitude
			local depth = if delta.X == 0 then inner.X else inner.Y
			local normal = Vector2.new(-delta.Y, delta.X) / length
			local bend = math.min(settings.Bend * math.min(length / 80, 1), depth * 0.26) * EDGE_BIAS[side] * pass
			local grain = math.min(settings.Roughness, depth * 0.22, length * 0.09)
			local maxInward = math.max(0, (depth - width) / 2)
			local steps = if dashed then math.clamp(math.ceil(length / 13), 1, 28)
				elseif bend == 0 and grain == 0 then 1 else math.clamp(math.ceil(length / 29), 2, 20)
			local last = first
			for point = 1, steps do
				local t = point / steps
				local wobble = math.noise(t * 4 + side * 5, seed * 0.47, pass * 7) * 1.9
				local curve = if point == steps then 0 else math.clamp(4 * t * (1 - t) * bend + wobble * grain, padding - inset, maxInward)
				local target = first + delta * t + normal * curve
				index += 1
				segment(pool, index, layer, last, target, width, if dashed then 0.58 else 1)
				last = target
			end
		end
		hideUnused(pool, index)
	end

	local function draw()
		local size = layer.AbsoluteSize
		if math.min(size.X, size.Y) < 3 then
			hideUnused(main, 0)
			hideUnused(second, 0)
			return
		end
		if echo and (context.Ink.Bend ~= 0 or context.Ink.Roughness ~= 0) then
			contour(second, size, 0.7)
		else
			hideUnused(second, 0)
		end
		contour(main, size, 1)
		repaint()
	end
	context.Redraw[layer] = draw
	layer.Destroying:Once(function()
		context.Redraw[layer] = nil
	end)
	watchTheme(context, layer, repaint)
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
	draw()
	return function(nextRole, transparency)
		role, alpha = nextRole, transparency
		repaint()
	end
end

local function hover(button: GuiButton, render: (boolean) -> ())
	local hovered, selected = false, false
	button.MouseEnter:Connect(function()
		hovered = true
		render(true)
	end)
	button.MouseLeave:Connect(function()
		hovered = false
		render(selected)
	end)
	button.SelectionGained:Connect(function()
		selected = true
		render(true)
	end)
	button.SelectionLost:Connect(function()
		selected = false
		render(hovered)
	end)
end

local function handle(root: GuiObject): Handle
	return {
		Instance = root,
		Destroy = function()
			root:Destroy()
		end,
	}
end

local function valueHandle<T>(root: GuiObject, get: () -> T, set: (T, boolean?) -> ()): ValueHandle<T>
	return {
		Instance = root,
		Get = function()
			return get()
		end,
		Set = function(_, value, silent)
			if root.Parent then
				set(value, silent)
			end
		end,
		Destroy = function()
			root:Destroy()
		end,
	}
end

local function fieldLabel(context: Context, parent: GuiObject, text: string, right: boolean?): TextLabel
	return textLabel(context, parent, text, {
		Name = if right then "Value" else "Label",
		Position = if right then UDim2.fromScale(0.55, 0) else UDim2.fromOffset(0, 0),
		Size = UDim2.new(if right then 0.45 else 0.55, 0, 0, 17),
		TextSize = if right then 14 else 11,
		Font = if right then PIXEL else MONO,
		TextColor3 = if right then "Bright" else "Muted",
		TextXAlignment = if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
		ZIndex = 2,
	})
end

local function caption(context: Context, parent: GuiObject, text: string, position: UDim2, size: UDim2, color: string?): TextLabel
	return textLabel(context, parent, text, { Position = position, Size = size, TextColor3 = color or "Muted", ZIndex = 2 })
end

local function releaseFocus(owner: GuiObject, replacement: GuiObject?)
	local selected = GuiService.SelectedObject
	if selected and selected:IsDescendantOf(owner) then GuiService.SelectedObject = replacement end
	local editor = UserInputService:GetFocusedTextBox()
	if editor and editor:IsDescendantOf(owner) then editor:ReleaseFocus() end
end

local function adjustSelected(context: Context, key: Enum.KeyCode)
	local selection = GuiService.SelectedObject
	local adjust = if selection then context.Adjust[selection] else nil
	if not adjust then return end
	if key == Enum.KeyCode.Left or key == Enum.KeyCode.ButtonL1 then adjust(-1)
	elseif key == Enum.KeyCode.Right or key == Enum.KeyCode.ButtonR1 then adjust(1) end
end

local function createContainer(context: Context, host: Frame, viewport: ScrollingFrame, root: GuiObject, dispose: (() -> ())?): Container
	local container = { Instance = root }
	local overlay = context.Overlay
	local order = 0

	local function place(properties: Properties): Properties
		assert(host.Parent ~= nil, "Vellum: container has been destroyed")
		order += 1
		properties.LayoutOrder = order
		return properties
	end

	local function row(name: string, height: number): Frame
		return frame(host, name, place({ Size = UDim2.new(1, 0, 0, height) }))
	end

	local function dismissWhenHidden(view: GuiObject)
		view:GetPropertyChangedSignal("Visible"):Connect(function()
			if view.Visible then return end
			dismissPopovers(context)
			hideHints(context)
			releaseFocus(view, nil)
		end)
	end

	local function hint(anchor: GuiObject, text: string?)
		if not text or text == "" then return end
		local tip: Frame? = nil
		local timer: thread? = nil
		local function hide()
			if timer then task.cancel(timer); timer = nil end
			if tip then tip.Visible = false end
		end
		local function place()
			local layer = tip
			if not layer then return end
			local area = overlay.AbsoluteSize
			local font = if context.Flat then Enum.Font.Gotham else MONO
			local measured = TextService:GetTextSize(text, 11, font, Vector2.new(240, 48)).X
			local width = math.min(math.max(60, area.X - 16), measured + 18)
			local height = 22
			local anchorPosition = anchor.AbsolutePosition - overlay.AbsolutePosition
			local left = math.clamp(anchorPosition.X + anchor.AbsoluteSize.X / 2 - width / 2, 8, math.max(8, area.X - width - 8))
			local top = anchorPosition.Y - height - 6
			if top < 6 then top = anchorPosition.Y + anchor.AbsoluteSize.Y + 6 end
			layer.Size = UDim2.fromOffset(width, height)
			layer.Position = UDim2.fromOffset(left, top)
		end
		local function show()
			timer = nil
			if not context.HintsEnabled then return end
			local owner: Instance? = anchor
			while owner and owner ~= overlay do
				if owner:IsA("GuiObject") and not owner.Visible then return end
				owner = owner.Parent
			end
			if not owner or not overlay.Visible then return end
			if not tip then
				local layer = frame(overlay, "Hint", {
					BackgroundColor3 = "Inset", BackgroundTransparency = 0.04,
					Visible = false, ZIndex = 46,
				}, context)
				make("UIStroke", layer, { Color = "Ink", Transparency = 0.4, Thickness = 1 }, context)
				textLabel(context, layer, text, {
					Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -18, 1, 0),
					TextSize = 11, ZIndex = 47,
				})
				tip = layer
			end
			local layer = tip
			if layer then
				layer.Visible = true
				place()
			end
		end
		context.Hints[anchor] = hide
		anchor.MouseEnter:Connect(function()
			if timer or not context.HintsEnabled then return end
			timer = task.delay(0.4, show)
		end)
		anchor.MouseLeave:Connect(hide)
		anchor.Destroying:Once(function()
			hide()
			context.Hints[anchor] = nil
			if tip then tip:Destroy() end
		end)
	end

	-- Keep transient UI outside layout containers and the clipped scrolling page.
	local function floatingMenu(): (ScrollingFrame, Frame)
		local shield = frame(overlay, "MenuShield", {
			Size = FULL, BackgroundTransparency = 1, Visible = false, Active = true, ZIndex = 44,
		})
		local menu: ScrollingFrame = make("ScrollingFrame", overlay, {
			Name = "Menu",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(0, 0),
			Visible = false,
			Active = true,
			BorderSizePixel = 0,
			BackgroundColor3 = "Panel",
			BackgroundTransparency = 0.04,
			CanvasSize = UDim2.fromOffset(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = "Purple",
			ZIndex = 45,
		}, context)
		make("UIStroke", menu, { Color = "Ink", Transparency = 0.35, Thickness = 1 }, context)
		return menu, shield
	end

	-- Shared geometry for an overlay menu opened below (or above) its control.
	local function placeOverlay(menu: ScrollingFrame, owner: GuiObject, canvas: number)
		local area = overlay.AbsoluteSize
		local width = math.min(math.max(120, owner.AbsoluteSize.X), math.max(1, area.X - 12))
		local left = owner.AbsolutePosition.X - overlay.AbsolutePosition.X
		local top = owner.AbsolutePosition.Y - overlay.AbsolutePosition.Y
		local below = top + owner.AbsoluteSize.Y + 3
		local roomBelow, roomAbove = area.Y - below - 6, top - 9
		local openBelow = roomBelow >= canvas or roomBelow >= roomAbove
		local height = math.min(canvas, math.max(1, if openBelow then roomBelow else roomAbove))
		local y = if openBelow then below else top - height - 3
		menu.CanvasSize = UDim2.fromOffset(0, canvas)
		menu.Size = UDim2.new(0, width, 0, height)
		menu.Position = UDim2.fromOffset(
			math.clamp(left, 6, math.max(6, area.X - width - 6)), math.clamp(y, 6, math.max(6, area.Y - height - 6))
		)
	end

	function container.Destroy(_self: Container)
		if dispose then
			dispose()
		else
			root:Destroy()
		end
	end

	function container.Section(_self: Container, title: string, hintText: string?): Container
		local panel = row("Section", 57)
		paint(context, panel, { BackgroundColor3 = "Panel", BackgroundTransparency = 0.26 })
		ink(context, panel, true)

		local head = textButton(context, panel, "", {
			Name = "Heading",
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 0.62,
			ZIndex = 3,
		})
		gradient(context, head, "Heading", "Panel", 0)
		hatch(context, head, 0.92)
		dashes(context, head, UDim2.new(0, 0, 1, -1))
		diamond(context, head, UDim2.new(0, 16, 0.5, 0), 7, "Purple", 12)
		local hintWidth = if hintText and hintText ~= "" then math.clamp(TextService:GetTextSize(hintText, 10, MONO, Vector2.new(180, 22)).X + 12, 32, 116) else 0
		textLabel(context, head, title, {
			Name = "Title",
			Position = UDim2.fromOffset(29, 0),
			Size = UDim2.new(1, -61 - hintWidth, 1, 0),
			Font = PIXEL,
			TextSize = 16,
			ZIndex = 3,
		})
		if hintWidth > 0 then
			textLabel(context, head, hintText or "", {
				Position = UDim2.new(1, -hintWidth - 32, 0, 0),
				Size = UDim2.new(0, hintWidth, 1, 0),
				TextSize = 10,
				TextColor3 = "Dim",
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 3,
			})
		end
		local arrow = textLabel(context, head, "v", {
			Name = "Fold",
			Position = UDim2.new(1, -22, 0, 0),
			Size = UDim2.fromOffset(16, 34),
			TextSize = 12,
			TextColor3 = "Bright",
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 3,
		})

		local content = frame(panel, "Content", { Position = UDim2.fromOffset(13, 46), Size = UDim2.new(1, -26, 0, 0) })
		dismissWhenHidden(content)
		local store = context.Store
		local foldKey = if store then store.Claim(nil, "Fold: " .. title) else nil
		local folded = if store and foldKey and store.Read(foldKey) == true then true else false
		local height = 0
		local function apply()
			content.Visible = not folded
			panel.Size = UDim2.new(1, 0, 0, if folded then 34 else 57 + height)
			arrow.Text = if folded then ">" else "v"
		end
		watchHeight(content, list(content, 10), function(nextHeight)
			height = nextHeight
			apply()
		end)
		hover(head, function(on)
			paint(context, head, { BackgroundTransparency = if on then 0.55 else 0.62 })
		end)
		head.Activated:Connect(function()
			folded = not folded
			apply()
			if store and foldKey then store.Write(foldKey, folded) end
		end)
		return createContainer(context, content, viewport, panel, nil)
	end

	function container.Row(_self: Container, options: RowOptions): RowHandle
		local weights, total = options.Weights, 0
		assert(#weights > 0, "Vellum: Row needs at least one column")
		for _, weight in ipairs(weights) do
			assert(finite(weight) and weight > 0, "Vellum: Row weights must be positive and finite")
			total += weight
		end
		assert(finite(total), "Vellum: the sum of Row weights must be finite")
		local strip = row("Row", 0)
		local gap = math.floor(bounded(options.Gap, 8, 0, 64))
		local gutterWidth = gap * (#weights - 1)
		local columns: { Container } = {}
		local slots: { Frame } = {}
		local function updateHeight()
			if not strip.Parent then return end
			local height = 0
			for _, slot in ipairs(slots) do
				if slot.Parent == strip and slot.Visible then height = math.max(height, slot.Size.Y.Offset) end
			end
			strip.Size = UDim2.new(1, 0, 0, height)
		end
		local accumulated = 0
		for index, weight in ipairs(weights) do
			local left = accumulated / total
			accumulated += weight
			local right = accumulated / total
			local before = math.round(gutterWidth * left)
			local after = math.round(gutterWidth * right)
			local slot = frame(strip, "Column", {
				Position = UDim2.new(left, (index - 1) * gap - before, 0, 0),
				Size = UDim2.new(right - left, before - after, 0, 0),
			})
			slots[index] = slot
			slot:GetPropertyChangedSignal("Visible"):Connect(updateHeight)
			dismissWhenHidden(slot)
			watchHeight(slot, list(slot, gap), updateHeight)
			columns[index] = createContainer(context, slot, viewport, slot, nil)
		end
		strip.ChildRemoved:Connect(updateHeight)
		dismissWhenHidden(strip)
		return { Instance = strip, Columns = columns, Destroy = function() strip:Destroy() end }
	end

	function container.Grid(_self: Container, options: GridOptions): Container
		local columns = math.floor(bounded(options.Columns, 2, 1, 100))
		local height = math.floor(bounded(options.CellHeight, 36, 1, 1200))
		local minWidth = math.floor(bounded(options.MinCellWidth, 1, 1, 1800))
		local gap = math.floor(bounded(options.Gap, 8, 0, 64))
		local grid = row("Grid", 0)
		local layout: UIGridLayout = make("UIGridLayout", grid, {
			FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
			CellPadding = UDim2.fromOffset(gap, gap),
		})
		local lastWidth = 0
		local function reflow()
			local width = math.max(1, math.floor(grid.AbsoluteSize.X))
			if width == lastWidth then return end
			lastWidth = width
			local count = math.clamp(math.floor((width + gap) / (minWidth + gap)), 1, columns)
			layout.FillDirectionMaxCells = count
			layout.CellSize = UDim2.fromOffset(math.floor((width - gap * (count - 1)) / count), height)
		end
		grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(reflow)
		reflow()
		watchHeight(grid, layout)
		dismissWhenHidden(grid)
		return createContainer(context, grid, viewport, grid, nil)
	end

	function container.Label(_self: Container, text: string, richText: boolean?): LabelHandle
		local label = textLabel(context, host, text, place({
			Name = "Label",
			Size = UDim2.new(1, 0, 0, 17),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextColor3 = "Muted",
			TextSize = if context.Flat then 11 else 13,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.None,
			RichText = richText == true,
		}))
		return {
			Instance = label,
			SetText = function(_, nextText: string)
				if label.Parent then label.Text = nextText end
			end,
			Destroy = function() label:Destroy() end,
		}
	end

	function container.Badge(_self: Container, text: string, tone: Tone?): BadgeHandle
		local color = if tone then toneColor(tone) else "Muted"
		local strip = row("BadgeRow", 22)
		local width = TextService:GetTextSize(text, 11, MONO, Vector2.new(300, 22)).X + 29
		local badge = frame(strip, "Badge", {
			Size = UDim2.fromOffset(width, 22),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.91,
		}, context)
		make("UISizeConstraint", badge, { MaxSize = Vector2.new(220, 22) })
		local tint = ink(context, badge)
		tint(color, 0.5)
		local dot = diamond(context, badge, UDim2.new(0, 11, 0.5, 0), 5, color)
		local label = caption(context, badge, text, UDim2.fromOffset(21, 0), UDim2.new(1, -28, 1, 0), color)
		label.TextSize = 11
		return {
			Instance = strip,
			SetText = function(_, nextText: string)
				if not strip.Parent then return end
				label.Text = nextText
				badge.Size = UDim2.fromOffset(TextService:GetTextSize(nextText, 11, MONO, Vector2.new(300, 22)).X + 29, 22)
			end,
			SetTone = function(_, nextTone: Tone?)
				if not strip.Parent then return end
				local nextColor = if nextTone then toneColor(nextTone) else "Muted"
				tint(nextColor, 0.5)
				paint(context, badge, { BackgroundColor3 = nextColor })
				paint(context, label, { TextColor3 = nextColor })
				paint(context, dot, { BackgroundColor3 = nextColor })
			end,
			Destroy = function() strip:Destroy() end,
		}
	end

	function container.Separator(_self: Container): Handle
		local divider = row("Separator", 5)
		dashes(context, divider, UDim2.fromOffset(0, 2))
		return handle(divider)
	end

	function container.Custom(_self: Container, height: number): Frame
		assert(finite(height) and height > 0, "Vellum: custom row height must be positive and finite")
		return row("Custom", height)
	end

	function container.Button(_self: Container, options: ButtonOptions): ButtonHandle
		local primary = options.Variant == "Primary"
		local ghost = options.Variant == "Ghost"
		local description = options.Description
		local height = if description and description ~= "" then 38 elseif context.Flat then 34 elseif primary then 38 else 36
		local button = textButton(context, host, options.Text, place({
			Name = "Button", Size = UDim2.new(1, 0, 0, height), RichText = options.RichText == true,
		}))
		local title: TextLabel? = nil
		local detail: TextLabel? = nil
		if description and description ~= "" then
			button.Text = ""
			title = textLabel(context, button, options.Text, {
				Name = "Title", Position = UDim2.fromOffset(8, 2), Size = UDim2.new(1, -16, 0.5, -2),
				Font = button.Font, TextSize = 12, RichText = options.RichText == true, ZIndex = 2,
			})
			detail = textLabel(context, button, description, {
				Name = "Description", Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.new(1, -16, 0.5, -2),
				Font = MONO, TextSize = 10, ZIndex = 2,
			})
		end
		hint(button, options.Hint)
		local texture = if primary and not context.Flat then hatch(context, button, 0.9) else nil
		local tint = ink(context, button, false, ghost)
		local disabled, selected = options.Disabled == true, options.Selected == true
		local focused = false

		local function render(immediate: boolean)
			local highlighted = focused and not disabled
			local filled = primary or selected
			local accented = filled and not disabled
			local fill = if filled and (accented or not context.Flat) then (if highlighted then "PrimaryHover" else "Primary")
				elseif highlighted then "Hover" elseif context.Flat then "Panel" else "Muted"
			local transparency = if context.Flat then (if ghost and not accented and not highlighted then 1 elseif disabled then 0.35 else 0)
				elseif disabled then 0.93 elseif filled then 0.05 elseif highlighted then 0.65 elseif ghost then 1 else 0.95
			local textRole = if accented and context.Flat then "OnAccent" elseif ghost and not filled and not highlighted then "Muted" else "Text"
			local textAlpha = if disabled then 0.56 else 0
			if title then title.TextTransparency = textAlpha else button.TextTransparency = textAlpha end
			paint(context, title or button, { TextColor3 = textRole })
			if detail then
				detail.TextTransparency = if disabled then 0.56 elseif accented and context.Flat then 0.16 else 0
				paint(context, detail, { TextColor3 = if accented and context.Flat then textRole else "Muted" })
			end
			tint(if highlighted or filled then "Bright" else "Ink", if context.Flat then (if highlighted then 0.32 else 1)
				elseif disabled then 0.81 elseif highlighted or filled then 0.23 else 0.52)
			if texture then texture.Visible = not disabled end
			paint(context, button, { BackgroundColor3 = fill, BackgroundTransparency = transparency }, not immediate)
		end

		local function setDisabled(nextDisabled: boolean, immediate: boolean)
			disabled = nextDisabled
			button.Active, button.Selectable, button.Interactable = not disabled, not disabled, not disabled
			if disabled and GuiService.SelectedObject == button then GuiService.SelectedObject = nil end
			render(immediate)
		end
		setDisabled(disabled, true)
		hover(button, function(on)
			focused = on
			render(false)
		end)
		button.Activated:Connect(function()
			if not disabled and options.Callback then options.Callback() end
		end)
		return {
			Instance = button,
			SetDisabled = function(_, nextDisabled)
				if button.Parent and disabled ~= nextDisabled then setDisabled(nextDisabled, false) end
			end,
			SetSelected = function(_, nextSelected)
				if not button.Parent or selected == nextSelected then return end
				selected = nextSelected
				render(false)
			end,
			SetText = function(_, nextText)
				if not button.Parent then return end
				if title then title.Text = nextText else button.Text = nextText end
			end,
			Destroy = function()
				button:Destroy()
			end,
		}
	end

	function container.Toggle(_self: Container, options: ToggleOptions): ValueHandle<boolean>
		local control = textButton(context, host, "", place({ Name = if options.Checkbox then "Checkbox" else "Toggle", Size = UDim2.new(1, 0, 0, 36) }))
		local checkbox = options.Checkbox == true
		local trackWidth = if checkbox then 18 else 42
		local trackSize = if checkbox then 18 else 22
		local track = frame(control, "Track", {
			Position = UDim2.new(0, 1, 0.5, -trackSize / 2),
			Size = UDim2.fromOffset(trackWidth, trackSize),
			BackgroundTransparency = 0.14,
		}, context)
		hatch(context, track, 0.85)
		local tint = ink(context, track)
		local thumb = if checkbox then nil else frame(track, "Thumb", {
			Position = UDim2.fromOffset(3, 3),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 0,
			ZIndex = 2,
		})
		local check = if not checkbox then nil else textLabel(context, track, "\u{2713}", {
			Size = FULL,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 2,
		})
		local title = caption(context, control, options.Text, UDim2.fromOffset(trackWidth + 12, 0), UDim2.new(1, -trackWidth - 14, 1, 0))
		hint(control, options.Hint)
		local store = context.Store
		local saveKey = if store then store.Claim(options.Id, options.Text) else nil
		local saved = if store and saveKey then store.Read(saveKey) else nil
		local fallback = options.Default == true
		local value = if type(saved) == "boolean" then saved else fallback
		local focused = false

		local function updateOutline()
			tint(if value or focused then "Bright" else "Ink", if focused then 0.08 elseif value then 0.24 else 0.49)
			paint(context, title, { TextColor3 = if value or focused then "Text" else "Muted" })
		end
		local function render(immediate: boolean)
			updateOutline()
			paint(context, track, { BackgroundColor3 = if value then "Checked" else "Inset" }, not immediate)
			if check then check.Visible = value end
			if thumb then
				local position = UDim2.fromOffset(if value then 23 else 3, 3)
				paint(context, thumb, { BackgroundColor3 = if value then "Text" else "Muted" }, not immediate)
				if immediate then
					thumb.Position = position
				else
					animate(context, thumb, { Position = position }, TweenInfo.new(0.19, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
				end
			end
		end
		local function set(nextValue: boolean, silent: boolean?)
			if value == nextValue then return end
			value = nextValue
			render(false)
			if silent then return end
			if store and saveKey then store.Write(saveKey, value) end
			if options.Callback then options.Callback(value) end
		end
		hover(control, function(on)
			focused = on
			updateOutline()
		end)
		render(true)
		if value ~= fallback then notifyRestored(control, options.Callback, value) end
		control.Activated:Connect(function() set(not value) end)
		return valueHandle(control, function() return value end, set)
	end

	function container.Slider(_self: Container, options: SliderOptions): ValueHandle<number>
		local min, max, step = options.Min or 0, options.Max or 100, options.Step or 1
		local range = max - min
		assert(finite(min) and finite(max) and finite(range) and range > 0, "Vellum: Slider Max must be greater than Min")
		assert(finite(step) and step > 0 and finite(range / step), "Vellum: Slider Step must be positive and finite")
		local function snap(number: number): number
			local clamped = bounded(number, min, min, max)
			local stepped = math.clamp(min + math.round((clamped - min) / step) * step, min, max)
			return if max - clamped < math.abs(stepped - clamped) then max else stepped
		end

		local variant = options.Variant
		local trackHeight = if variant == "Hairline" then 3 elseif variant == "Chunky" then 12 else 7
		local thumbSize = if variant == "Hairline" then 11 elseif variant == "Chunky" then 21 else 16
		local thumbRotation = if variant == "Chunky" then 45 else -7
		local holder = row("Slider", 48)
		fieldLabel(context, holder, options.Text)
		local readout = fieldLabel(context, holder, "", true)
		local hit = textButton(context, holder, "", { Name = "Slide", Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 31) })
		local inset = math.ceil(thumbSize * 0.73)
		local track = frame(hit, "Track", {
			Position = UDim2.new(0, inset, 0.5, -trackHeight / 2),
			Size = UDim2.new(1, -inset * 2, 0, trackHeight),
			BackgroundColor3 = "Inset",
			BackgroundTransparency = 0.1,
		}, context)
		local fill = frame(track, "Fill", { Size = UDim2.fromScale(0, 1), BackgroundTransparency = 0 })
		gradient(context, fill, "Violet", "Purple", 0)
		local tint = ink(context, track)
		local shade = diamond(context, track, UDim2.fromScale(0, 0.5), thumbSize, "Shadow", thumbRotation)
		shade.BackgroundTransparency = 0.37
		shade.ZIndex = 7
		local thumb = diamond(context, track, UDim2.fromScale(0, 0.5), thumbSize, "Bright", thumbRotation)
		thumb.ZIndex = 8
		make("UIStroke", thumb, { Thickness = 1, Color = "Text", Transparency = 0.34 }, context)
		local store = context.Store
		local saveKey = if store then store.Claim(options.Id, options.Text) else nil
		local saved = if store and saveKey then store.Read(saveKey) else nil
		local fallback = snap(options.Default or min)
		local value = if type(saved) == "number" and finite(saved) then snap(saved) else fallback
		hint(hit, options.Hint)

		local function render()
			local ratio = (value - min) / range
			fill.Size = UDim2.fromScale(ratio, 1)
			thumb.Position = UDim2.fromScale(ratio, 0.5)
			shade.Position = UDim2.new(ratio, 2, 0.5, 2)
			readout.Text = string.format("%.8g", value) .. (options.Unit or "")
		end
		local function set(nextValue: number, silent: boolean?)
			local nextStep = snap(nextValue)
			if nextStep == value then return end
			value = nextStep
			render()
			if silent then return end
			if store and saveKey then store.Write(saveKey, value) end
			if options.Callback then options.Callback(value) end
		end
		local function fromPointer(position: Vector2)
			local width = track.AbsoluteSize.X
			if width > 0 then
				set(min + math.clamp((position.X - track.AbsolutePosition.X) / width, 0, 1) * range)
			end
		end
		render()
		if value ~= fallback then notifyRestored(holder, options.Callback, value) end
		hover(hit, function(on)
			tint(if on then "Bright" else "Ink", if on then 0.2 else 0.5)
		end)
		hit.InputBegan:Connect(function(input)
			if context.BeginGesture(holder, input, fromPointer, viewport) then
				fromPointer(Vector2.new(input.Position.X, input.Position.Y))
			end
		end)
		context.Adjust[hit] = function(direction)
			if direction < 0 and value == max then
				-- The upper endpoint may not lie on the configured step grid.
				set(min + math.max(0, math.ceil(range / step - 1e-10) - 1) * step)
			else
				set(value + direction * step)
			end
		end
		hit.Destroying:Once(function() context.Adjust[hit] = nil end)
		return valueHandle(holder, function() return value end, set)
	end

	function container.Input(_self: Container, options: InputOptions): ValueHandle<string>
		local multiline = options.Multiline == true
		local height = if multiline then 68 elseif context.Flat then 34 else 36
		local label = options.Text
		local labelHeight = if label and label ~= "" then 21 else 0
		local holder = row("Input", height + labelHeight)
		if label and label ~= "" then
			local name = fieldLabel(context, holder, label)
			name.Size = UDim2.new(1, 0, 0, 17)
		end
		local shell = frame(holder, "Field", {
			Position = UDim2.fromOffset(0, labelHeight),
			Size = UDim2.new(1, 0, 0, height),
			BackgroundColor3 = "Inset",
			BackgroundTransparency = if context.Flat then 0 else 0.25,
		}, context)
		local tint = ink(context, shell)
		local idleAlpha = if context.Flat then 1 else 0.5
		tint("Ink", idleAlpha)
		local store = context.Store
		local saveKey = if store then store.Claim(options.Id, options.Text or options.Placeholder) else nil
		local saved = if store and saveKey then store.Read(saveKey) else nil
		local fallback = options.Default or ""
		local value = if type(saved) == "string" then saved else fallback
		local box: TextBox = make("TextBox", shell, {
			Name = "Editor",
			Position = UDim2.fromOffset(10, if multiline then 8 else 0),
			Size = UDim2.new(1, -20, 1, if multiline then -16 else 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Font = MONO,
			TextSize = 13,
			TextColor3 = "Text",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = if multiline then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
			MultiLine = multiline,
			TextWrapped = multiline,
			ClearTextOnFocus = false,
			PlaceholderText = options.Placeholder or "",
			PlaceholderColor3 = "Dim",
			Text = value,
			ZIndex = 2,
		}, context)
		hint(box, options.Hint)
		local function commit(nextValue: string, silent: boolean?)
			if value == nextValue then return end
			value = nextValue
			if silent then return end
			if store and saveKey then store.Write(saveKey, value) end
			if options.Callback then options.Callback(value) end
		end
		box.Focused:Connect(function()
			tint("Bright", 0.13)
			paint(context, shell, { BackgroundColor3 = "Focus" }, true)
		end)
		box.FocusLost:Connect(function(enterPressed)
			tint("Ink", idleAlpha)
			paint(context, shell, { BackgroundColor3 = "Inset" }, true)
			local submitted = box.Text
			commit(submitted)
			if enterPressed and options.OnSubmit and box.Parent then options.OnSubmit(submitted) end
		end)
		context.Flushers[holder] = function()
			if box.Parent then commit(box.Text) end
		end
		holder.Destroying:Once(function() context.Flushers[holder] = nil end)
		if value ~= fallback then notifyRestored(holder, options.Callback, value) end
		return valueHandle(holder, function() return box.Text end, function(nextValue, silent)
			box.Text = nextValue
			commit(box.Text, silent)
		end)
	end

	function container.Dropdown(_self: Container, options: DropdownOptions): DropdownHandle
		local order: { string } = table.clone(options.Options)
		local available: { [string]: boolean } = {}
		local function load(source: { string })
			table.clear(available)
			for _, option in ipairs(source) do
				assert(type(option) == "string" and not available[option], "Vellum: Dropdown options must be unique strings")
				available[option] = true
			end
		end
		load(order)
		assert(options.Default == nil or available[options.Default], "Vellum: Dropdown Default must be in Options")
		local store = context.Store
		local saveKey = if store then store.Claim(options.Id, options.Text) else nil
		local savedValue = if store and saveKey then store.Read(saveKey) else nil
		local fallback = options.Default

		local holder = row("Dropdown", 57)
		local name = fieldLabel(context, holder, options.Text)
		name.Size = UDim2.new(1, 0, 0, 17)
		local opener = textButton(context, holder, "", {
			Name = "Select",
			Position = UDim2.fromOffset(0, 21),
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = "Inset",
			BackgroundTransparency = 0.25,
		})
		local tint = ink(context, opener)
		local title = caption(context, opener, "", UDim2.fromOffset(10, 0), UDim2.new(1, -42, 1, 0))
		local arrow = textLabel(context, opener, "v", {
			Position = UDim2.new(1, -30, 0, 0), Size = UDim2.new(0, 23, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = "Bright", ZIndex = 2,
		})
		hint(opener, options.Hint)
		local menu, shield = floatingMenu()
		local entries: { [string]: TextButton } = {}
		local value: string? = if type(savedValue) == "string" and available[savedValue] then savedValue else fallback
		local open, focused = false, false

		local function updateOutline()
			tint(if open or focused then "Bright" else "Ink", if open or focused then 0.15 else 0.5)
		end
		local function render()
			title.Text = value or options.Placeholder or "Select..."
			paint(context, title, { TextColor3 = if value then "Text" else "Dim" })
			for option, button in pairs(entries) do
				paint(context, button, {
					BackgroundColor3 = "Primary",
					BackgroundTransparency = if option == value then 0.25 else 1,
					TextColor3 = if option == value then "Bright" else "Text",
				})
			end
		end
		local function setOpen(nextOpen: boolean)
			open = nextOpen and #order > 0
			shield.Visible = open
			menu.Visible = open
			arrow.Text = if open then "^" else "v"
			if open then
				dismissPopovers(context, menu)
				placeOverlay(menu, opener, #order * 34 + 8)
			end
			updateOutline()
		end
		local function set(nextValue: string?, silent: boolean?)
			assert(nextValue == nil or available[nextValue], "Vellum: value is not a Dropdown option")
			if value == nextValue then return end
			value = nextValue
			render()
			if silent then return end
			if store and saveKey then store.Write(saveKey, value) end
			if options.Callback then options.Callback(value) end
		end
		local function populate()
			for _, entry in pairs(entries) do entry:Destroy() end
			table.clear(entries)
			for index, option in ipairs(order) do
				local button = textButton(context, menu, option, {
					Name = "Option",
					Position = UDim2.fromOffset(4, 4 + (index - 1) * 34),
					Size = UDim2.new(1, -12, 0, 33),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 46,
				})
				make("UIPadding", button, { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
				entries[option] = button
				hover(button, function(on)
					paint(context, button, { BackgroundTransparency = if option == value then 0.25 elseif on then 0.62 else 1 })
				end)
				button.Activated:Connect(function()
					if GuiService.SelectedObject == button then GuiService.SelectedObject = opener end
					setOpen(false)
					set(option)
				end)
			end
			render()
		end
		local function setOptions(list: { string }, fallback: string?)
			load(list)
			order = table.clone(list)
			if fallback ~= nil then
				assert(available[fallback], "Vellum: Dropdown Default must be in Options")
				value = fallback
			elseif value ~= nil and not available[value] then
				value = nil
			end
			populate()
			opener.Active, opener.Selectable = #order > 0, #order > 0
			setOpen(open)
		end
		populate()
		opener.Active, opener.Selectable = #order > 0, #order > 0
		hover(opener, function(on)
			focused = on
			updateOutline()
		end)
		opener.Activated:Connect(function() setOpen(not open) end)
		shield.InputBegan:Connect(function(input)
			if open and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				setOpen(false)
			end
		end)
		context.Popovers[menu] = function()
			if open then setOpen(false) end
		end
		local scrollStop = viewport:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if open then setOpen(false) end
		end)
		holder.Destroying:Once(function()
			scrollStop:Disconnect()
			context.Popovers[menu] = nil
			shield:Destroy()
			menu:Destroy()
		end)
		if value ~= fallback then notifyRestored(holder, options.Callback, value) end
		return {
			Instance = holder,
			Get = function() return value end,
			Set = function(_, nextValue, silent)
				if holder.Parent then set(nextValue, silent) end
			end,
			SetOptions = function(_, list, fallback)
				if holder.Parent then setOptions(list, fallback) end
			end,
			Destroy = function() holder:Destroy() end,
		}
	end

	function container.MultiDropdown(_self: Container, options: MultiDropdownOptions): MultiDropdownHandle
		local order: { string } = table.clone(options.Options)
		local available: { [string]: boolean } = {}
		local selected: { [string]: boolean } = {}
		local entries: { [string]: TextButton } = {}
		local marks: { [string]: TextLabel } = {}
		local function load(source: { string })
			table.clear(available)
			for _, option in ipairs(source) do
				assert(type(option) == "string" and not available[option], "Vellum: Dropdown options must be unique strings")
				available[option] = true
			end
		end
		load(order)
		local function pick(list: { string }?)
			table.clear(selected)
			if list then
				for _, option in ipairs(list) do
					assert(available[option], "Vellum: value is not a Dropdown option")
					selected[option] = true
				end
			end
		end
		local store = context.Store
		local saveKey = if store then store.Claim(options.Id, options.Text) else nil
		local savedValue = stringList(if store and saveKey then store.Read(saveKey) else nil)
		local fallback = options.Default or {}
		if savedValue then
			local allowed: { string } = {}
			for _, option in ipairs(savedValue) do
				if available[option] then table.insert(allowed, option) end
			end
			pick(allowed)
		else
			pick(options.Default)
		end
		local function read(): { string }
			local picked = {}
			for _, option in ipairs(order) do
				if selected[option] then table.insert(picked, option) end
			end
			return picked
		end

		local holder = row("Dropdown", 57)
		local name = fieldLabel(context, holder, options.Text)
		name.Size = UDim2.new(1, 0, 0, 17)
		local opener = textButton(context, holder, "", {
			Name = "Select",
			Position = UDim2.fromOffset(0, 21),
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = "Inset",
			BackgroundTransparency = 0.25,
		})
		local tint = ink(context, opener)
		local title = caption(context, opener, "", UDim2.fromOffset(10, 0), UDim2.new(1, -42, 1, 0))
		local arrow = textLabel(context, opener, "v", {
			Position = UDim2.new(1, -30, 0, 0), Size = UDim2.new(0, 23, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = "Bright", ZIndex = 2,
		})
		hint(opener, options.Hint)
		local menu, shield = floatingMenu()
		local open, focused = false, false

		local function updateOutline()
			tint(if open or focused then "Bright" else "Ink", if open or focused then 0.15 else 0.5)
		end
		local function render()
			local picked = read()
			title.Text = if #picked == 0 then (options.Placeholder or "Select...") else table.concat(picked, ", ")
			paint(context, title, { TextColor3 = if #picked == 0 then "Dim" else "Text" })
			for option, button in pairs(entries) do
				local on = selected[option] == true
				paint(context, button, {
					BackgroundColor3 = "Primary",
					BackgroundTransparency = if on then 0.25 else 1,
					TextColor3 = if on then "Bright" else "Text",
				})
				local mark = marks[option]
				if mark then mark.Visible = on end
			end
		end
		local function setOpen(nextOpen: boolean)
			open = nextOpen and #order > 0
			shield.Visible = open
			menu.Visible = open
			arrow.Text = if open then "^" else "v"
			if open then
				dismissPopovers(context, menu)
				placeOverlay(menu, opener, #order * 34 + 8)
			end
			updateOutline()
		end
		local function set(list: { string }, silent: boolean?)
			pick(list)
			render()
			if silent then return end
			if store and saveKey then store.Write(saveKey, read()) end
			if options.Callback then options.Callback(read()) end
		end
		local function populate()
			for _, entry in pairs(entries) do entry:Destroy() end
			table.clear(entries)
			table.clear(marks)
			for index, option in ipairs(order) do
				local button = textButton(context, menu, option, {
					Name = "Option",
					Position = UDim2.fromOffset(4, 4 + (index - 1) * 34),
					Size = UDim2.new(1, -12, 0, 33),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 46,
				})
				make("UIPadding", button, { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 8) })
				local mark = textLabel(context, button, "\u{2713}", {
					Name = "Check", Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(14, 33),
					TextSize = 13, TextColor3 = "Bright", ZIndex = 47, Visible = false,
				})
				entries[option] = button
				marks[option] = mark
				hover(button, function(on)
					paint(context, button, { BackgroundTransparency = if selected[option] then 0.25 elseif on then 0.62 else 1 })
				end)
				button.Activated:Connect(function()
					if selected[option] then
						selected[option] = nil
					else
						selected[option] = true
					end
					render()
					if store and saveKey then store.Write(saveKey, read()) end
					if options.Callback then options.Callback(read()) end
				end)
			end
			render()
		end
		local function setOptions(list: { string }, fallback: { string }?)
			load(list)
			order = table.clone(list)
			for option in pairs(selected) do
				if not available[option] then selected[option] = nil end
			end
			if fallback then pick(fallback) end
			populate()
			opener.Active, opener.Selectable = #order > 0, #order > 0
			setOpen(open)
		end
		populate()
		opener.Active, opener.Selectable = #order > 0, #order > 0
		hover(opener, function(on)
			focused = on
			updateOutline()
		end)
		opener.Activated:Connect(function() setOpen(not open) end)
		shield.InputBegan:Connect(function(input)
			if open and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				setOpen(false)
			end
		end)
		context.Popovers[menu] = function()
			if open then setOpen(false) end
		end
		local scrollStop = viewport:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if open then setOpen(false) end
		end)
		holder.Destroying:Once(function()
			scrollStop:Disconnect()
			context.Popovers[menu] = nil
			shield:Destroy()
			menu:Destroy()
		end)
		if savedValue and not sameList(read(), fallback) then notifyRestored(holder, options.Callback, read()) end
		return {
			Instance = holder,
			Get = function() return read() end,
			Set = function(_, list, silent)
				if holder.Parent then set(list, silent) end
			end,
			SetOptions = function(_, list, fallback)
				if holder.Parent then setOptions(list, fallback) end
			end,
			Destroy = function() holder:Destroy() end,
		}
	end

	function container.Keybind(_self: Container, options: KeybindOptions): ValueHandle<Keybind>
		local holder = row("Keybind", 36)
		local label = caption(context, holder, options.Text, UDim2.fromOffset(0, 0), UDim2.new(1, -134, 1, 0))
		local button = textButton(context, holder, "", {
			Name = "Bind",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(124, 29),
			BackgroundColor3 = "Inset",
			BackgroundTransparency = 0.25,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 2,
		})
		local tint = ink(context, button)
		local store = context.Store
		local saveKey = if store then store.Claim(options.Id, options.Text) else nil
		local saved = decodeBind(if store and saveKey then store.Read(saveKey) else nil)
		local fallback = options.Default or {}
		local value: Keybind = saved or fallback
		local capturing, focused = false, false
		local function describe(): string
			local key = value.Key
			if key ~= nil then return key.Name end
			local kind = value.Button
			if kind == Enum.UserInputType.MouseButton1 then return "Mouse 1" end
			if kind == Enum.UserInputType.MouseButton2 then return "Mouse 2" end
			if kind == Enum.UserInputType.MouseButton3 then return "Mouse 3" end
			return "Unbound"
		end
		local function render()
			button.Text = if capturing then "..." else describe()
			button.TextSize = if capturing then 15 else 12
			tint(if capturing or focused then "Bright" else "Ink", if capturing then 0.05 elseif focused then 0.2 else 0.5)
			paint(context, label, { TextColor3 = if capturing or focused then "Text" else "Muted" })
		end
		local function apply(nextValue: Keybind, silent: boolean?)
			local same = value.Key == nextValue.Key and value.Button == nextValue.Button
			value = { Key = nextValue.Key, Button = nextValue.Button }
			render()
			if same or silent then return end
			if store and saveKey then store.Write(saveKey, bindRecord(value)) end
			if options.Callback then options.Callback(value) end
		end
		local captureConnection = UserInputService.InputBegan:Connect(function(input: InputObject)
			if not capturing or not holder.Parent then return end
			local kind = input.UserInputType
			if kind ~= Enum.UserInputType.Keyboard and kind ~= Enum.UserInputType.MouseButton1
				and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.MouseButton3 then
				return
			end
			capturing = false
			if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
				apply({}, false)
			elseif kind == Enum.UserInputType.Keyboard then
				apply({ Key = input.KeyCode, Button = Enum.UserInputType.Keyboard }, false)
			else
				apply({ Key = nil, Button = kind }, false)
			end
		end)
		context.Flushers[holder] = function()
			if capturing then capturing = false; render() end
		end
		hover(button, function(on)
			focused = on
			render()
		end)
		button.Activated:Connect(function()
			capturing = not capturing
			render()
		end)
		hint(button, options.Hint)
		render()
		if saved ~= nil then notifyRestored(holder, options.Callback, value) end
		holder.Destroying:Once(function()
			captureConnection:Disconnect()
			context.Flushers[holder] = nil
		end)
		return valueHandle(holder, function() return value end, function(nextValue, silent) apply(nextValue, silent) end)
	end

	function container.Progress(_self: Container, options: ProgressOptions): ValueHandle<number>
		local holder = row("Progress", 34)
		fieldLabel(context, holder, options.Text)
		local readout = fieldLabel(context, holder, "", true)
		local track = frame(holder, "Track", {
			Position = UDim2.fromOffset(0, 23),
			Size = UDim2.new(1, 0, 0, 9),
			BackgroundColor3 = "Inset",
			BackgroundTransparency = 0.18,
		}, context)
		local fill = frame(track, "Fill", { Size = UDim2.fromScale(0, 1), BackgroundTransparency = 0 })
		gradient(context, fill, "Violet", "Purple", 0)
		hatch(context, fill, 0.86)
		ink(context, track)
		local store = context.Store
		local saveKey = if store then store.Claim(options.Id, options.Text) else nil
		local saved = if store and saveKey then store.Read(saveKey) else nil
		local fallback = bounded(options.Default, 0, 0, 100)
		local value = if type(saved) == "number" and finite(saved) then bounded(saved, fallback, 0, 100) else fallback
		local function render()
			readout.Text = string.format("%.0f%%", value)
		end
		render()
		fill.Size = UDim2.fromScale(value / 100, 1)
		return valueHandle(holder, function() return value end, function(nextValue, silent)
			local next = bounded(nextValue, value, 0, 100)
			if next == value then return end
			value = next
			render()
			if store and saveKey then store.Write(saveKey, value) end
			if silent then
				local previous = context.Tweens[fill]
				if previous then
					context.Tweens[fill] = nil
					previous:Cancel()
					previous:Destroy()
				end
				fill.Size = UDim2.fromScale(value / 100, 1)
			else
				animate(context, fill, { Size = UDim2.fromScale(value / 100, 1) }, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			end
		end)
	end

	return container
end

type Gesture = {
	Owner: GuiObject,
	Input: InputObject,
	Update: PointerUpdate,
	Finish: PointerUpdate?,
	Scroller: ScrollingFrame?,
	WasScrolling: boolean,
}

local function trackPointer(root: Frame, connections: { RBXScriptConnection }, canBegin: (GuiObject) -> boolean): (BeginGesture, () -> (), () -> GuiObject?)
	local gesture: Gesture? = nil
	local function stop()
		local current = gesture
		gesture = nil
		if current and current.Scroller and current.Scroller.Parent then current.Scroller.ScrollingEnabled = current.WasScrolling end
	end
	local function begin(owner: GuiObject, input: InputObject, update: PointerUpdate, viewport: ScrollingFrame?, finish: PointerUpdate?): boolean
		local kind = input.UserInputType
		if gesture or not canBegin(owner) or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return false end
		local scroller = if kind == Enum.UserInputType.Touch then viewport else nil
		gesture = { Owner = owner, Input = input, Update = update, Finish = finish, Scroller = scroller, WasScrolling = if scroller then scroller.ScrollingEnabled else false }
		if scroller then scroller.ScrollingEnabled = false end
		return true
	end
	table.insert(connections, UserInputService.InputChanged:Connect(function(input: InputObject)
		local current = gesture
		if not current then return end
		if not current.Owner:IsDescendantOf(root) then stop(); return end
		if input == current.Input or (current.Input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			current.Update(Vector2.new(input.Position.X, input.Position.Y))
		end
	end))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input: InputObject)
		local current = gesture
		if current and (input == current.Input or (current.Input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			stop()
			if current.Finish and input.UserInputState == Enum.UserInputState.End and current.Owner:IsDescendantOf(root) then
				current.Finish(Vector2.new(input.Position.X, input.Position.Y))
			end
		end
	end))
	table.insert(connections, UserInputService.WindowFocusReleased:Connect(stop))
	return begin, stop, function() return if gesture then gesture.Owner else nil end
end

type TabEntry = {
	Name: string,
	Button: TextButton,
	Page: ScrollingFrame,
	Highlight: (boolean) -> (),
}

local function landscape(context: Context, parent: Frame)
	local layer = frame(parent, "PixelHills", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -26),
		Size = UDim2.new(1, 0, 0, 64), ClipsDescendants = true,
	})
	watchTheme(context, layer, function() layer.Visible = context.Theme.Decorations end)
	local far = { 22, 25, 21, 18, 15, 17, 20, 24, 21, 23, 27, 24 }
	local near = { 11, 8, 10, 7, 9, 12, 13, 11, 8, 10, 15, 12 }
	for index, height in ipairs(far) do
		local left = (index - 1) / #far
		frame(layer, "Far", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(left, 1),
			Size = UDim2.new(1 / #far, 1, 0, height),
			BackgroundColor3 = "Far", BackgroundTransparency = 0.3,
		}, context)
		frame(layer, "Near", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(left, 1),
			Size = UDim2.new(1 / #near, 1, 0, near[index]), ZIndex = 2,
			BackgroundColor3 = "Near", BackgroundTransparency = 0.1,
		}, context)
	end
	local stars: { Frame } = {}
	local stride = 95
	local function drawStars()
		local count = math.floor((layer.AbsoluteSize.X - 2) / stride + 0.5)
		for index = 1, count do
			local star = stars[index] or frame(layer, "Star", {
				Position = UDim2.fromOffset((index - 0.5) * stride, 9 + (index * 14) % 20), Size = UDim2.fromOffset(2, 2),
				BackgroundColor3 = "Ink", BackgroundTransparency = 0.62,
			}, context)
			stars[index] = star
			star.Visible = true
		end
		hideUnused(stars, count)
	end
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(drawStars)
	drawStars()
end

local function windowPaper(context: Context, parent: Frame, showLandscape: boolean): Frame
	local flat = context.Flat
	if not flat then
		frame(parent, "Shadow", {
			Position = UDim2.fromOffset(4, 5), Size = FULL,
			BackgroundColor3 = "Shadow", BackgroundTransparency = 0.33,
		}, context)
	end
	local paper = frame(parent, "Paper", { Size = FULL, BackgroundTransparency = if flat then 0 else 0.16, Active = true, ZIndex = 2 }, context)
	gradient(context, paper, if flat then "Night" else "Panel", "Night", 90)
	if showLandscape and not flat then landscape(context, paper) end
	ink(context, paper, true, false, 12)("Ink", if flat then 0 else 0.4)
	return paper
end

local function styleHeader(context: Context, header: Frame)
	if context.Flat then return end
	gradient(context, header, "Header", "Panel", 0)
	hatch(context, header, 0.92)
	dashes(context, header, UDim2.new(0, 0, 1, -1))
end

local function tabHighlight(context: Context, button: TextButton): (boolean) -> ()
	local texture = hatch(context, button, 0.89)
	local tint = ink(context, button)
	local selected, focused = false, false
	local function render()
		texture.Visible = selected
		paint(context, button, {
			TextColor3 = if selected and context.Flat then "OnAccent" elseif selected or focused then "Text" else "Muted",
			BackgroundColor3 = if selected then "Primary" else "Hover",
			BackgroundTransparency = if selected then 0.06 elseif focused then 0.7 else 1,
		})
		tint(if focused then "Bright" else "Strong", if focused then 0.13 elseif selected then 0.36 else 1)
	end
	hover(button, function(on) focused = on; render() end)
	render()
	return function(on) selected = on; render() end
end

local PALETTE_PRESETS: { [string]: { [string]: string } } = {
	Graphite = {
		Background = "141b23", Panel = "2c3a46", Inset = "202b35", Text = "dbe7ec", MutedText = "9eb1bc",
		Border = "607986", Accent = "46c1a9", AccentLight = "98e7d9", Success = "a0e7b6", Warning = "f1d188",
	},
	Forest = {
		Background = "101c19", Panel = "233830", Inset = "14251f", Text = "e5f2e9", MutedText = "adc7b6",
		Border = "689580", Accent = "5daf82", AccentLight = "b3f6d8", Success = "c2e698", Warning = "efd18f",
	},
	Copper = {
		Background = "211611", Panel = "39281f", Inset = "2a1b15", Text = "fff1e4", MutedText = "d1b8a7",
		Border = "a7795e", Accent = "cb7855", AccentLight = "ffbd95", Success = "bdd7a4", Warning = "ffd17a",
	},
	Obsidian = {
		Background = "121118", Panel = "252233", Inset = "191724", Text = "ebe8f5", MutedText = "aba4c4",
		Border = "685f8a", Accent = "8e6cef", AccentLight = "c3b0ff", Success = "9ce5b8", Warning = "f2cf85",
	},
	Crimson = {
		Background = "211115", Panel = "3b2027", Inset = "2b161b", Text = "ffecee", MutedText = "d4afb5",
		Border = "a66673", Accent = "d9536f", AccentLight = "ff9eb2", Success = "a9dfad", Warning = "f7cc7f",
	},
	Amber = {
		Background = "211a0f", Panel = "3b2f1c", Inset = "2b2113", Text = "fff5e0", MutedText = "d4c29e",
		Border = "a38754", Accent = "e09f3e", AccentLight = "ffd180", Success = "b2df9a", Warning = "ffe07d",
	},
	Cobalt = {
		Background = "101724", Panel = "1f2d45", Inset = "151f32", Text = "e6efff", MutedText = "a4b8db",
		Border = "5b78a8", Accent = "4c8bf5", AccentLight = "9ec2ff", Success = "9ae3c0", Warning = "f2d084",
	},
	Rosewood = {
		Background = "211319", Panel = "3a222d", Inset = "2b1821", Text = "fff0f5", MutedText = "d1b0be",
		Border = "9e6b82", Accent = "cf6b98", AccentLight = "ffb0d4", Success = "aee3b5", Warning = "f5cf87",
	},
	Moss = {
		Background = "171c12", Panel = "2b3422", Inset = "1e2517", Text = "eff5e6", MutedText = "b8c7a7",
		Border = "738c5b", Accent = "8ab858", AccentLight = "c5eb9b", Success = "a3e39d", Warning = "ebd488",
	},
	Lagoon = {
		Background = "0f1c20", Panel = "1e353d", Inset = "14252b", Text = "e3f5f8", MutedText = "a2c5cc",
		Border = "558a96", Accent = "38b6c9", AccentLight = "92e5f2", Success = "9be6be", Warning = "f0d386",
	},
	Plum = {
		Background = "1c1121", Panel = "321f3b", Inset = "24162b", Text = "f7ebff", MutedText = "c4acd1",
		Border = "8a5e9e", Accent = "b55cd6", AccentLight = "e4a6ff", Success = "a6e3b9", Warning = "f2ce85",
	},
	Sandstone = {
		Background = "211b15", Panel = "382f25", Inset = "29221a", Text = "faf3ea", MutedText = "cfc2b2",
		Border = "9c8872", Accent = "c79a63", AccentLight = "f2cb9b", Success = "b4de9e", Warning = "f5d27d",
	},
	Slate = {
		Background = "15181e", Panel = "282e3a", Inset = "1c2029", Text = "eaedf2", MutedText = "a6b0c2",
		Border = "637087", Accent = "6d8fd1", AccentLight = "adc5f5", Success = "9ee0ba", Warning = "f0cf86",
	},
	Marigold = {
		Background = "21150e", Panel = "3b2619", Inset = "2b1b11", Text = "fff2e5", MutedText = "d4b79e",
		Border = "a6734e", Accent = "e37d34", AccentLight = "ffb47d", Success = "b5de9b", Warning = "ffd675",
	},
	Teal = {
		Background = "101c1b", Panel = "203634", Inset = "152624", Text = "e6f5f3", MutedText = "a5c7c3",
		Border = "588c86", Accent = "3db8a8", AccentLight = "94e8dc", Success = "9ee6b8", Warning = "f0d286",
	},
}

local function buildPaletteSettings(page: Container, context: Context, read: (string) -> Color3,
	write: (string, Color3?) -> (), applyPreset: ({ [string]: string }?) -> ()): () -> ()
	local refresh: () -> ()
	local preset: DropdownHandle
	preset = page:Dropdown({
		Text = "Palette preset", Options = { "Default", "Graphite", "Forest", "Copper", "Obsidian", "Crimson", "Amber", "Cobalt", "Rosewood", "Moss", "Lagoon", "Plum", "Sandstone", "Slate", "Marigold", "Teal" },
		Placeholder = "Choose a preset",
		Callback = function(value)
			if not value then return end
			applyPreset(PALETTE_PRESETS[value])
			preset:Set(nil, true)
			refresh()
		end,
	})
	local labels, roles = {}, {}
	for _, role in SETTINGS_COLORS do
		table.insert(labels, role.Label)
		roles[role.Label] = role
	end
	local current = SETTINGS_COLORS[1]
	page:Dropdown({
		Text = "Color to edit", Options = labels, Default = current.Label,
		Callback = function(value)
			if value then current = roles[value]; refresh() end
		end,
	})

	local canvas = page:Custom(116)
	local white, black = Color3.new(1, 1, 1), Color3.new()
	local plane = frame(canvas, "SaturationValue", {
		Size = UDim2.new(1, 0, 0, 90), BackgroundColor3 = white, BackgroundTransparency = 0, Active = true,
	})
	local tint: UIGradient = make("UIGradient", plane, {})
	local dark = frame(plane, "Value", { Size = FULL, BackgroundColor3 = black, BackgroundTransparency = 0 })
	make("UIGradient", dark, { Rotation = 90, Transparency = NumberSequence.new(1, 0) })
	local point = frame(plane, "Point", {
		AnchorPoint = HALFWAY, Size = UDim2.fromOffset(10, 10), BackgroundColor3 = white, BackgroundTransparency = 0, ZIndex = 3,
	})
	make("UICorner", point, { CornerRadius = UDim.new(0.5, 0) })
	make("UIStroke", point, { Color = black, Thickness = 1 })
	local hueTrack = textButton(context, canvas, "", {
		Name = "Hue", Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 0,
	})
	hueTrack.BackgroundColor3 = white
	local spectrum = {}
	for index = 0, 6 do
		table.insert(spectrum, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV(index % 6 / 6, 1, 1)))
	end
	make("UIGradient", hueTrack, { Color = ColorSequence.new(spectrum) })
	local tick = frame(hueTrack, "Point", {
		AnchorPoint = HALFWAY, Size = UDim2.new(0, 4, 1, 4), BackgroundColor3 = white, BackgroundTransparency = 0, ZIndex = 3,
	})
	make("UIStroke", tick, { Color = black, Thickness = 1 })
	ink(context, canvas)("Ink", 0.5)

	local hue, saturation, brightness = 0, 0, 1
	local render: (Color3) -> ()
	local function mix(h: number, s: number, v: number)
		hue, saturation, brightness = h, s, v
		local color = Color3.fromHSV(h % 1, s, v)
		write(current.Key, color)
		render(color)
	end
	local channels = page:Row({ Weights = { 1, 1 } }).Columns
	local sat = channels[1]:Slider({ Text = "Saturation", Unit = "%", Variant = "Hairline",
		Callback = function(value) mix(hue, value / 100, brightness) end })
	local val = channels[2]:Slider({ Text = "Brightness", Unit = "%", Variant = "Hairline",
		Callback = function(value) mix(hue, saturation, value / 100) end })
	local fields = page:Row({ Weights = { 1, 2, 2 } }).Columns
	local sample = fields[1]:Custom(34)
	sample.Name = "ColorPreview"
	sample.BackgroundTransparency = 0
	ink(context, sample, nil, nil, 4)("Ink", 0.35)
	local help = "Drag the color and hue tracks, or enter hex."
	local status: LabelHandle
	local hex = fields[2]:Input({
		Placeholder = "#RRGGBB",
		Callback = function(value)
			local color = parseHexColor(value)
			if color then
				write(current.Key, color)
				refresh()
			else
				status:SetText("Enter a color like #7DAEF4.")
			end
		end,
	})
	fields[3]:Button({ Text = "Reset color", Callback = function() write(current.Key, nil); refresh() end })
	status = page:Label(help)

	render = function(color)
		tint.Color = ColorSequence.new(white, Color3.fromHSV(hue % 1, 1, 1))
		point.Position = UDim2.fromScale(saturation, 1 - brightness)
		tick.Position = UDim2.fromScale(hue, 0.5)
		sample.BackgroundColor3 = color
		sat:Set(saturation * 100, true)
		val:Set(brightness * 100, true)
		hex:Set("#" .. string.upper(color:ToHex()), true)
		status:SetText(help)
	end
	refresh = function()
		local color = read(current.Role)
		hue, saturation, brightness = color:ToHSV()
		render(color)
	end
	local function drag(control: GuiObject, update: (number, number) -> ())
		local function fromPointer(position: Vector2)
			local size = control.AbsoluteSize
			if size.X < 1 or size.Y < 1 then return end
			local offset = position - control.AbsolutePosition
			update(math.clamp(offset.X / size.X, 0, 1), math.clamp(offset.Y / size.Y, 0, 1))
		end
		control.InputBegan:Connect(function(input)
			if context.BeginGesture(control, input, fromPointer, page.Instance :: ScrollingFrame, fromPointer) then
				fromPointer(Vector2.new(input.Position.X, input.Position.Y))
			end
		end)
	end
	drag(plane, function(x, y) mix(hue, x, 1 - y) end)
	drag(hueTrack, function(x) mix(x, saturation, brightness) end)
	context.Adjust[hueTrack] = function(direction) mix(math.clamp(hue + direction / 72, 0, 1), saturation, brightness) end
	hueTrack.Destroying:Once(function() context.Adjust[hueTrack] = nil end)
	return refresh
end

type SettingsMenu = {
	Instance: ScreenGui,
	IsVisible: () -> boolean,
	SetVisible: (boolean) -> (),
	Tab: (string) -> Container,
	Destroy: () -> (),
}

local function createSettingsMenu(parent: Instance, displayOrder: number, opener: TextButton, owner: Context): (SettingsMenu, Context)
	local gui: ScreenGui = make("ScreenGui", nil, {
		Name = "VellumSettings", Enabled = false, ResetOnSpawn = false, DisplayOrder = displayOrder,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = frame(gui, "Root", { Size = FULL })
	local flat = owner.Flat
	local sourceTheme = owner.Theme
	local function menuTheme(source: ThemeSettings): ThemeSettings
		-- Keep the editor readable, even if the edited palette makes the main window illegible.
		local colors = source.Colors
		for _, role in { "Text", "Muted", "Bright" } do
			local text = luminance(colors[role])
			for _, surface in { "Night", "Panel", "Inset" } do
				local background = luminance(colors[surface])
				if math.max(text, background) + 0.05 < 4.5 * (math.min(text, background) + 0.05) then
					return resolveTheme({ Decorations = source.Decorations }, flat)
				end
			end
		end
		return { Colors = colors, SurfaceTransparency = 0, BorderTransparency = 0, Decorations = source.Decorations }
	end
	local panel = frame(root, "SettingsPanel", { AnchorPoint = HALFWAY })
	local connections: { RBXScriptConnection } = {}
	local disposed = false
	local beginGesture, stopGesture = trackPointer(root, connections, function() return not disposed and gui.Enabled end)
	local context: Context = {
		Flat = flat, Overlay = panel, Ink = INK_DEFAULTS, Redraw = {}, Seed = 0,
		Theme = menuTheme(sourceTheme), Paint = {}, Refresh = {}, Motion = false, HintsEnabled = true,
		-- Settings controls write to the window preferences, never to the widget config.
		Store = nil, Adjust = {}, BeginGesture = beginGesture,
		Tweens = setmetatable({} :: { [Instance]: Tween }, { __mode = "k" }), Flushers = {}, Popovers = {}, Hints = {},
	}
	local paper = windowPaper(context, panel, false)

	local header = frame(paper, "Header", {
		Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = if flat then 1 else 0.12, ZIndex = 3,
	}, context)
	styleHeader(context, header)
	local dragZone = frame(header, "Drag", { Size = UDim2.new(1, -47, 1, 0), Active = true, ZIndex = 3 })
	textLabel(context, dragZone, "Settings", {
		Name = "Title", Position = UDim2.fromOffset(15, 6), Size = UDim2.new(1, -21, 0, 25),
		Font = if flat then Enum.Font.GothamBold else PIXEL, TextColor3 = if flat then "Bright" else "Text",
		TextSize = if flat then 18 else 22,
	})
	textLabel(context, dragZone, "VELLUM / INTERFACE", {
		Name = "Subtitle", Position = UDim2.fromOffset(15, 32), Size = UDim2.new(1, -21, 0, 12), TextColor3 = "Bright", TextSize = 10,
	})
	local close = textButton(context, header, "\u{00D7}", {
		Name = "Close", Position = UDim2.new(1, if flat then -38 else -45, 0, 10),
		Size = UDim2.fromOffset(33, 32), TextSize = if flat then 18 else 21, ZIndex = 4,
	})
	local closeTint = ink(context, close, false, true)
	local idleOutline = if flat then 1 else 0.5
	closeTint("Ink", idleOutline)
	if flat then paint(context, close, { TextColor3 = "Muted" }) end
	hover(close, function(on)
		closeTint(if on then "Bright" else "Ink", if on then 0.1 else idleOutline)
		paint(context, close, { BackgroundColor3 = "Hover", BackgroundTransparency = if on then 0.57 else 1 }, true)
	end)
	local rail = frame(paper, "Tabs", {
		Position = UDim2.fromOffset(12, 61), Size = UDim2.new(1, -24, 0, 39),
		BackgroundColor3 = "Inset", BackgroundTransparency = 0.28, ZIndex = 2,
	}, context)
	ink(context, rail)("Ink", 0.65)
	local pages = frame(paper, "Pages", { Position = UDim2.fromOffset(0, 107), Size = UDim2.new(1, 0, 1, -119), ZIndex = 2 })
	local tabs: { TabEntry } = {}
	local active: TabEntry? = nil
	local function activate(entry: TabEntry)
		if active == entry then return end
		stopGesture()
		flushFields(context)
		dismissPopovers(context)
		hideHints(context)
		local previous = active
		active = entry
		entry.Page.Visible = true
		entry.Highlight(true)
		if previous then
			previous.Page.Visible = false
			previous.Highlight(false)
			releaseFocus(previous.Page, entry.Button)
		end
	end
	local function addTab(name: string): Container
		local button = textButton(context, rail, name, { Name = "Tab", TextSize = 12 })
		local highlight = tabHighlight(context, button)
		local page: ScrollingFrame = make("ScrollingFrame", pages, {
			Name = name, Size = FULL, Visible = false, Active = true, ClipsDescendants = true,
			BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 4, ScrollBarImageColor3 = "Purple",
		}, context)
		local content = frame(page, "Content", { Position = UDim2.fromOffset(16, 2), Size = UDim2.new(1, -32, 0, 0) })
		watchHeight(content, list(content, 10), function(height) page.CanvasSize = UDim2.fromOffset(0, height + 9) end)
		local entry: TabEntry = { Name = name, Page = page, Button = button, Highlight = highlight }
		table.insert(tabs, entry)
		for index, tab in ipairs(tabs) do
			tab.Button.Position = UDim2.new((index - 1) / #tabs, 5, 0, 6)
			tab.Button.Size = UDim2.new(1 / #tabs, -10, 0, 27)
		end
		button.Activated:Connect(function() activate(entry) end)
		if not active then activate(entry) end
		return createContainer(context, content, page, page, nil)
	end

	local draggedCenter: Vector2? = nil
	local function fit()
		local area = root.AbsoluteSize
		if area.X < 1 or area.Y < 1 then return end
		local width = math.clamp(area.X - 24, 1, 464)
		local height = math.clamp(area.Y - 24, 1, 592)
		local insetX, insetY = (width / 2) + math.min(12, (area.X - width) / 2), (height / 2) + math.min(12, (area.Y - height) / 2)
		local center = draggedCenter or Vector2.new(if area.X >= 950 then area.X - insetX else area.X / 2, area.Y / 2)
		panel.Size = UDim2.fromOffset(width, height)
		panel.Position = UDim2.fromOffset(math.clamp(center.X, insetX, area.X - insetX), math.clamp(center.Y, insetY, area.Y - insetY))
		dismissPopovers(context)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	dragZone.InputBegan:Connect(function(input)
		local start = Vector2.new(input.Position.X, input.Position.Y)
		local center = Vector2.new(panel.Position.X.Offset, panel.Position.Y.Offset)
		beginGesture(header, input, function(pointer)
			draggedCenter = center + pointer - start
			fit()
			-- Remember the clamped position when reopening or fitting a new viewport.
			draggedCenter = Vector2.new(panel.Position.X.Offset, panel.Position.Y.Offset)
		end)
	end)
	local function finishEditing(replacement: GuiObject?)
		stopGesture()
		flushFields(context)
		dismissPopovers(context)
		hideHints(context)
		releaseFocus(panel, replacement)
	end
	local function setVisible(visible: boolean)
		if disposed or gui.Enabled == visible then return end
		if not visible then finishEditing(if opener.Parent and opener.Visible then opener else nil) end
		if visible and sourceTheme ~= owner.Theme then
			sourceTheme = owner.Theme
			applyTheme(context, menuTheme(sourceTheme))
		end
		gui.Enabled = visible
		if visible then
			fit()
			if active and GuiService.SelectedObject == opener then GuiService.SelectedObject = active.Button end
		end
	end
	local function clean()
		if disposed then return end
		disposed = true
		finishEditing(nil)
		for _, connection in connections do connection:Disconnect() end
	end
	gui.Destroying:Once(clean)
	close.Activated:Connect(function() setVisible(false) end)
	table.insert(connections, UserInputService.InputBegan:Connect(function(input)
		if gui.Enabled and not disposed and not UserInputService:GetFocusedTextBox() then adjustSelected(context, input.KeyCode) end
	end))
	gui.Parent = parent
	fit()
	return {
		Instance = gui,
		IsVisible = function() return gui.Enabled and not disposed end,
		SetVisible = setVisible,
		Tab = addTab,
		Destroy = function()
			if disposed then return end
			clean()
			gui:Destroy()
		end,
	}, context
end

function Vellum.CreateWindow(selfOrOptions: (typeof(Vellum) | WindowOptions)?, options: WindowOptions?): Window
	assert(RunService:IsClient(), "Vellum: CreateWindow must be called from a LocalScript")
	local config: WindowOptions = (if selfOrOptions == Vellum then options else selfOrOptions :: WindowOptions?) or {}
	local player = Players.LocalPlayer
	local parent = config.Parent or (player:WaitForChild("PlayerGui") :: PlayerGui)
	local panelLayout = config.Layout == "Panel"
	local title = config.Title or "vellum"
	local subtitle = config.Subtitle or (if panelLayout then "" else "SKETCH UI / 01")
	local persistKey = config.PersistKey or title
	-- Every window persists. Its folder is workspace/VellumLib/<Title>/, named after the GUI title.
	local storage = openStorage(title, persistKey)
	local preferences: SettingsValues = if storage then storage.Preferences else {}
	local flat = preferences.Style == "Flat" or (preferences.Style ~= "Ink" and config.Style == "Flat")
	local hudConfig = config.HUD
	local toggleKey = settingKey(preferences.ToggleKey, config.ToggleKey)
	local showLauncher = settingFlag(preferences.ShowLauncher, config.ShowLauncher ~= false)
	local showShade = settingFlag(preferences.ShowShade, config.ShowShade ~= false)
	local resizable = settingFlag(preferences.Resizable, config.Resizable ~= false)
	local showBackdrop = settingFlag(preferences.Backdrop, config.Backdrop == true)
	if not hudConfig and not toggleKey and (preferences.ShowLauncher ~= nil or preferences.ToggleKey ~= nil) then
		showLauncher = true
	end
	local startVisible = config.StartVisible ~= false
	local headerHeight = if panelLayout and subtitle == "" then (if flat then 40 else 43) else 52
	local defaultWidth = if panelLayout then 340 else 570
	local minHeight = if panelLayout then 96 else 220
	local function boundSize(size: Vector2): Vector2
		return Vector2.new(bounded(size.X, defaultWidth, 252, 1800), bounded(size.Y, 470, minHeight, 1200))
	end
	local initialSize = boundSize(config.Size or Vector2.new(defaultWidth, 470))
	local desired = boundSize(Vector2.new(settingNumber(preferences.WindowWidth, initialSize.X), settingNumber(preferences.WindowHeight, initialSize.Y)))
	local hudRequested = (hudConfig and hudConfig.Size) or Vector2.new(292, 44)
	local hudSize = if hudConfig then Vector2.new(bounded(hudRequested.X, 292, 144, 720), bounded(hudRequested.Y, 44, 32, 84)) else nil
	local hudTop = 12
	local panelTop = if hudSize then hudTop + hudSize.Y + 8 else 0
	local gui: ScreenGui = make("ScreenGui", nil, {
		Name = "Vellum", ResetOnSpawn = false, DisplayOrder = config.DisplayOrder or 20,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = frame(gui, "Root", { Size = FULL })
	local defaultPosition = if hudSize then UDim2.new(0.5, 0, 0, panelTop) else UDim2.fromScale(0.5, 0.5)
	local box = frame(root, "Window", {
		AnchorPoint = if hudSize then Vector2.new(0.5, 0) else HALFWAY,
		Position = defaultPosition,
		Size = UDim2.fromOffset(desired.X, desired.Y), Visible = startVisible, ZIndex = 2,
	})

	local disposed = false
	local shaded = false
	local settingsMenu: SettingsMenu? = nil
	local settingsButton: TextButton? = nil
	local refreshSettings: (() -> ())? = nil
	local connections: { RBXScriptConnection } = {}
	local pendingSettingsSave: thread? = nil
	local function scheduleSettingsSave()
		if not storage or not storage.Files or pendingSettingsSave then return end
		pendingSettingsSave = task.delay(LAYOUT_SAVE_DELAY, function()
			pendingSettingsSave = nil
			storeSettings(storage)
		end)
	end
	local function savePreference(field: string, value: SettingValue?)
		if preferences[field] == value then return end
		preferences[field] = value
		scheduleSettingsSave()
	end
	local pendingConfigSave: thread? = nil
	local function saveConfigValues()
		writeJson(storage.Files, storage.ValuesPath, { Format = CONFIG_FORMAT, Values = storage.Values })
	end
	local function scheduleConfigSave()
		if not storage.Files or pendingConfigSave then return end
		pendingConfigSave = task.delay(LAYOUT_SAVE_DELAY, function()
			pendingConfigSave = nil
			if not disposed then saveConfigValues() end
		end)
	end
	local usedKeys: { [string]: number } = {}
	local store: WidgetStore = {
		Read = function(key: string): any
			return storage.Values[key]
		end,
		Write = function(key: string, value: any)
			storage.Values[key] = value
			scheduleConfigSave()
		end,
		Claim = function(explicit: string?, hint: string?): string
			local base = if type(explicit) == "string" and explicit ~= "" then explicit else configSlug(hint)
			local count = (usedKeys[base] or 0) + 1
			usedKeys[base] = count
			return if count == 1 then base else string.format("%s #%d", base, count)
		end,
	}
	local function hideSettings()
		if settingsMenu then settingsMenu.SetVisible(false) end
	end
	local pendingSave: thread? = nil
	local function savePosition()
		if storage then storePosition(storage, persistKey, box.Position) end
	end
	local function schedulePositionSave()
		if not storage or pendingSave then return end
		pendingSave = task.delay(LAYOUT_SAVE_DELAY, function()
			pendingSave = nil
			if not disposed then savePosition() end
		end)
	end
	local beginGesture, stopGesture, gestureOwner = trackPointer(root, connections, function(owner)
		return not disposed and gui.Enabled and (box.Visible or not owner:IsDescendantOf(box))
	end)
	local initialTheme: ThemeOptions = table.clone(config.Theme or {})
	local theme = table.clone(initialTheme)
	for _, entry in SETTINGS_COLORS do
		local value = preferences[entry.Key]
		local color = if type(value) == "string" then parseHexColor(value) else nil
		if color then (theme :: Properties)[entry.Key] = color end
	end
	theme.SurfaceTransparency = settingNumber(preferences.SurfaceTransparency, initialTheme.SurfaceTransparency or 0)
	theme.BorderTransparency = settingNumber(preferences.BorderTransparency, initialTheme.BorderTransparency or 0)
	theme.Decorations = settingFlag(preferences.Decorations, initialTheme.Decorations ~= false)
	local initialInk = resolveInk(config.Ink or {}, INK_DEFAULTS)
	local context: Context = {
		Flat = flat, Overlay = box,
		Ink = resolveInk({
			Bend = settingNumber(preferences.InkBend, initialInk.Bend),
			Roughness = settingNumber(preferences.InkRoughness, initialInk.Roughness),
			Width = settingNumber(preferences.InkWidth, initialInk.Width),
		}, initialInk), Redraw = {}, Seed = 0,
		Theme = resolveTheme(theme, flat), Paint = {}, Refresh = {},
		Motion = settingFlag(preferences.Motion, config.Motion ~= false), HintsEnabled = settingFlag(preferences.Hints, true),
		Store = store, Adjust = {}, BeginGesture = beginGesture,
		Tweens = setmetatable({} :: { [Instance]: Tween }, { __mode = "k" }),
		Flushers = {}, Popovers = {}, Hints = {},
	}
	-- Only the backdrop extends behind the Roblox top bar; controls keep their safe insets.
	-- It is drawn as two half-height curtains: they split away from the middle when the
	-- window folds and slide back in from the top and bottom when it unfolds.
	local backdropGui: ScreenGui? = nil
	local backdropTop: Frame? = nil
	local backdropBottom: Frame? = nil
	local backdropTask: thread? = nil
	local function cancelBackdropTask()
		if backdropTask then
			task.cancel(backdropTask)
			backdropTask = nil
		end
	end
	local function buildBackdrop()
		local created: ScreenGui = make("ScreenGui", nil, { Name = "VellumBackdrop", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None })
		local top = frame(created, "Top", { Size = UDim2.fromScale(1, 0.5), BackgroundTransparency = 0.24 }, context)
		gradient(context, top, "Backdrop", "Night", 90)
		local bottom = frame(created, "Bottom", { Size = UDim2.fromScale(1, 0.5), BackgroundTransparency = 0.24 }, context)
		gradient(context, bottom, "Backdrop", "Night", 270)
		-- Each curtain starts just outside its edge of the screen.
		top.Position = UDim2.fromScale(0, -0.5)
		bottom.Position = UDim2.fromScale(0, 1)
		backdropGui, backdropTop, backdropBottom = created, top, bottom
	end
	local function moveCurtains(open: boolean, animated: boolean?)
		local top, bottom = backdropTop, backdropBottom
		if not top or not bottom then return end
		local topPosition = if open then UDim2.fromScale(0, 0) else UDim2.fromScale(0, -0.5)
		local bottomPosition = if open then UDim2.fromScale(0, 0.5) else UDim2.fromScale(0, 1)
		if animated then
			animate(context, top, { Position = topPosition }, CURTAIN_TWEEN)
			animate(context, bottom, { Position = bottomPosition }, CURTAIN_TWEEN)
		else
			top.Position = topPosition
			bottom.Position = bottomPosition
		end
	end
	local function foldBackdrop()
		local layer = backdropGui
		if not layer or not showBackdrop then return end
		cancelBackdropTask()
		if not context.Motion then
			moveCurtains(false, false)
			layer.Enabled = false
			return
		end
		-- Keep the layer on while it leaves, including when an unfold was interrupted.
		layer.Parent = gui.Parent
		layer.DisplayOrder = gui.DisplayOrder - 1
		layer.Enabled = gui.Enabled and root.Visible and box.Visible
		moveCurtains(false, true)
		backdropTask = task.delay(CURTAIN_TIME + 0.02, function()
			backdropTask = nil
			if disposed or not shaded then return end
			moveCurtains(false, false)
			layer.Enabled = false
		end)
	end
	local function unfoldBackdrop()
		if disposed or not showBackdrop then return end
		if not backdropGui then buildBackdrop() end
		local layer = backdropGui
		if not layer then return end
		cancelBackdropTask()
		layer.Parent = gui.Parent
		layer.DisplayOrder = gui.DisplayOrder - 1
		layer.Enabled = gui.Enabled and root.Visible and box.Visible
		-- The curtains sit folded after a fold, so they slide from the top and bottom to the middle.
		moveCurtains(true, context.Motion)
	end
	local function syncBackdrop()
		if disposed then return end
		if not showBackdrop then
			if backdropGui then backdropGui.Enabled = false end
			return
		end
		if not backdropGui then
			buildBackdrop()
			moveCurtains(not shaded, false)
		end
		local layer = backdropGui
		if not layer then return end
		layer.Enabled = gui.Enabled and root.Visible and box.Visible and not shaded
		layer.DisplayOrder = gui.DisplayOrder - 1
		layer.Parent = gui.Parent
	end
	gui:GetPropertyChangedSignal("Parent"):Connect(function()
		if not gui.Parent then hideSettings() end
		syncBackdrop()
	end)
	gui:GetPropertyChangedSignal("DisplayOrder"):Connect(syncBackdrop)
	root:GetPropertyChangedSignal("Visible"):Connect(function()
		if not root.Visible then hideSettings() end
		syncBackdrop()
	end)
	box:GetPropertyChangedSignal("Visible"):Connect(syncBackdrop)
	local body = windowPaper(context, box, not panelLayout)

	local margin = Vector2.new(10, 11)
	local function clampOffset(axis: UDim, area: number, size: number, anchor: number, insetLimit: number): number
		local span = math.max(0, area - size)
		local inset = math.min(insetLimit, span / 2)
		local minimum = inset + size * anchor - axis.Scale * area
		return math.round(math.clamp(axis.Offset, minimum, minimum + (span - 2 * inset)))
	end
	local function positionWithin(target: GuiObject, position: UDim2)
		local area = root.AbsoluteSize
		if area.X < 1 or area.Y < 1 then return end
		target.Position = UDim2.new(
			position.X.Scale, clampOffset(position.X, area.X, target.Size.X.Offset, target.AnchorPoint.X, margin.X),
			position.Y.Scale, clampOffset(position.Y, area.Y, target.Size.Y.Offset, target.AnchorPoint.Y, margin.Y)
		)
	end
	local function draggable(target: GuiObject, grip: GuiObject, onTap: (() -> ())?)
		grip.InputBegan:Connect(function(input)
			local from = Vector2.new(input.Position.X, input.Position.Y)
			local origin = target.Position
			local moved = onTap == nil
			beginGesture(grip, input, function(position)
				local delta = position - from
				if not moved and delta.Magnitude <= 4 then return end
				moved = true
				positionWithin(target, UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y))
			end, nil, if onTap then function(position)
				if not moved and (position - from).Magnitude <= 4 then onTap() end
			end else nil)
		end)
	end

	local header = frame(body, "Header", { Size = UDim2.new(1, 0, 0, headerHeight), BackgroundTransparency = if flat then 1 else 0.12, ZIndex = 3 }, context)
	styleHeader(context, header)
	local dragZone = frame(header, "Drag", { Active = true, ZIndex = 3 })
	local function addSettingsButton(parent: Frame, props: Properties)
		props.Name = "Settings"
		local button = textButton(context, parent, "SET", props)
		paint(context, button, { TextColor3 = "Muted" })
		hover(button, function(on) paint(context, button, { TextColor3 = if on then "Bright" else "Muted" }, true) end)
		settingsButton = button
	end
	if panelLayout then
		addSettingsButton(header, { Size = UDim2.fromOffset(38, 32), TextSize = 10, ZIndex = 4 })
	end
	textLabel(context, dragZone, title, {
		Name = "Title", Position = UDim2.fromOffset(if flat then 14 else 15, if subtitle == "" then 0 else 6),
		Size = UDim2.new(1, -21, 0, if subtitle == "" then headerHeight else 25),
		Font = if flat then Enum.Font.GothamBold else PIXEL, TextColor3 = if flat then "Bright" else "Text",
		TextSize = if flat then (if panelLayout then 14 else 18) elseif panelLayout then 16 else 22,
	})
	if subtitle ~= "" then
		textLabel(context, dragZone, subtitle, {
			Name = "Subtitle", Position = UDim2.fromOffset(15, 32), Size = UDim2.new(1, -21, 0, 12),
			TextSize = 10, TextColor3 = "Bright",
		})
	end
	draggable(box, dragZone, nil)

	local close = textButton(context, header, "\u{00D7}", {
		Name = "Hide", Position = UDim2.new(1, if flat then -38 else -45, 0, (headerHeight - 32) / 2),
		Size = UDim2.fromOffset(33, 32), TextSize = if flat then 18 else 21, ZIndex = 4,
	})
	local closeTint = ink(context, close, false, true)
	local idleOutline = if flat then 1 else 0.5
	closeTint("Ink", idleOutline)
	if flat then paint(context, close, { TextColor3 = "Muted" }) end
	hover(close, function(on)
		closeTint(if on then "Bright" else "Ink", if on then 0.1 else idleOutline)
		paint(context, close, { BackgroundColor3 = "Hover", BackgroundTransparency = if on then 0.57 else 1 }, true)
	end)
	local launcher: TextButton? = nil
	local hudHandle: HUDHandle? = nil
	local hudIcon: TextLabel? = nil
	local hudPersistKey = persistKey .. ":hud"
	local hudPendingSave: thread? = nil
	local function saveHudPosition()
		if storage and hudHandle then storePosition(storage, hudPersistKey, hudHandle.Instance.Position) end
	end
	local function scheduleHudSave()
		if not storage or hudPendingSave then return end
		hudPendingSave = task.delay(LAYOUT_SAVE_DELAY, function()
			hudPendingSave = nil
			if not disposed then saveHudPosition() end
		end)
	end
	if hudConfig and hudSize then
		local button = textButton(context, root, "", {
			Name = "HUD", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, hudTop),
			Size = UDim2.fromOffset(hudSize.X, hudSize.Y), BackgroundColor3 = "Panel", BackgroundTransparency = 0.08, ZIndex = 3,
		})
		local tint = ink(context, button, true)
		diamond(context, button, UDim2.new(0, 14, 0.5, 0), 7, "Bright", 37)
		local hudTitle = hudConfig.Title or title
		local valueX = 26
		if hudTitle ~= "" then
			local width = math.min(math.ceil(TextService:GetTextSize(hudTitle, 10, PIXEL, Vector2.new(1e4, 20)).X), math.floor(hudSize.X / 3), 90)
			textLabel(context, button, hudTitle, {
				Name = "Title", Position = UDim2.fromOffset(26, 0), Size = UDim2.new(0, width, 1, 0), Font = PIXEL, TextSize = 10, ZIndex = 2,
			})
			frame(button, "Divider", {
				Position = UDim2.new(0, 31 + width, 0.5, -7), Size = UDim2.fromOffset(1, 14),
				BackgroundColor3 = "Ink", BackgroundTransparency = 0.68,
			}, context)
			valueX += width + 12
		end
		local readout = textLabel(context, button, hudConfig.Text or "", {
			Name = "Readout", Position = UDim2.fromOffset(valueX, 0), Size = UDim2.new(1, -valueX - 29, 1, 0),
			RichText = hudConfig.RichText == true, ZIndex = 2,
		})
		hudIcon = textLabel(context, button, if startVisible then "-" else "+", {
			Name = "ToggleIcon", Position = UDim2.new(1, -26, 0, 0), Size = UDim2.new(0, 18, 1, 0),
			TextColor3 = "Bright", TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2,
		})
		hover(button, function(on) tint(if on then "Bright" else "Ink", if on then 0.12 else 0.5) end)
		hudHandle = {
			Instance = button,
			SetText = function(_self: HUDHandle, text: string)
				if button.Parent then readout.Text = text end
			end,
		}
		if storage then
			local previous = savedPosition(storage, hudPersistKey)
			if previous then button.Position = previous end
			table.insert(connections, button:GetPropertyChangedSignal("Position"):Connect(scheduleHudSave))
		end
	else
		local button = textButton(context, root, "", {
			Name = "Open", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -12),
			Size = UDim2.fromOffset(123, 40), BackgroundColor3 = "Panel", BackgroundTransparency = 0.08,
			Visible = showLauncher and not startVisible, ZIndex = 3,
		})
		launcher = button
		hatch(context, button, 0.91)
		local tint = ink(context, button, true)
		diamond(context, button, UDim2.new(0, 16, 0.5, 0), 7, "Bright")
		caption(context, button, "VL / OPEN", UDim2.fromOffset(30, 0), UDim2.new(1, -34, 1, 0), "Text")
		hover(button, function(on) tint(if on then "Bright" else "Ink", if on then 0.12 else 0.5) end)
	end

	local function fit(keepTopLeft: boolean?)
		local viewport = root.AbsoluteSize
		if viewport.X < 1 or viewport.Y < 1 then return end
		local width, height = math.max(1, viewport.X - 2 * margin.X), math.max(1, viewport.Y - 2 * margin.Y)
		if hudHandle and hudSize then
			local button = hudHandle.Instance
			button.Size = UDim2.fromOffset(math.min(hudSize.X, width), math.min(hudSize.Y, height))
			positionWithin(button, button.Position)
			-- The panel follows wherever the player dragged the HUD, not its starting slot.
			local hudBottom = button.AbsolutePosition.Y - root.AbsolutePosition.Y + button.AbsoluteSize.Y
			height = math.min(height, math.max(headerHeight + 44, viewport.Y - hudBottom - 21))
		end
		local before, position = box.Size, box.Position
		if shaded then
			box.Size = UDim2.fromOffset(math.min(desired.X, width), headerHeight)
		else
			box.Size = UDim2.fromOffset(math.min(desired.X, width), math.min(desired.Y, height))
		end
		if keepTopLeft then
			local anchor = box.AnchorPoint
			position = UDim2.new(
				position.X.Scale, position.X.Offset + math.round((box.Size.X.Offset - before.X.Offset) * anchor.X),
				position.Y.Scale, position.Y.Offset + math.round((box.Size.Y.Offset - before.Y.Offset) * anchor.Y)
			)
		end
		positionWithin(box, position)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local pageTop = if panelLayout then headerHeight + (if flat then 0 else 2) else 107
	local pageBottom = if panelLayout then (if flat then 0 else 2) else 27
	local pages = frame(body, "Pages", {
		Position = UDim2.fromOffset(0, pageTop), Size = UDim2.new(1, 0, 1, -pageTop - pageBottom), ZIndex = 2,
	})
	local function createPage(name: string, visible: boolean): (ScrollingFrame, Frame)
		local page: ScrollingFrame = make("ScrollingFrame", pages, {
			Name = name, Size = FULL, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = visible,
			CanvasSize = UDim2.fromOffset(0, 0), ScrollingDirection = Enum.ScrollingDirection.Y,
			Active = true, ClipsDescendants = true, ScrollBarThickness = 4, ScrollBarImageColor3 = "Purple",
		}, context)
		local insetX, insetY = if flat then 12 else 16, if flat then 4 else 9
		local content = frame(page, "Content", { Position = UDim2.fromOffset(insetX, insetY), Size = UDim2.new(1, -2 * insetX, 0, 0) })
		watchHeight(content, list(content, if flat then 8 else 13), function(height)
			page.CanvasSize = UDim2.fromOffset(0, height + insetY + (if flat then 10 else 13))
		end)
		return page, content
	end

	local toastArea = frame(root, "Notifications", {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.new(1, -28, 1, -28), ZIndex = 5,
	})
	make("UISizeConstraint", toastArea, { MaxSize = Vector2.new(366, 1e5) })
	local toastLayout = list(toastArea, 9)
	toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	local toasts: { Instance } = {}
	local toastOrder = 0

	local tabs: { TabEntry } = {}
	local byName: { [string]: TabEntry } = {}
	local active: TabEntry? = nil
	local tabOrder = 0
	local rail: ScrollingFrame? = nil
	local counter: TextLabel? = nil
	local empty: TextLabel? = nil
	local panelContent: Container? = nil
	local navPanel: Frame? = nil
	local footerPanel: Frame? = nil

	local function updateCounter()
		if counter then counter.Text = string.format("%02d / %02d", if active then table.find(tabs, active) or 0 else 0, #tabs) end
		if empty then empty.Visible = #tabs == 0 end
	end
	local function revealActive()
		local tabRail = rail
		local entry = active
		if disposed or not tabRail or not entry or not entry.Button.Parent then return end
		local width = tabRail.AbsoluteWindowSize.X
		if width <= 0 then return end
		local current = tabRail.CanvasPosition.X
		local left = entry.Button.AbsolutePosition.X - tabRail.AbsolutePosition.X + current
		local right = left + entry.Button.AbsoluteSize.X
		local target = if left < current then left elseif right > current + width then right - width else current
		tabRail.CanvasPosition = Vector2.new(math.clamp(target, 0, math.max(0, tabRail.AbsoluteCanvasSize.X - width)), 0)
	end
	if panelLayout then
		local page, content = createPage("Panel", true)
		panelContent = createContainer(context, content, page, page, nil)
	else
		local nav = frame(body, "Navigation", {
			Position = UDim2.fromOffset(12, 61), Size = UDim2.new(1, -24, 0, 39),
			BackgroundColor3 = "Inset", BackgroundTransparency = 0.28, ZIndex = 2,
		}, context)
		ink(context, nav)("Ink", 0.65)
		local tabRail: ScrollingFrame = make("ScrollingFrame", nav, {
			Name = "Tabs", Position = UDim2.fromOffset(4, 6), Size = UDim2.new(1, -8, 1, -8),
			BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, ClipsDescendants = true,
			CanvasSize = UDim2.fromOffset(0, 0), ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = 3, ScrollBarImageColor3 = "Purple",
		}, context)
		rail = tabRail
		local tabsLayout = list(tabRail, 5, Enum.FillDirection.Horizontal)
		tabsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			tabRail.CanvasSize = UDim2.fromOffset(tabsLayout.AbsoluteContentSize.X, 0)
			task.defer(revealActive)
		end)
		tabRail:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(revealActive)
		empty = textLabel(context, pages, "vellum / no tabs", {
			Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -32, 0, 20), TextColor3 = "Dim",
		})
		local footer = frame(body, "Footer", {
			Position = UDim2.new(0, 0, 1, -25), Size = UDim2.new(1, 0, 0, 25),
			BackgroundColor3 = "Inset", BackgroundTransparency = 0.24, ZIndex = 3,
		}, context)
		dashes(context, footer, UDim2.fromOffset(0, 0))
		diamond(context, footer, UDim2.new(0, 16, 0.5, 0), 5, "Purple", 12)
		local version = textButton(context, footer, "VELLUM / V0.4", {
			Name = "Version", Position = UDim2.fromOffset(27, 1), Size = UDim2.new(0, 104, 1, -1),
			TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
		})
		addSettingsButton(footer, { Position = UDim2.fromOffset(133, 1), Size = UDim2.fromOffset(38, 23), TextSize = 10 })
		paint(context, version, { TextColor3 = "Muted" })
		hover(version, function(on) paint(context, version, { TextColor3 = if on then "Bright" else "Muted" }, true) end)
		local tray = frame(footer, "ProjectTray", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -24, 0, 28), ClipsDescendants = true, ZIndex = 4,
		})
		make("UISizeConstraint", tray, { MaxSize = Vector2.new(236, 28) })
		local closedPosition = UDim2.fromScale(0, 1)
		local project = textLabel(context, tray, "[github.com/enoks7878/vellum]", {
			Name = "Repository", Position = closedPosition, Size = FULL,
			TextSize = 11, TextColor3 = "Bright", TextXAlignment = Enum.TextXAlignment.Center,
			BackgroundColor3 = "Panel", BackgroundTransparency = 0.05,
		})
		ink(context, project)("Ink", 0.42)
		local projectOpen = false
		local function setProjectOpen(open: boolean)
			if projectOpen == open then return end
			projectOpen = open
			if open then dismissPopovers(context, tray) end
			animate(context, project, { Position = if open then UDim2.fromOffset(0, 0) else closedPosition })
		end
		context.Popovers[tray] = function() setProjectOpen(false) end
		tray.Destroying:Once(function() context.Popovers[tray] = nil end)
		version.Activated:Connect(function() setProjectOpen(not projectOpen) end)

		counter = textLabel(context, footer, "00 / 00", {
			Position = UDim2.new(1, -75, 0, 1), Size = UDim2.new(0, 60, 1, -1), TextSize = 10,
			TextColor3 = "Bright", TextXAlignment = Enum.TextXAlignment.Right,
		})
		navPanel = nav
		footerPanel = footer
	end

	local shadeButton = textButton(context, header, "-", {
		Name = "Shade", Position = UDim2.new(1, if flat then -73 else -82, 0, (headerHeight - 32) / 2),
		Size = UDim2.fromOffset(33, 32), TextSize = 20, Visible = showShade, ZIndex = 4,
	})
	local shadeTint = ink(context, shadeButton, false, true)
	shadeTint("Ink", idleOutline)
	hover(shadeButton, function(on)
		shadeTint(if on then "Bright" else "Ink", if on then 0.1 else idleOutline)
		paint(context, shadeButton, { BackgroundColor3 = "Hover", BackgroundTransparency = if on then 0.57 else 1 }, true)
	end)
	local grip = frame(box, "Resize", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.fromOffset(20, 20),
		Visible = resizable,
		Active = true,
		ZIndex = 9,
	})
	for step = 1, 3 do
		frame(grip, "Tick", {
			Position = UDim2.new(1, -2 - step * 4, 1, -2 - step * 4),
			Size = UDim2.fromOffset(2, 2),
			BackgroundColor3 = "Bright",
			BackgroundTransparency = 0.35,
			ZIndex = 10,
		}, context)
	end
	local function setShaded(nextShaded: boolean)
		if disposed or shaded == nextShaded then return end
		shaded = nextShaded
		if shaded then
			if gestureOwner() == grip then stopGesture() end
			hideSettings()
			dismissPopovers(context)
			hideHints(context)
			releaseFocus(pages, shadeButton)
		end
		grip.Visible = resizable and not shaded
		pages.Visible = not shaded
		if navPanel then navPanel.Visible = not shaded end
		if footerPanel then footerPanel.Visible = not shaded end
		body.ClipsDescendants = shaded
		shadeButton.Text = if shaded then "+" else "-"
		-- Fold: the backdrop splits from the middle and leaves up and down. Unfold: it comes back in.
		if shaded then foldBackdrop() else unfoldBackdrop() end
		-- Animate the collapse/expand instead of snapping the height.
		local viewport = root.AbsoluteSize
		local width = math.max(1, viewport.X - 2 * margin.X)
		local height = math.max(1, viewport.Y - 2 * margin.Y)
		if hudHandle and hudSize then
			local button = hudHandle.Instance
			local hudBottom = button.AbsolutePosition.Y - root.AbsolutePosition.Y + button.AbsoluteSize.Y
			height = math.min(height, math.max(headerHeight + 44, viewport.Y - hudBottom - 21))
		end
		local targetHeight = if shaded then headerHeight else math.min(desired.Y, height)
		local target = UDim2.fromOffset(math.min(desired.X, width), targetHeight)
		if context.Motion then
			animate(context, box, { Size = target })
		else
			box.Size = target
		end
	end
	local function updateChrome()
		if shaded and not showShade then setShaded(false) end
		if not resizable and gestureOwner() == grip then stopGesture() end
		shadeButton.Visible = showShade
		grip.Visible = resizable and not shaded
		if launcher then launcher.Visible = showLauncher and not box.Visible end
		dragZone.Size = UDim2.new(1, -(if showShade then 95 else 45) - (if panelLayout then 43 else 0), 1, 0)
		if panelLayout and settingsButton then
			local offset = if showShade then (if flat then -115 else -124) else (if flat then -80 else -87)
			settingsButton.Position = UDim2.new(1, offset, 0, (headerHeight - 32) / 2)
		end
	end
	updateChrome()
	shadeButton.Activated:Connect(function() setShaded(not shaded) end)
	grip.InputBegan:Connect(function(input)
		if shaded or disposed or not resizable then return end
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
		local from = Vector2.new(input.Position.X, input.Position.Y)
		local origin = Vector2.new(box.Size.X.Offset, box.Size.Y.Offset)
		local originPosition, anchor = box.Position, box.AnchorPoint
		beginGesture(grip, input, function(position)
			local delta = position - from
			local area = root.AbsoluteSize
			-- Resize from the grip without moving the opposite corner of the anchored window.
			local topLeft = Vector2.new(
				originPosition.X.Scale * area.X + originPosition.X.Offset,
				originPosition.Y.Scale * area.Y + originPosition.Y.Offset
			) - origin * anchor
			local available = area - topLeft - margin
			local limitWidth, limitHeight = math.max(1, math.floor(available.X)), math.max(1, math.floor(available.Y))
			local width = math.clamp(math.round(origin.X + delta.X), math.min(252, limitWidth), limitWidth)
			local height = math.clamp(math.round(origin.Y + delta.Y), math.min(headerHeight + 60, limitHeight), limitHeight)
			desired = Vector2.new(width, height)
			box.Size = UDim2.fromOffset(width, height)
			savePreference("WindowWidth", width)
			savePreference("WindowHeight", height)
			local shift = (desired - origin) * anchor
			positionWithin(box, UDim2.new(
				originPosition.X.Scale, originPosition.X.Offset + math.round(shift.X),
				originPosition.Y.Scale, originPosition.Y.Offset + math.round(shift.Y)
			))
		end)
	end)

	local function activate(entry: TabEntry)
		if disposed or active == entry then return end
		stopGesture()
		flushFields(context)
		dismissPopovers(context)
		hideHints(context)
		local previous = active
		active = entry
		if previous then
			previous.Page.Visible = false
			previous.Highlight(false)
		end
		entry.Page.Visible = true
		entry.Highlight(true)
		updateCounter()
		task.defer(revealActive)
		if previous then releaseFocus(previous.Page, entry.Button) end
	end
	local function removeTab(entry: TabEntry, destroyPage: boolean)
		if disposed or byName[entry.Name] ~= entry then return end
		byName[entry.Name] = nil
		local index = table.find(tabs, entry) or 1
		table.remove(tabs, index)
		if entry == active then
			active = nil
			stopGesture()
			entry.Page.Visible = false
			local fallback = tabs[math.min(index, #tabs)]
			if fallback then activate(fallback) end
		end
		entry.Button:Destroy()
		updateCounter()
		if destroyPage then entry.Page:Destroy() end
	end
	local function clean()
		if disposed then return end
		-- Commit and save while the window still counts as alive, so user callbacks can touch it.
		flushFields(context)
		dismissPopovers(context)
		hideHints(context)
		local editor = settingsMenu
		settingsMenu, refreshSettings = nil, nil
		if editor then editor.Destroy() end
		disposed = true
		cancelBackdropTask()
		if backdropGui then backdropGui:Destroy() end
		if pendingSave then
			task.cancel(pendingSave)
			pendingSave = nil
		end
		if hudPendingSave then
			task.cancel(hudPendingSave)
			hudPendingSave = nil
		end
		if pendingSettingsSave then
			task.cancel(pendingSettingsSave)
			pendingSettingsSave = nil
			storeSettings(storage)
		end
		if pendingConfigSave then
			task.cancel(pendingConfigSave)
			pendingConfigSave = nil
		end
		saveConfigValues()
		savePosition()
		saveHudPosition()
		stopGesture()
		for object, tween in pairs(context.Tweens) do
			tween:Cancel()
			tween:Destroy()
			context.Tweens[object] = nil
		end
		for _, connection in connections do connection:Disconnect() end
		table.clear(connections)
		table.clear(context.Redraw)
		table.clear(context.Paint)
		table.clear(context.Refresh)
		table.clear(context.Adjust)
		table.clear(context.Flushers)
		table.clear(context.Popovers)
		table.clear(context.Hints)
		table.clear(tabs)
		table.clear(byName)
		table.clear(toasts)
		active = nil
	end

	local window = { Instance = gui, Content = panelContent, HUD = hudHandle }
	function window.Tab(_self: Window, name: string): Container
		assert(not disposed, "Vellum: window has been destroyed")
		local tabRail = assert(rail, "Vellum: tabs are unavailable in the Panel layout")
		assert(name ~= "" and byName[name] == nil, "Vellum: tab names must be non-empty and unique")
		tabOrder += 1
		local width = math.clamp(TextService:GetTextSize(name, 12, MONO, Vector2.new(220, 24)).X + 26, 78, 176)
		local button = textButton(context, tabRail, name, { Name = "Tab", Size = UDim2.fromOffset(width, 27), LayoutOrder = tabOrder, TextSize = 12 })
		local highlight = tabHighlight(context, button)
		local page, content = createPage(name, false)
		local entry: TabEntry = {
			Name = name, Page = page, Button = button,
			Highlight = highlight,
		}
		table.insert(tabs, entry)
		byName[name] = entry
		button.Activated:Connect(function()
			activate(entry)
			savePreference("ActiveTab", entry.Name)
		end)
		page.Destroying:Once(function() removeTab(entry, false) end)
		if not active or preferences.ActiveTab == name then activate(entry) else updateCounter() end
		return createContainer(context, content, page, page, function() removeTab(entry, true) end)
	end

	function window.SelectTab(_self: Window, name: string)
		assert(rail, "Vellum: tabs are unavailable in the Panel layout")
		local entry = byName[name]
		assert(entry, "Vellum: unknown tab '" .. name .. "'")
		activate(entry)
	end

	function window.GetActiveTab(_self: Window): string?
		return if active then active.Name else nil
	end

	function window.SetVisible(_self: Window, visible: boolean)
		if disposed or visible == box.Visible then return end
		flushFields(context)
		dismissPopovers(context)
		hideHints(context)
		if not visible then
			hideSettings()
			local owner = gestureOwner()
			if owner and owner:IsDescendantOf(box) then stopGesture() end
		end
		box.Visible = visible
		if launcher then launcher.Visible = showLauncher and not visible end
		if hudIcon then hudIcon.Text = if visible then "-" else "+" end
		if visible then fit() else releaseFocus(box, if hudHandle then hudHandle.Instance else nil) end
	end

	function window.IsVisible(_self: Window): boolean
		return not disposed and gui.Enabled and box.Visible
	end

	function window.SetSize(_self: Window, size: Vector2)
		if disposed then return end
		desired = boundSize(size)
		dismissPopovers(context)
		hideHints(context)
		fit(true)
	end

	local function refreshTheme()
		applyTheme(context, resolveTheme(theme, flat))
	end

	function window.SetTheme(_self: Window, options: ThemeOptions?)
		if disposed then return end
		if options then
			local values = theme :: Properties
			local changed = false
			for property, value in options :: Properties do
				if property == "SurfaceTransparency" or property == "BorderTransparency" then
					value = bounded(value, values[property] or 0, 0, 1)
				end
				if values[property] ~= value then
					values[property] = value
					changed = true
				end
			end
			if not changed then return end
		else
			theme = {}
		end
		refreshTheme()
	end

	function window.SaveConfig(_self: Window, name: string, values: ConfigValues): boolean
		if disposed or not storage or name == "" or type(values) ~= "table" then return false end
		return writeJson(storage.Files, storage.ConfigFolder .. "/" .. pathPart(name) .. ".json", values)
	end

	function window.LoadConfig(_self: Window, name: string): ConfigValues?
		if disposed or not storage or name == "" then return nil end
		return readJson(storage.Files, storage.ConfigFolder .. "/" .. pathPart(name) .. ".json")
	end

	local redrawQueued = false
	function window.SetInk(_self: Window, options: InkOptions)
		if disposed then return end
		local before = context.Ink
		local after = resolveInk(options, before)
		if after.Bend == before.Bend and after.Roughness == before.Roughness and after.Width == before.Width then return end
		context.Ink = after
		if redrawQueued then return end
		redrawQueued = true
		task.defer(function()
			redrawQueued = false
			for layer, draw in pairs(context.Redraw) do
				if layer.Parent then draw() end
			end
		end)
	end

	local function retireToast(toast: Instance)
		if not toast.Parent then return end
		local index = table.find(toasts, toast)
		if index then table.remove(toasts, index) end
		local function drop()
			if toast.Parent then toast:Destroy() end
		end
		if context.Motion then
			animate(context, toast, { GroupTransparency = 1 }, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			task.delay(0.18, drop)
		else
			drop()
		end
	end

	function window.Notify(_self: Window, options: NoticeOptions): Handle
		assert(not disposed, "Vellum: window has been destroyed")
		while #toasts >= 3 do
			local oldest = table.remove(toasts, 1)
			if oldest then retireToast(oldest) end
		end
		toastOrder += 1
		local color = toneColor(options.Tone)
		local toast: any = make("CanvasGroup", toastArea, {
			Name = "Notice",
			Size = UDim2.new(1, 0, 0, 62),
			BackgroundColor3 = "Panel",
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			GroupTransparency = 1,
			Active = true,
			LayoutOrder = toastOrder,
		}, context)
		table.insert(toasts, toast)
		hatch(context, toast, 0.94)
		ink(context, toast, true)(color, 0.33)
		diamond(context, toast, UDim2.new(0, 17, 0.5, 0), 8, color)
		textLabel(context, toast, string.upper(options.Tone or "Info"), {
			Position = UDim2.fromOffset(34, 8), Size = UDim2.new(1, -73, 0, 12),
			TextSize = 10, TextColor3 = color, ZIndex = 2,
		})
		textLabel(context, toast, options.Text, {
			Position = UDim2.fromOffset(34, 22), Size = UDim2.new(1, -76, 0, 33),
			TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 2,
		})
		local dismiss = textButton(context, toast, "\u{00D7}", {
			Name = "Dismiss", Position = UDim2.new(1, -38, 0.5, -15), Size = UDim2.fromOffset(29, 30), TextSize = 18, ZIndex = 3,
		})
		local tint = ink(context, dismiss, false, true)
		hover(dismiss, function(on) tint(color, if on then 0.05 else 0.5) end)
		dismiss.Activated:Connect(function() retireToast(toast) end)
		animate(context, toast, { GroupTransparency = 0 }, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		local duration = options.Duration or 4
		local timer: thread? = nil
		toast.Destroying:Once(function()
			if timer then task.cancel(timer); timer = nil end
			local index = table.find(toasts, toast)
			if index then table.remove(toasts, index) end
		end)
		if finite(duration) and duration > 0 then
			timer = task.delay(duration, function()
				timer = nil
				if toast.Parent then retireToast(toast) end
			end)
		end
		return handle(toast)
	end

	function window.Destroy(_self: Window)
		if disposed then return end
		clean()
		gui:Destroy()
	end

	local function buildSettings(editor: SettingsMenu, editorContext: Context): () -> ()
		local sync: { () -> () } = {}
		local function toggle(group: Container, field: string, text: string, read: () -> boolean, apply: (boolean) -> ())
			local control = group:Toggle({ Text = text, Default = read(), Callback = function(value)
				apply(value)
				savePreference(field, value)
			end })
			table.insert(sync, function() control:Set(read(), true) end)
		end
		local function slider(group: Container, field: string, options: SliderOptions, read: () -> number, apply: (number) -> ())
			options.Default = read()
			options.Callback = function(value)
				apply(value)
				savePreference(field, value)
			end
			local control = group:Slider(options)
			table.insert(sync, function() control:Set(read(), true) end)
		end
		local function refresh()
			for _, update in sync do update() end
		end

		local look = editor.Tab("Appearance")
		if storage then
			local function selectedStyle(): string
				local style = preferences.Style
				return if style == "Ink" or style == "Flat" then style else "Window default"
			end
			local control = look:Dropdown({ Text = "Style on next creation", Options = { "Window default", "Ink", "Flat" },
				Default = selectedStyle(), Callback = function(value)
					savePreference("Style", if value == "Window default" then nil else value)
				end })
			look:Label("Current style: " .. (if flat then "Flat" else "Ink") .. ". Recreate this window to switch styles.")
			table.insert(sync, function() control:Set(selectedStyle(), true) end)
		end
		local surfaces = look:Section("Surfaces")
		slider(surfaces, "SurfaceTransparency", { Text = "Surface fade", Max = 1, Step = 0.01, Hint = "Fade backgrounds, not text" },
			function() return context.Theme.SurfaceTransparency end, function(value) window:SetTheme({ SurfaceTransparency = value }) end)
		slider(surfaces, "BorderTransparency", { Text = "Border fade", Max = 1, Step = 0.01, Hint = "Fade outlines and dividers" },
			function() return context.Theme.BorderTransparency end, function(value) window:SetTheme({ BorderTransparency = value }) end)
		toggle(surfaces, "Motion", "Animations", function() return context.Motion end, function(value) context.Motion = value end)
		if not flat then
			toggle(surfaces, "Decorations", "Hatching and landscape", function() return context.Theme.Decorations end,
				function(value) window:SetTheme({ Decorations = value }) end)
			local strokes = look:Section("Ink strokes")
			slider(strokes, "InkBend", { Text = "Bend", Max = 10, Step = 0.25 },
				function() return context.Ink.Bend end, function(value) window:SetInk({ Bend = value }) end)
			slider(strokes, "InkRoughness", { Text = "Roughness", Max = 7, Step = 0.25 },
				function() return context.Ink.Roughness end, function(value) window:SetInk({ Roughness = value }) end)
			slider(strokes, "InkWidth", { Text = "Width", Min = 0.75, Max = 3, Step = 0.25, Unit = " px" },
				function() return context.Ink.Width end, function(value) window:SetInk({ Width = value }) end)
		else
			look:Label("Decorations and stroke controls are available in Ink style.")
		end

		local function setPaletteColor(field: string, hex: string?): boolean
			local color = if hex then Color3.fromHex(hex) else (initialTheme :: Properties)[field]
			local current = theme :: Properties
			savePreference(field, hex)
			if current[field] == color then return false end
			current[field] = color
			return true
		end
		table.insert(sync, buildPaletteSettings(editor.Tab("Colors"), editorContext, function(role)
			return context.Theme.Colors[role]
		end, function(field, color)
			if setPaletteColor(field, if color then color:ToHex() else nil) then refreshTheme() end
		end, function(preset)
			local changed = false
			for _, role in SETTINGS_COLORS do
				if setPaletteColor(role.Key, if preset then preset[role.Key] else nil) then changed = true end
			end
			if changed then refreshTheme() end
		end))

		local behavior = editor.Tab("Window")
		local controls = behavior:Section("Controls")
		toggle(controls, "Backdrop", "Dim the screen", function() return showBackdrop end,
			function(value) showBackdrop = value; syncBackdrop() end)
		toggle(controls, "ShowShade", "Fold button", function() return showShade end,
			function(value) showShade = value; updateChrome() end)
		toggle(controls, "Resizable", "Resize grip", function() return resizable end,
			function(value) resizable = value; updateChrome() end)
		toggle(controls, "Hints", "Hover hints", function() return context.HintsEnabled end, function(value)
			context.HintsEnabled = value
			if not value then hideHints(context) end
		end)
		local shortcutHelp = "Press a key to bind it. Esc or Backspace clears it."
		local shortcutStatus: LabelHandle
		if not hudConfig then
			local launch: ValueHandle<boolean>
			launch = controls:Toggle({ Text = "Launcher when hidden", Default = showLauncher, Callback = function(value)
				if not value and not toggleKey then
					launch:Set(true, true)
					shortcutStatus:SetText("Set a shortcut before turning off the launcher.")
					return
				end
				showLauncher = value
				updateChrome()
				savePreference("ShowLauncher", value)
				shortcutStatus:SetText(shortcutHelp)
			end })
			table.insert(sync, function() launch:Set(showLauncher, true) end)
		end
		local bind: ValueHandle<Keybind>
		bind = controls:Keybind({ Text = "Shortcut", Default = { Key = toggleKey }, Callback = function(value)
			if (value.Button and value.Button ~= Enum.UserInputType.Keyboard) or (value.Key and value.Key.Name == "Unknown") then
				bind:Set({ Key = toggleKey }, true)
				shortcutStatus:SetText("Choose a keyboard key, not a mouse button.")
				return
			end
			if not value.Key and not showLauncher and not hudConfig then
				bind:Set({ Key = toggleKey }, true)
				shortcutStatus:SetText("Turn on the launcher before clearing the shortcut.")
				return
			end
			toggleKey = value.Key
			savePreference("ToggleKey", if toggleKey then toggleKey.Name else false)
			shortcutStatus:SetText(shortcutHelp)
		end })
		shortcutStatus = controls:Label(shortcutHelp)
		table.insert(sync, function() bind:Set({ Key = toggleKey }, true); shortcutStatus:SetText(shortcutHelp) end)

		local size = behavior:Section("Size & position")
		local dimensions = size:Row({ Weights = { 1, 1 } }).Columns
		local sizeHelp = "Sizes are in pixels and are fitted to the screen."
		local sizeStatus: LabelHandle
		for index, column in dimensions do
			local width = index == 1
			local function read(): string return tostring(math.round(if width then desired.X else desired.Y)) end
			local field: ValueHandle<string>
			field = column:Input({ Text = if width then "Width (px)" else "Height (px)", Default = read(), Callback = function(value)
				local pixels = tonumber(value)
				if pixels and finite(pixels) then
					pixels = math.round(math.clamp(pixels, if width then 252 else minHeight, if width then 1800 else 1200))
					window:SetSize(if width then Vector2.new(pixels, desired.Y) else Vector2.new(desired.X, pixels))
					savePreference(if width then "WindowWidth" else "WindowHeight", pixels)
					sizeStatus:SetText(sizeHelp)
				else
					sizeStatus:SetText("Enter a numeric width or height in pixels.")
				end
				field:Set(read(), true)
			end })
			table.insert(sync, function() field:Set(read(), true) end)
		end
		sizeStatus = size:Label(sizeHelp)
		table.insert(sync, function() sizeStatus:SetText(sizeHelp) end)
		size:Button({ Text = "Center window", Callback = function()
			if hudHandle then positionWithin(hudHandle.Instance, UDim2.new(0.5, 0, 0, hudTop)) end
			positionWithin(box, defaultPosition)
		end })
		behavior:Button({ Text = "Restore window defaults", Description = "Clear overrides in every tab", Callback = function()
			table.clear(preferences)
			showLauncher, showShade, resizable = config.ShowLauncher ~= false, config.ShowShade ~= false, config.Resizable ~= false
			showBackdrop, toggleKey = config.Backdrop == true, config.ToggleKey
			context.Motion, context.HintsEnabled = config.Motion ~= false, true
			theme = table.clone(initialTheme)
			refreshTheme()
			window:SetInk(initialInk)
			window:SetSize(initialSize)
			updateChrome()
			syncBackdrop()
			scheduleSettingsSave()
			refresh()
		end })
		return refresh
	end

	local opener = settingsButton
	if opener then
		opener.Activated:Connect(function()
			local menuParent = gui.Parent
			if disposed or not menuParent or not gui.Enabled or not root.Visible or not box.Visible then return end
			local editor = settingsMenu
			if editor and editor.IsVisible() then editor.SetVisible(false); return end
			dismissPopovers(context)
			hideHints(context)
			if not editor or not editor.Instance.Parent then
				if editor then editor.Destroy() end
				local child, editorContext = createSettingsMenu(menuParent, gui.DisplayOrder + 1, opener, context)
				settingsMenu, editor = child, child
				refreshSettings = buildSettings(child, editorContext)
				child.Instance.Destroying:Once(function()
					if settingsMenu == child then settingsMenu, refreshSettings = nil, nil end
				end)
			end
			if refreshSettings then refreshSettings() end
			local current = assert(editor)
			current.Instance.Parent = menuParent
			current.Instance.DisplayOrder = gui.DisplayOrder + 1
			current.SetVisible(true)
		end)
	end

	close.Activated:Connect(function() window:SetVisible(false) end)
	if launcher then launcher.Activated:Connect(function() window:SetVisible(true) end) end
	if hudHandle then
		local button = hudHandle.Instance
		local function toggle()
			window:SetVisible(not box.Visible)
		end
		draggable(button, button, toggle)
		-- Pointer input toggles only on a tap, not after a drag. Keep gamepad activation separate.
		button.Activated:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then toggle() end
		end)
	end
	gui.Destroying:Once(clean)
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not gui.Enabled then stopGesture(); hideSettings() end
		syncBackdrop()
	end)
	table.insert(connections, UserInputService.InputBegan:Connect(function(input)
		if disposed or not gui.Enabled or UserInputService:GetFocusedTextBox() or (settingsMenu and settingsMenu.IsVisible()) then return end
		-- Ignore the engine's "processed" flag here: Tab, Backquote and arrow keys arrive
		-- processed while the camera has focus, which used to swallow those hotkeys.
		if toggleKey and input.KeyCode == toggleKey and not GuiService.MenuIsOpen then
			window:SetVisible(not box.Visible)
			return
		end
		if box.Visible then adjustSelected(context, input.KeyCode) end
	end))

	gui.Parent = parent
	syncBackdrop()
	if storage then
		local previous = savedPosition(storage, persistKey)
		if previous then box.Position = previous end
	end
	fit()
	if storage then
		table.insert(connections, box:GetPropertyChangedSignal("Position"):Connect(schedulePositionSave))
	end
	return window
end

return table.freeze(Vellum)
