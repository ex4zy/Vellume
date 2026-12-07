--!strict
-- LocalScript in StarterPlayerScripts; require Vellum from ReplicatedStorage.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
assert(ReplicatedStorage:WaitForChild("Vellum", 10), "Vellum Atlas requires the Vellum ModuleScript in ReplicatedStorage")
local Vellum = require(ReplicatedStorage.Vellum)

local BASE_INK = { Bend = 4, Roughness = 1, Width = 1.25 }
local TONES: { Vellum.Tone } = { "Info", "Success", "Warning" }

local window = Vellum.CreateWindow({
	Title = "VELLUM",
	Subtitle = "ATLAS / API LAB",
	Layout = "Tabs",
	Size = Vector2.new(580, 540),
	ToggleKey = Enum.KeyCode.RightShift,
	ShowLauncher = true,
	Backdrop = true,
	Ink = BASE_INK,
	Persist = false,
})
window.Instance.Name = "VellumAtlas"

local function action(container: Vellum.Container, text: string, callback: () -> ())
	container:Button({ Text = text, Callback = callback })
end

local function describeBind(bind: Vellum.Keybind): string
	if bind.Key then return bind.Key.Name end
	if bind.Button then return bind.Button.Name end
	return "unbound"
end

local start = window:Tab("Start")
local controls = window:Tab("Controls")
local style = window:Tab("Style")
local lifecycle = window:Tab("Lifecycle")

local guide = start:Section("Field guide", "ATLAS")
guide:Label("<b>Vellum Atlas</b> / Try the controls, edit the ink live, or open a disposable panel.", true)
guide:Label("Drag the header to move, drag the corner to resize, and click a section header to fold it. RightShift hides or opens Atlas.")

guide:Label("Custom(32) / Three native Roblox TextLabels:")
local swatches = guide:Custom(32)
for index, swatch in ipairs({
	{ Text = "01 / INK", Color = "3b2855" },
	{ Text = "02 / MOSS", Color = "245044" },
	{ Text = "03 / WAX", Color = "6b3f32" },
}) do
	local chip = Instance.new("TextLabel")
	chip.Position = UDim2.fromScale((index - 1) / 3, 0)
	chip.Size = UDim2.new(1 / 3, -4, 1, 0)
	chip.BackgroundColor3 = Color3.fromHex(swatch.Color)
	chip.BorderSizePixel = 0
	chip.Font = Enum.Font.Code
	chip.TextColor3 = Color3.fromHex("fff3e3")
	chip.TextSize = 11
	chip.Text = swatch.Text
	chip.Parent = swatches
end

local samples = start:Section("Readouts", "LIVE")
local badge = samples:Badge("TONE / INFO", "Info")
local readout = samples:Label("Inspect the window to read its active tab and visibility.")
local toneIndex = 1
action(samples, "Cycle badge tone", function()
	toneIndex = toneIndex % #TONES + 1
	local tone = TONES[toneIndex]
	badge:SetText("TONE / " .. string.upper(tone))
	badge:SetTone(tone :: Vellum.Tone)
end)
action(samples, "Inspect window", function()
	readout:SetText(string.format("GetActiveTab(): %s\nIsVisible(): %s",
		window:GetActiveTab() or "none", tostring(window:IsVisible())))
end)
samples:Separator()
action(samples, "Go to Controls", function()
	window:SelectTab("Controls")
end)

local switches = controls:Section("Buttons & toggles", "01")
local stampStatus = switches:Label("Unlock the stamp to try its callback.")
local stampToast = switches:Toggle({ Text = "Toast on stamp", Default = true, Checkbox = true })
local stampCount = 0
local stamp = switches:Button({
	Text = "<b>Stamp</b> / Primary",
	Variant = "Primary",
	Disabled = true,
	RichText = true,
	Hint = "Run the button callback",
	Callback = function()
		stampCount += 1
		stampStatus:SetText("Button callback #" .. stampCount)
		if stampToast:Get() then
			window:Notify({ Text = "Stamped this page.", Tone = "Success", Duration = 2 })
		end
	end,
})
local unlocked = switches:Toggle({
	Text = "Unlock stamp",
	Hint = "Calls Button:SetDisabled()",
	Callback = function(enabled)
		stamp:SetDisabled(not enabled)
		stampStatus:SetText(if enabled then "Stamp unlocked." else "Stamp locked.")
	end,
})
switches:Button({
	Text = "Reset switches / Ghost",
	Variant = "Ghost",
	Callback = function()
		stampToast:Set(true, true)
		unlocked:Set(false)
	end,
})

local meters = controls:Section("Slider & progress", "02")
local meterStatus = meters:Label("Try the two setters and compare this callback readout.")
local progress = meters:Progress({ Text = "Preview fill", Default = 25 })
local level = meters:Slider({
	Text = "Fill / Normal", Min = 0, Max = 100, Step = 5, Default = 25, Unit = "%", Variant = "Normal",
	Hint = "Drag, or select and use the arrow keys",
	Callback = function(value)
		progress:Set(value)
		meterStatus:SetText(string.format("Last slider callback: %d%%", value))
	end,
})
action(meters, "Advance 25% / Set", function()
	local nextValue = progress:Get() + 25
	level:Set(if nextValue > 100 then 0 else nextValue)
end)
action(meters, "Silent reset / Set(25, true)", function()
	level:Set(25, true)
	progress:Set(level:Get(), true)
end)

local fields = controls:Section("Text & binding", "03")
local fieldStatus = fields:Label("Inputs commit on focus loss. Use Escape or Backspace while capturing to clear the keybind.")
local title = fields:Input({
	Text = "Title / single line", Placeholder = "Type a title, then press Enter",
	Callback = function(value)
		fieldStatus:SetText(string.format("Title committed: %d characters", utf8.len(value) or #value))
	end,
})
local note = fields:Input({
	Text = "Notes / multiline", Default = "Field notes\nSecond line", Placeholder = "Write a note", Multiline = true,
	Callback = function(value)
		fieldStatus:SetText(string.format("Note committed: %d characters", utf8.len(value) or #value))
	end,
})
local binding = fields:Keybind({
	Text = "Keybind", Default = { Key = Enum.KeyCode.K }, Hint = "Captures a key or mouse button; does not register a shortcut",
	Callback = function(value)
		fieldStatus:SetText("Keybind callback: " .. describeBind(value))
	end,
})
action(fields, "Write sample values / Set", function()
	title:Set("Atlas entry", true)
	note:Set("Ink sample\nNew line", true)
	binding:Set({ Button = Enum.UserInputType.MouseButton2 }, true)
	fieldStatus:SetText(string.format("Get(): %s / %d chars / %s", title:Get(), #note:Get(), describeBind(binding:Get())))
end)

local lists = controls:Section("Selection lists", "04")
local listStatus = lists:Label("Pick one or several entries. The multi-select menu stays open while picking.")
local materials = { "Paper", "Ink", "Wax" }
local pigments = { "Slate", "Moss", "Amber", "Sand", "Rust", "Clay", "Smoke" }
local single = lists:Dropdown({
	Text = "Dropdown", Options = materials, Default = "Paper", Placeholder = "Nothing selected",
	Callback = function(value)
		listStatus:SetText("Dropdown callback: " .. (value or "none"))
	end,
})
local multi = lists:MultiDropdown({
	Text = "MultiDropdown", Options = materials, Default = { "Ink", "Wax" }, Placeholder = "Nothing selected",
	Callback = function(values)
		listStatus:SetText("MultiDropdown callback: [" .. table.concat(values, ", ") .. "]")
	end,
})
local function showPicks()
	listStatus:SetText(string.format("Get(): %s / [%s]", single:Get() or "none", table.concat(multi:Get(), ", ")))
end
local otherList = false
action(lists, "Swap lists / SetOptions", function()
	otherList = not otherList
	local options = if otherList then pigments else materials
	single:SetOptions(options, options[1])
	multi:SetOptions(options, { options[2], options[#options] })
	showPicks()
end)
action(lists, "Clear picks / Set", function()
	single:Set(nil, true)
	multi:Set({}, true)
	showPicks()
end)

local paper = style:Section("Paper", "THEME")
paper:Label("SetTheme updates the open window without rebuilding its controls.")
paper:Badge("SUCCESS", "Success")
paper:Badge("WARNING", "Warning")
action(paper, "Apply Moss palette", function()
	window:SetTheme({
		Background = Color3.fromHex("0d1918"), Panel = Color3.fromHex("152a26"), Inset = Color3.fromHex("0b1716"),
		Text = Color3.fromHex("ebfaf0"), MutedText = Color3.fromHex("b0cbc3"), Border = Color3.fromHex("90c5b4"),
		Accent = Color3.fromHex("3b9c83"), AccentLight = Color3.fromHex("b3f6d8"),
		Success = Color3.fromHex("b4ef95"), Warning = Color3.fromHex("f6bd7a"),
	})
end)
local decorations = paper:Toggle({
	Text = "Hatching & landscape", Default = true,
	Callback = function(value) window:SetTheme({ Decorations = value }) end,
})
local surface = paper:Slider({
	Text = "Surface fade", Max = 1, Step = 0.05, Variant = "Hairline",
	Callback = function(value) window:SetTheme({ SurfaceTransparency = value }) end,
})
local border = paper:Slider({
	Text = "Border fade", Max = 1, Step = 0.05, Variant = "Chunky",
	Callback = function(value) window:SetTheme({ BorderTransparency = value }) end,
})
action(paper, "Restore theme / SetTheme()", function()
	window:SetTheme()
	decorations:Set(true, true)
	surface:Set(0, true)
	border:Set(0, true)
end)

local ink = style:Section("Ink", "STROKES")
ink:Label("Change the shape and width of the hand-drawn borders.")
local bend = ink:Slider({
	Text = "Bend", Max = 10, Step = 0.5, Default = BASE_INK.Bend,
	Callback = function(value) window:SetInk({ Bend = value }) end,
})
local roughness = ink:Slider({
	Text = "Roughness", Max = 7, Step = 0.25, Default = BASE_INK.Roughness,
	Callback = function(value) window:SetInk({ Roughness = value }) end,
})
local width = ink:Slider({
	Text = "Width", Min = 0.75, Max = 3, Step = 0.25, Default = BASE_INK.Width, Unit = " px",
	Callback = function(value) window:SetInk({ Width = value }) end,
})
action(ink, "Restore ink / SetInk", function()
	bend:Set(BASE_INK.Bend, true)
	roughness:Set(BASE_INK.Roughness, true)
	width:Set(BASE_INK.Width, true)
	window:SetInk(BASE_INK)
end)

local windows = lifecycle:Section("Windows", "HUD")
windows:Label("Atlas uses tabs. The second window uses Panel layout and starts hidden behind its draggable HUD.")
local panel: Vellum.Window? = nil
action(windows, "Create / show HUD panel", function()
	local existing = panel
	if existing and existing.Instance.Parent then
		existing:SetVisible(true)
		return
	end
	local sample = Vellum.CreateWindow({
		Title = "HUD PANEL",
		Layout = "Panel",
		StartVisible = false,
		Size = Vector2.new(344, 268),
		DisplayOrder = 21,
		HUD = { Title = "ATLAS", Text = "<b>HUD</b> / tap to toggle", RichText = true, Size = Vector2.new(276, 40) },
		Motion = false,
		Persist = false,
	})
	panel = sample
	sample.Instance.Name = "VellumAtlasPanel"
	local content = assert(sample.Content)
	local hud = assert(sample.HUD)
	local edits = 0
	content:Label("<b>Window.Content</b> is the root container. Tap or drag the HUD above this panel.", true)
	action(content, "Edit HUD text / SetText", function()
		edits += 1
		hud:SetText(string.format("<b>%s</b> / edit %d", hud.Instance.ClassName, edits))
	end)
	action(content, "Hide panel / SetVisible", function()
		sample:SetVisible(false)
		hud:SetText("IsVisible(): " .. tostring(sample:IsVisible()))
	end)
	action(content, "Destroy panel", function()
		sample:Destroy()
		panel = nil
	end)
	window:Notify({ Text = "The panel starts hidden. Tap the ATLAS HUD at the top to open it.", Tone = "Info", Duration = 4 })
end)
action(windows, "Hide Atlas / SetVisible", function()
	window:SetVisible(false)
end)

local notices = lifecycle:Section("Notices", "TOASTS")
notices:Label("Timed notices dismiss themselves. Pin a notice to skip the timer, then dismiss or destroy it.")
for _, tone in ipairs(TONES) do
	action(notices, "Notify / " .. tone, function()
		window:Notify({ Text = "Timed " .. tone .. " notice.", Tone = tone :: Vellum.Tone, Duration = 2.5 })
	end)
end
local pinned: Vellum.Handle? = nil
action(notices, "Pin notice / Duration = 0", function()
	local existing = pinned
	if existing and existing.Instance.Parent then return end
	pinned = window:Notify({ Text = "Pinned notice. Dismiss it here or use Destroy notice.", Tone = "Info", Duration = 0 })
end)
action(notices, "Destroy notice", function()
	local existing = pinned
	if existing and existing.Instance.Parent then existing:Destroy() end
	pinned = nil
end)

local cleanup = lifecycle:Section("Cleanup", "HANDLES")
cleanup:Label("Try Destroy on widget handles, a section, and a tab without closing Atlas.")
local scratch: Vellum.Container? = nil
action(cleanup, "Open disposable tab", function()
	if not scratch then
		local tab = window:Tab("Scratch")
		scratch = tab
		local status = tab:Label("Remove the disposable widgets or their entire section.")
		local commands = tab:Section("Commands")
		local items = tab:Section("Disposable widgets")
		local label = items:Label("Sample label")
		local marker = items:Badge("TEMPORARY", "Warning")
		local divider = items:Separator()
		local button = items:Button({ Text = "Sample button", Disabled = true })
		local value = items:Progress({ Text = "Sample progress", Default = 50 })
		local pick = items:Dropdown({ Text = "Sample dropdown", Options = materials })
		local picks = items:MultiDropdown({ Text = "Sample multi-select", Options = materials })
		action(commands, "Destroy widgets", function()
			if not label.Instance.Parent then return end
			label:Destroy()
			marker:Destroy()
			divider:Destroy()
			button:Destroy()
			value:Destroy()
			pick:Destroy()
			picks:Destroy()
			status:SetText("Widget handles destroyed. The " .. items.Instance.ClassName .. " section remains.")
		end)
		action(commands, "Destroy section", function()
			if not items.Instance.Parent then return end
			items:Destroy()
			status:SetText("Section destroyed. The Scratch tab remains.")
		end)
		action(commands, "Destroy tab", function()
			tab:Destroy()
			scratch = nil
		end)
	end
	window:SelectTab("Scratch")
end)
