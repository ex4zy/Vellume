# Vellum

A sketchy, ink-styled UI library for Roblox. Built for `LocalScript`s, it gives you a draggable window with tabs, sections and a full set of widgets, plus an animated "ink" stroke aesthetic.

## Screenshots

| Default ink theme | Copper theme |
|---|---|
| ![Vellum window with the default ink theme](screenshots/default.png) | ![Vellum window with a copper theme](screenshots/copper_theme.png) |

![Info and success notifications](screenshots/notification.png)

`default.png` and `copper_theme.png` show the `Showcase.client.luau` demo window; `notification.png` shows an info and a success toast.

## Features

- Draggable window with a resize grip, a toggle key, and an optional launcher button.
- Folding a window animates its height, while the dimmed backdrop splits at the middle and slides away to the top and bottom; unfolding brings it back from both edges to the middle.
- Window positions are saved to `vellum_layout.json` in the executor workspace and restored on rejoin (executors only).
- Tabs and sections that act as containers sharing the same widget methods; click a section header to fold it.
- Dropdowns open in a floating overlay, so a list near the bottom of a page is never clipped by its scrolling frame.
- Hover hints, window shading, and live `SetText` / `SetOptions` / `SetTone` handles.
- Widgets: `Label`, `Badge`, `Separator`, `Button`, `Toggle`/`Checkbox`, `Slider`, `Input`, `Dropdown`, `MultiDropdown`, `Keybind`, `Progress`.
- Notifications (toasts) with auto-dismiss and manual dismiss.
- Hand-drawn "ink" borders with configurable Bend / Roughness / Width.
- Live, per-window themes with custom colors, transparency, and optional textures.
- Optional `Flat` style for compact panels, with weighted rows and responsive grids.
- Keyboard/gamepad-friendly selection handling and touch drag support.
- `--!strict` Luau, typed API.

## Installation

Drop `Vellum.luau` somewhere your `LocalScript` can reach (e.g. `ReplicatedStorage`), then require it:

```luau
local Vellum = require(path.to.Vellum)
```

Or load it remotely (see `tst.luau` for a loader example).

## Quick start

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vellum = require(ReplicatedStorage:WaitForChild("Vellum"))

local window = Vellum.CreateWindow({
    Title = "My App",
    Subtitle = "v1",
    Size = Vector2.new(520, 420),
    ToggleKey = Enum.KeyCode.RightShift,
    ShowLauncher = true,
    Backdrop = true,
    Motion = true,
    Theme = { Accent = Color3.fromHex("29c5a3"), BorderTransparency = 0.25 },
})

local tab = window:Tab("Main")
local section = tab:Section("Settings", "LIVE")

section:Label("Hello from Vellum!")

local toggle = section:Toggle({
    Text = "Enable feature",
    Default = false,
    Callback = function(value)
        print("toggled:", value)
    end,
})

local slider = section:Slider({
    Text = "Volume",
    Min = 0,
    Max = 100,
    Step = 1,
    Default = 50,
    Unit = "%",
    Callback = function(value)
        print("volume:", value)
    end,
})

window:Notify({
    Text = "Loaded!",
    Tone = "Success",
    Duration = 3,
})
```

## Appearance

Use `Style = "Flat"` for rounded controls, a solid background, and a slate-and-teal palette. `"Ink"` remains the default. Set `Theme` when creating a window, or call `window:SetTheme(options)` to update its colors in place. Updates change only the fields you pass, and new widgets inherit the current theme. Call `window:SetTheme()` to restore the palette for the chosen style.

| `ThemeOptions` fields | Type | What they change |
|---|---|---|
| `Background`, `Panel`, `Inset` | `Color3` | Window gradient, raised panels, and recessed controls. |
| `Text`, `MutedText` | `Color3` | Main and secondary text. |
| `Accent`, `AccentLight` | `Color3` | Active controls, fills, and highlights. Lighter shades are derived from `Accent` when `AccentLight` is omitted. |
| `Border` | `Color3` | Base color of the hand-drawn borders and dashed dividers. Active and status outlines still use their accent or tone. |
| `Success`, `Warning` | `Color3` | Status colors for badges and notifications. |
| `SurfaceTransparency` | `number` | Fades window and widget backgrounds, shadows, and the optional backdrop without fading the text or value indicators. |
| `BorderTransparency` | `number` | Fades outlines and dashed dividers independently of the backgrounds. |
| `Decorations` | `boolean` | Set to `false` to hide hatching and the pixel landscape. Defaults to `true`. |

Both transparency settings are clamped to `0..1`: `0` retains the original transparency of each element and `1` hides the affected layer. `Ink` / `SetInk` adjust hand-drawn borders in the `"Ink"` style only.

```luau
window:SetTheme({
    Background = Color3.fromHex("101c21"),
    Panel = Color3.fromHex("20333a"),
    AccentLight = Color3.fromHex("8df4dc"),
    SurfaceTransparency = 0.2,
    Decorations = false,
})

section:Slider({
    Text = "Border transparency", Min = 0, Max = 1, Step = 0.05, Default = 0.25,
    Callback = function(value)
        window:SetTheme({ BorderTransparency = value })
    end,
})
```

## Layout persistence

When the executor provides `readfile` and `writefile`, Vellum stores the window position in `vellum_layout.json` inside the executor workspace and restores it the next time the window is created, so windows stay where you put them after a rejoin. The file keeps one entry per window under `PersistKey`, which defaults to `Title`. Restored positions are clamped to the current screen, and the file is rewritten shortly after a drag.

A draggable HUD keeps its own slot under `<PersistKey>:hud`. Pass `Persist = false` to keep a window out of the file. Plain Roblox has no file API, so persistence is skipped and nothing is written.

```luau
local window = Vellum.CreateWindow({
    Title = "My App",
    PersistKey = "my-app", -- entry name inside vellum_layout.json
    -- Persist = false,    -- disable for this window
})
```

## API

### `Vellum.CreateWindow(options?): Window`

| Option | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"vellum"` | Window title text. |
| `Subtitle` | `string` | `"SKETCH UI / 01"` | Subtitle under the title. Empty string hides it. |
| `Size` | `Vector2` | `Vector2.new(570, 470)` | Desired window size (clamped to screen). |
| `Layout` | `"Tabs"` or `"Panel"` | `"Tabs"` | `"Panel"` exposes the tabless root as `window.Content`. |
| `Style` | `"Ink"` or `"Flat"` | `"Ink"` | `"Flat"` uses rounded corners, no ink strokes, and tighter spacing. |
| `Parent` | `PlayerGui` | local player's PlayerGui | Where the ScreenGui is parented. |
| `DisplayOrder` | `number` | `20` | ScreenGui DisplayOrder. |
| `ToggleKey` | `Enum.KeyCode` | `nil` | Key that toggles window visibility. |
| `ShowLauncher` | `boolean` | `true` | Show the "open" launcher button when hidden. |
| `ShowShade` | `boolean` | `true` | Show the header button that folds the window. |
| `Resizable` | `boolean` | `true` | Show the manual resize grip. `SetSize` still works when the grip is hidden. |
| `Backdrop` | `boolean` | `false` | Dim the full screen while the window is visible and expanded. |
| `Motion` | `boolean` | `true` | Enable tweens/animations. |
| `Ink` | `InkOptions` | `{ Bend=4, Roughness=1, Width=1.25 }` | Ink stroke settings. |
| `Theme` | `ThemeOptions` | original Vellum theme | Visual settings for this window. |
| `Persist` | `boolean` | `true` when the executor has `readfile`/`writefile` | Save and restore the window position through `vellum_layout.json` in the executor workspace. |
| `PersistKey` | `string` | `Title` | Entry name for this window inside `vellum_layout.json`; use it when two windows share a title. |

`InkOptions`: `{ Bend: number?, Roughness: number?, Width: number? }`.

### `Window`

- `Tab(name): Container` — create a tab.
- `SelectTab(name)` — switch to a tab.
- `GetActiveTab(): string?`
- `SetVisible(visible: boolean)`
- `IsVisible(): boolean`
- `SetSize(size: Vector2)` — resize, keeping the top-left corner when screen space permits.
- `SetInk(options: InkOptions)`
- `SetTheme(options: ThemeOptions?)`
- `Notify(options: NoticeOptions): Handle`
- `Destroy()`

`NoticeOptions`: `{ Text: string, Tone: "Info"|"Success"|"Warning"?, Duration: number? }`. `Duration <= 0` keeps the notice until dismissed.

### `Container` (Panel Content, Tab, Section)

- `Section(title, hint?): Container` — click the header to fold it.
- `Row({ Weights, Gap? }): RowHandle` — one vertical container per weight in `row.Columns`. For example, `{3, 1}` gives three quarters of the available width to the first column. The gap defaults to 8 px.
- `Grid({ Columns, CellHeight?, MinCellWidth?, Gap? }): Container` — equal cells for buttons or cards. `Columns` is a maximum; `MinCellWidth` lets the grid wrap on small screens. Default cell height is 36 px and gap is 8 px. Set `grid.Instance.Visible = false` to collapse it.
- `Label(text, richText?): LabelHandle` — `SetText(text)` updates it in place.
- `Badge(text, tone?): BadgeHandle` — `SetText(text)`, `SetTone(tone)`.
- `Separator(): Handle`
- `Button(options): ButtonHandle`
- `Toggle(options): ValueHandle<boolean>`
- `Slider(options): ValueHandle<number>`
- `Input(options): ValueHandle<string>`
- `Dropdown(options): DropdownHandle` — `SetOptions(list, default?)` rebuilds the list.
- `MultiDropdown(options): MultiDropdownHandle` — `Get()`/`Set()` use `{string}` lists with checkmarks.
- `Keybind(options): ValueHandle<Keybind>` — captures the next key or mouse button; Escape/Backspace clears it.
- `Progress(options): ValueHandle<number>`
- `Destroy()`

### Widgets

**Button** — `ButtonOptions`: `{ Text, Description?, Variant: "Default"|"Primary"|"Ghost"?, Disabled?, Selected?, Hint?, RichText?, Callback? }`. `Description` adds a second line, and `Selected` gives the button an accent fill. Handle: `SetText(string)`, `SetSelected(boolean)`, `SetDisabled(boolean)`, `Destroy()`.

**Toggle** — `ToggleOptions`: `{ Text, Default?, Checkbox?, Hint?, Callback? }`. Returns `ValueHandle<boolean>`.

**Slider** — `SliderOptions`: `{ Text, Min?, Max?, Step?, Default?, Unit?, Variant: "Normal"|"Hairline"|"Chunky"?, Hint?, Callback? }`. Returns `ValueHandle<number>`.

**Input** — `InputOptions`: `{ Text?, Default?, Placeholder?, Multiline?, Hint?, Callback?, OnSubmit? }`. Omit `Text` for a field without a label. `Callback` runs when the value changes on commit; `OnSubmit(value)` runs on Enter, including when the value hasn't changed. Returns `ValueHandle<string>`.

**Dropdown** — `DropdownOptions`: `{ Text, Options: {string}, Default?, Placeholder?, Hint?, Callback? }`. `Set(nil)` clears. The list opens in an overlay above the window content, on top of a click-catcher, and closes on outside click, page scroll, tab change or hide. Returns `DropdownHandle`: `Get`, `Set(value, silent?)`, `SetOptions(list, default?)`, `Destroy`.

**MultiDropdown** — `MultiDropdownOptions`: `{ Text, Options: {string}, Default: {string}?, Placeholder?, Hint?, Callback? }`. Options show a checkmark and stay open while picking. Returns `MultiDropdownHandle`: `Get(): {string}`, `Set(list, silent?)`, `SetOptions(list, default?)`, `Destroy`.

**Keybind** — `KeybindOptions`: `{ Text, Default: Keybind?, Hint?, Callback? }` where `Keybind = { Key: Enum.KeyCode?, Button: Enum.UserInputType? }`. Click the field, then press a key or mouse button. Escape or Backspace clears the bind. Returns `ValueHandle<Keybind>`.

**Progress** — `ProgressOptions`: `{ Text, Default? }`. Value is 0..100. Returns `ValueHandle<number>`.

### `ValueHandle<T>`

- `Get(): T`
- `Set(value, silent?)` — calls `Callback` unless `silent` is true.
- `Instance: GuiObject`
- `Destroy()`

## Notes

- All `CreateWindow` calls must run on the client (`RunService:IsClient()`).
- Widgets report value changes through their `Callback`; `Set(value, true)` suppresses the callback.
- Slider reports changes while dragging; Input commits on focus loss, hide, tab change and destroy.
- `Progress:Set(value, true)` jumps without animating, matching the other `silent` setters.
- The backdrop is drawn as two half-height halves so it can split at the center; it is skipped when `Motion = false` and instead disappears instantly on fold.
- The HUD position is saved separately under `<PersistKey>:hud` and the window follows the HUD when it is dragged.
- The header `-` button folds the window down to its title bar; drag the bottom-right corner to resize.

---

# Vellum (Русский)

Инк-стилизованная UI-библиотека для Roblox. Работает в `LocalScript`, даёт перетаскиваемое окно с вкладками, секциями и набором виджетов, плюс анимированный стиль «рукописных» рамок.

## Скриншоты

| Стандартная ink-тема | Медная тема |
|---|---|
| ![Окно Vellum в стандартной ink-теме](screenshots/default.png) | ![Окно Vellum в медной теме](screenshots/copper_theme.png) |

![Уведомления Info и Success](screenshots/notification.png)

`default.png` и `copper_theme.png` — демо-окно из `Showcase.client.luau`, `notification.png` — уведомления Info и Success.

## Возможности

- Перетаскиваемое окно с изменением размера, клавишей переключения видимости и опциональной кнопкой открытия.
- Сворачивание анимирует высоту окна, а затемнённый фон расходится из середины вверх и вниз; при разворачивании он сходится от верха и низа к середине.
- Положение окон сохраняется в `vellum_layout.json` в воркспейсе екзекютора и восстанавливается после перезахода (только в екзекюторах).
- Вкладки и секции — контейнеры с одинаковыми методами виджетов; клик по заголовку секции сворачивает её.
- Выпадающие списки открываются в плавающем слое, поэтому список внизу страницы не обрезается прокруткой.
- Подсказки при наведении, сворачивание окна и методы `SetText` / `SetOptions` / `SetTone`.
- Виджеты: `Label`, `Badge`, `Separator`, `Button`, `Toggle`/`Checkbox`, `Slider`, `Input`, `Dropdown`, `MultiDropdown`, `Keybind`, `Progress`.
- Уведомления (toast) с авто-закрытием и ручным закрытием.
- «Рукописные» рамки с настраиваемыми Bend / Roughness / Width.
- Темы для каждого окна: цвета, прозрачность и отключаемые текстуры с обновлением на лету.
- Компактный стиль `Flat`, горизонтальные ряды с заданными пропорциями и адаптивные сетки.
- Поддержка клавиатуры/геймпада и перетаскивания на тач-устройствах.
- `--!strict` Luau, типизированный API.

## Установка

Положите `Vellum.luau` туда, где его достанет `LocalScript` (например, `ReplicatedStorage`), и подключите:

```luau
local Vellum = require(path.to.Vellum)
```

Либо загрузите удалённо (пример загрузчика — в `tst.luau`).

## Быстрый старт

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vellum = require(ReplicatedStorage:WaitForChild("Vellum"))

local window = Vellum.CreateWindow({
    Title = "My App",
    Subtitle = "v1",
    Size = Vector2.new(520, 420),
    ToggleKey = Enum.KeyCode.RightShift,
    ShowLauncher = true,
    Backdrop = true,
    Motion = true,
    Theme = { Accent = Color3.fromHex("29c5a3"), BorderTransparency = 0.25 },
})

local tab = window:Tab("Main")
local section = tab:Section("Settings", "LIVE")

section:Label("Hello from Vellum!")

local toggle = section:Toggle({
    Text = "Enable feature",
    Default = false,
    Callback = function(value)
        print("toggled:", value)
    end,
})

local slider = section:Slider({
    Text = "Volume",
    Min = 0,
    Max = 100,
    Step = 1,
    Default = 50,
    Unit = "%",
    Callback = function(value)
        print("volume:", value)
    end,
})

window:Notify({
    Text = "Loaded!",
    Tone = "Success",
    Duration = 3,
})
```

## Оформление

`Style = "Flat"` включает сплошной тёмный фон, скругления и бирюзовые акценты. По умолчанию используется `"Ink"`. Задайте `Theme` при создании окна или вызовите `window:SetTheme(options)`, чтобы изменить цвета на лету. Меняются только переданные поля; новые виджеты используют текущую тему окна. `window:SetTheme()` возвращает палитру выбранного стиля.

| Поля `ThemeOptions` | Тип | Что меняют |
|---|---|---|
| `Background`, `Panel`, `Inset` | `Color3` | Градиент окна, подложки панелей и фон полей ввода. |
| `Text`, `MutedText` | `Color3` | Основной и приглушённый текст. |
| `Accent`, `AccentLight` | `Color3` | Активные элементы, заливки и блики. Без `AccentLight` светлые оттенки рассчитываются из `Accent`. |
| `Border` | `Color3` | Базовый цвет рукописных рамок и пунктирных разделителей. Активные рамки и рамки со статусом используют свои оттенки. |
| `Success`, `Warning` | `Color3` | Цвета статусов для бейджей и уведомлений. |
| `SurfaceTransparency` | `number` | Прозрачность подложек окна и виджетов, тени и фона за окном. Не скрывает текст или индикаторы значений. |
| `BorderTransparency` | `number` | Прозрачность рамок и пунктирных разделителей независимо от подложек. |
| `Decorations` | `boolean` | `false` скрывает штриховку и пиксельный пейзаж. По умолчанию `true`. |

Оба параметра прозрачности ограничены диапазоном `0..1`: `0` сохраняет исходную прозрачность элементов, `1` скрывает соответствующий слой. `Ink` / `SetInk` настраивают рукописные рамки только в стиле `"Ink"`.

```luau
window:SetTheme({
    Background = Color3.fromHex("101c21"),
    Panel = Color3.fromHex("20333a"),
    AccentLight = Color3.fromHex("8df4dc"),
    SurfaceTransparency = 0.2,
    Decorations = false,
})

section:Slider({
    Text = "Border transparency", Min = 0, Max = 1, Step = 0.05, Default = 0.25,
    Callback = function(value)
        window:SetTheme({ BorderTransparency = value })
    end,
})
```

## Компактная панель

Пример для `LocalScript`: поле рядом с кнопкой `SET`, сетка переключателей 2×2 и раскрываемый список двухстрочных карточек. Карточки здесь используют демонстрационные данные.

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vellum = require(ReplicatedStorage:WaitForChild("Vellum"))

local closedSize, openSize = Vector2.new(282, 248), Vector2.new(438, 350)
local window = Vellum.CreateWindow({
    Title = "Profile panel", Layout = "Panel", Style = "Flat", Size = closedSize,
    ShowShade = false, Resizable = false, Persist = false,
})
local panel = assert(window.Content)
local status: Vellum.LabelHandle
local cards: { [string]: Vellum.ButtonHandle } = {}
local function apply(text: string)
    for profile, card in pairs(cards) do card:SetSelected(profile == text) end
    status:SetText(if text == "" then "No profile selected" else "Profile: " .. text)
end

local form = panel:Row({ Weights = {3, 1} })
local field = form.Columns[1]:Input({ Placeholder = "Profile", OnSubmit = apply })
form.Columns[2]:Button({ Text = "SET", Variant = "Primary", Callback = function() apply(field:Get()) end })

local modes = panel:Grid({ Columns = 2, CellHeight = 34, Gap = 6 })
local modeButtons: { [string]: Vellum.ButtonHandle } = {}
for _, name in ipairs({"OVERVIEW", "DETAILS", "NOTES", "HISTORY"}) do
    modeButtons[name] = modes:Button({ Text = name, Selected = name == "OVERVIEW", Callback = function()
        for mode, button in pairs(modeButtons) do button:SetSelected(mode == name) end
        status:SetText("View: " .. name)
    end })
end

local actions = panel:Row({ Weights = {1, 2} })
actions.Columns[1]:Button({ Text = "CLEAR", Callback = function() field:Set("", true); apply("") end })
local roster: Vellum.Container
local toggle: Vellum.ButtonHandle
toggle = actions.Columns[2]:Button({ Text = "PROFILES", Callback = function()
    local open = not roster.Instance.Visible
    roster.Instance.Visible = open
    toggle:SetSelected(open)
    toggle:SetText(if open then "CLOSE PROFILES" else "PROFILES")
    window:SetSize(if open then openSize else closedSize)
end })
status = panel:Label("Select a profile")
roster = panel:Grid({ Columns = 4, CellHeight = 38, MinCellWidth = 96, Gap = 6 })
roster.Instance.Visible = false

for _, name in ipairs({"Mira", "Nora", "Rowan", "Vale", "Aster", "Iris"}) do
    cards[name] = roster:Button({ Text = name, Description = "@" .. string.lower(name), Callback = function()
        field:Set(name, true)
        apply(name)
    end })
end
```

## Сохранение раскладки

Если екзекютор даёт `readfile` и `writefile`, Vellum сохраняет положение окна в `vellum_layout.json` в воркспейсе екзекютора и восстанавливает его при следующем создании окна — после перезахода окна остаются там, куда их поставили. В файле одна запись на окно под ключом `PersistKey` (по умолчанию — `Title`). Восстановленное положение ограничивается текущим экраном, а файл перезаписывается вскоре после перетаскивания.

Перетаскиваемый HUD хранит свою позицию под ключом `<PersistKey>:hud`. `Persist = false` исключает окно из файла. В обычном Roblox файлового API нет, поэтому сохранение просто пропускается.

```luau
local window = Vellum.CreateWindow({
    Title = "My App",
    PersistKey = "my-app", -- имя записи в vellum_layout.json
    -- Persist = false,    -- отключить для этого окна
})
```

## API

### `Vellum.CreateWindow(options?): Window`

| Опция | Тип | По умолчанию | Описание |
|---|---|---|---|
| `Title` | `string` | `"vellum"` | Заголовок окна. |
| `Subtitle` | `string` | `"SKETCH UI / 01"` | Подзаголовок. Пустая строка скрывает. |
| `Size` | `Vector2` | `Vector2.new(570, 470)` | Желаемый размер (ограничивается экраном). |
| `Layout` | `"Tabs"` или `"Panel"` | `"Tabs"` | У окна без вкладок виджеты добавляются в `window.Content`. |
| `Style` | `"Ink"` или `"Flat"` | `"Ink"` | `"Flat"` включает скругления, сплошные заливки и компактные отступы. |
| `Parent` | `PlayerGui` | PlayerGui локального игрока | Куда прикрепляется ScreenGui. |
| `DisplayOrder` | `number` | `20` | DisplayOrder ScreenGui. |
| `ToggleKey` | `Enum.KeyCode` | `nil` | Клавиша переключения видимости. |
| `ShowLauncher` | `boolean` | `true` | Показывать кнопку открытия при скрытом окне. |
| `ShowShade` | `boolean` | `true` | Показывать кнопку сворачивания окна в заголовок. |
| `Resizable` | `boolean` | `true` | Показывать ручку изменения размера. `SetSize` работает и без неё. |
| `Backdrop` | `boolean` | `false` | Затемняет весь экран, пока окно видно и не свёрнуто. |
| `Motion` | `boolean` | `true` | Включить анимации. |
| `Ink` | `InkOptions` | `{ Bend=4, Roughness=1, Width=1.25 }` | Настройки штриха. |
| `Theme` | `ThemeOptions` | исходная тема Vellum | Настройки оформления этого окна. |
| `Persist` | `boolean` | `true`, если в екзекюторе есть `readfile`/`writefile` | Сохраняет и восстанавливает положение окна через `vellum_layout.json` в воркспейсе екзекютора. |
| `PersistKey` | `string` | `Title` | Имя записи этого окна в `vellum_layout.json`; нужно, если заголовки окон совпадают. |

`InkOptions`: `{ Bend: number?, Roughness: number?, Width: number? }`.

### `Window`

- `Tab(name): Container` — создать вкладку.
- `SelectTab(name)` — переключить вкладку.
- `GetActiveTab(): string?`
- `SetVisible(visible: boolean)`
- `IsVisible(): boolean`
- `SetSize(size: Vector2)` — меняет размер, сохраняя верхний левый угол, если позволяет экран.
- `SetInk(options: InkOptions)`
- `SetTheme(options: ThemeOptions?)`
- `Notify(options: NoticeOptions): Handle`
- `Destroy()`

`NoticeOptions`: `{ Text: string, Tone: "Info"|"Success"|"Warning"?, Duration: number? }`. `Duration <= 0` держит уведомление до ручного закрытия.

### `Container` (Panel Content, Tab, Section)

- `Section(title, hint?): Container` — клик по заголовку сворачивает секцию.
- `Row({ Weights, Gap? }): RowHandle` — горизонтальный ряд; `row.Columns` содержит контейнеры в порядке весов. Например, `{3, 1}` даёт первому контейнеру три четверти доступной ширины. Отступ по умолчанию 8 px.
- `Grid({ Columns, CellHeight?, MinCellWidth?, Gap? }): Container` — сетка с одинаковыми ячейками. `Columns` задаёт максимум колонок, `MinCellWidth` уменьшает их число на узкой панели. Высота ячейки по умолчанию 36 px, отступ 8 px. `grid.Instance.Visible = false` сворачивает сетку.
- `Label(text, richText?): LabelHandle` — `SetText(text)` обновляет текст на месте.
- `Badge(text, tone?): BadgeHandle` — `SetText(text)`, `SetTone(tone)`.
- `Separator(): Handle`
- `Button(options): ButtonHandle`
- `Toggle(options): ValueHandle<boolean>`
- `Slider(options): ValueHandle<number>`
- `Input(options): ValueHandle<string>`
- `Dropdown(options): DropdownHandle` — `SetOptions(list, default?)` пересобирает список.
- `MultiDropdown(options): MultiDropdownHandle` — `Get()`/`Set()` работают со списком `{string}` и галочками.
- `Keybind(options): ValueHandle<Keybind>` — ловит следующую клавишу или кнопку мыши; Escape/Backspace очищает бинд.
- `Progress(options): ValueHandle<number>`
- `Destroy()`

### Виджеты

**Button** — `ButtonOptions`: `{ Text, Description?, Variant: "Default"|"Primary"|"Ghost"?, Disabled?, Selected?, Hint?, RichText?, Callback? }`. `Description` добавляет вторую строку, `Selected` включает акцентную заливку. Методы: `SetText(string)`, `SetSelected(boolean)`, `SetDisabled(boolean)`, `Destroy()`.

**Toggle** — `ToggleOptions`: `{ Text, Default?, Checkbox?, Hint?, Callback? }`. Возвращает `ValueHandle<boolean>`.

**Slider** — `SliderOptions`: `{ Text, Min?, Max?, Step?, Default?, Unit?, Variant: "Normal"|"Hairline"|"Chunky"?, Hint?, Callback? }`. Возвращает `ValueHandle<number>`.

**Input** — `InputOptions`: `{ Text?, Default?, Placeholder?, Multiline?, Hint?, Callback?, OnSubmit? }`. Если не указать `Text`, поле отображается без подписи. `Callback` вызывается при подтверждении изменённого значения, `OnSubmit(value)` по Enter, даже если значение не изменилось. Возвращает `ValueHandle<string>`.

**Dropdown** — `DropdownOptions`: `{ Text, Options: {string}, Default?, Placeholder?, Hint?, Callback? }`. `Set(nil)` очищает. Список рисуется в оверлее поверх содержимого окна, на слое-перехватчике кликов, и закрывается по клику снаружи, прокрутке страницы, смене вкладки или скрытию окна. Возвращает `DropdownHandle`: `Get`, `Set(value, silent?)`, `SetOptions(list, default?)`, `Destroy`.

**MultiDropdown** — `MultiDropdownOptions`: `{ Text, Options: {string}, Default: {string}?, Placeholder?, Hint?, Callback? }`. Пункты отмечаются галочкой, список остаётся открытым. Возвращает `MultiDropdownHandle`: `Get(): {string}`, `Set(list, silent?)`, `SetOptions(list, default?)`, `Destroy`.

**Keybind** — `KeybindOptions`: `{ Text, Default: Keybind?, Hint?, Callback? }`, где `Keybind = { Key: Enum.KeyCode?, Button: Enum.UserInputType? }`. Нажмите на поле и введите клавишу или кнопку мыши. Escape или Backspace очищает бинд. Возвращает `ValueHandle<Keybind>`.

**Progress** — `ProgressOptions`: `{ Text, Default? }`. Значение 0..100. Возвращает `ValueHandle<number>`.

### `ValueHandle<T>`

- `Get(): T`
- `Set(value, silent?)` — вызывает `Callback`, если `silent` не `true`.
- `Instance: GuiObject`
- `Destroy()`

## Примечания

- Все вызовы `CreateWindow` должны выполняться на клиенте (`RunService:IsClient()`).
- Виджеты сообщают об изменениях через `Callback`; `Set(value, true)` подавляет вызов.
- Слайдер сообщает об изменениях во время перетаскивания; Input коммитит по потере фокуса, скрытии, смене вкладки и уничтожении.
- `Progress:Set(value, true)` перескакивает без анимации, как и остальные `silent`-сеттеры.
- Фон за окном состоит из двух половин, поэтому расходится из середины; при `Motion = false` он просто исчезает при сворачивании.
- Положение HUD сохраняется отдельно под ключом `<PersistKey>:hud`, а окно следует за перетащенным HUD.
- Кнопка `-` в заголовке сворачивает окно до полосы заголовка; размер меняется перетаскиванием правого нижнего угла.
