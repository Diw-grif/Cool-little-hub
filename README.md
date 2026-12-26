# Boll UI Gen 3 — v6.3.24

[English](#english) | [Русский](#русский)

---

## English

### 1. Loading
Put `Boll_UI_Gen3_v6.3.24.lua` into your injector's `workspace` folder.

```lua
getgenv().BollUI_NoAutoStart = true -- remove to get the default window
local BollUI = loadstring(readfile("Boll_UI_Gen3_v6.3.24.lua"))()
```

### 2. Window
```lua
local Window = BollUI:CreateWindow({
    Title = "My Panel",
    Subtitle = "v1.0",
    Theme = "Midnight",   -- Midnight, Crimson, Aurora
    SplashDuration = 3,   -- 1.5..12, or Splash = false
})
```

### 3. Tabs and sections
```lua
local Tab = Window:CreateTab("Settings", "⚙")
local Section = Tab:CreateSection("General")
```

### 4. Elements
```lua
Section:CreateButton({Name = "Click me", Callback = function()
    BollUI:Notify("Boll UI", "Clicked!", 3)
end})

Section:CreateToggle({Id = "sound", Name = "Sound", Default = true,
    Callback = function(on) print(on) end})

Section:CreateSlider({Id = "volume", Name = "Volume", Min = 0, Max = 100, Default = 50,
    Callback = function(v) print(v) end})

Section:CreateDropdown({Id = "mode", Name = "Mode", Options = {"Easy", "Hard"}, Default = "Easy",
    Callback = function(v) print(v) end})

Section:CreateMultiDropdown({Name = "Items", Options = {"A", "B", "C"}, Default = {"A"},
    Callback = function(list) print(table.concat(list, ", ")) end})

Section:CreateTextbox({Name = "Nickname", Placeholder = "Type...",
    Callback = function(text) print(text) end})

Section:CreateKeybind({Name = "Hotkey", Default = Enum.KeyCode.RightShift,
    Callback = function(key) print(key.Name) end})

Section:CreateColorPicker({Name = "Color", Default = Color3.fromRGB(0, 200, 255),
    Callback = function(color) print(color) end})

Section:CreateParagraph({Content = "Some help text."})
Section:CreateDivider()

local Bar = Section:CreateProgressBar({Name = "Progress", Min = 0, Max = 100})
Bar:Set(70)
```

### 5. Personalization
```lua
local Window = BollUI:CreateWindow({
    Palette = "Violet",        -- name or "#7C3AED"
    Transparency = 200,        -- 0..1000
    RPG = 10,                  -- 0, 5, 10, 15, 20
    Particles = {Preset = 6, Count = 12, Speed = 1, Color = "Ice"},
    Images = {{Id = 1234567890, X = 500, Y = 100, Width = 80, Height = 80}},
})

Window:SetTransparency(400)
Window:SetRPG(20)
Window:SetParticles({Preset = 1, Count = 8})
```

### 6. Saving settings
Only elements with an `Id` are saved. Requires injector file functions.
```lua
local storage = BollUI:CreateFileProfileStorage()
if storage then
    BollUI:SetProfileStorage(storage)
    BollUI:SavePersistentProfile("main")
    BollUI:LoadPersistentProfile("main")
end
```

### 7. Extras
```lua
Window:Confirm({Title = "Reset?", Message = "Are you sure?",
    OnConfirm = function() print("yes") end})
Window:RegisterCommand("Hello", function() print("hi") end, "Say hi")
Window:OpenCommandPalette()
Window:OpenDoctor()
Window:RemoveTab("Credits")
Window:Destroy()
```

---

## Русский

### 1. Загрузка
Положите `Boll_UI_Gen3_v6.3.24.lua` в папку `workspace` вашего инжектора.

```lua
getgenv().BollUI_NoAutoStart = true -- уберите, чтобы открылось окно по умолчанию
local BollUI = loadstring(readfile("Boll_UI_Gen3_v6.3.24.lua"))()
```

### 2. Окно
```lua
local Window = BollUI:CreateWindow({
    Title = "Моя панель",
    Subtitle = "v1.0",
    Theme = "Midnight",   -- Midnight, Crimson, Aurora
    SplashDuration = 3,   -- 1.5..12, или Splash = false
})
```

### 3. Вкладки и секции
```lua
local Tab = Window:CreateTab("Настройки", "⚙")
local Section = Tab:CreateSection("Основное")
```

### 4. Элементы
```lua
Section:CreateButton({Name = "Нажми", Callback = function()
    BollUI:Notify("Boll UI", "Нажато!", 3)
end})

Section:CreateToggle({Id = "sound", Name = "Звук", Default = true,
    Callback = function(on) print(on) end})

Section:CreateSlider({Id = "volume", Name = "Громкость", Min = 0, Max = 100, Default = 50,
    Callback = function(v) print(v) end})

Section:CreateDropdown({Id = "mode", Name = "Режим", Options = {"Лёгкий", "Сложный"},
    Callback = function(v) print(v) end})

Section:CreateMultiDropdown({Name = "Предметы", Options = {"A", "B", "C"},
    Callback = function(list) print(table.concat(list, ", ")) end})

Section:CreateTextbox({Name = "Ник", Placeholder = "Введите...",
    Callback = function(text) print(text) end})

Section:CreateKeybind({Name = "Клавиша", Default = Enum.KeyCode.RightShift,
    Callback = function(key) print(key.Name) end})

Section:CreateColorPicker({Name = "Цвет", Default = Color3.fromRGB(0, 200, 255),
    Callback = function(color) print(color) end})

Section:CreateParagraph({Content = "Текст подсказки."})
Section:CreateDivider()

local Bar = Section:CreateProgressBar({Name = "Прогресс", Min = 0, Max = 100})
Bar:Set(70)
```

### 5. Персонализация
```lua
local Window = BollUI:CreateWindow({
    ["цвет"] = "Violet",          -- название или "#7C3AED"
    ["прозрачность"] = 200,       -- 0..1000
    RPG = 10,                     -- радужная обводка: 0, 5, 10, 15, 20
    ["частички"] = {Preset = 6, Count = 12, Speed = 1, Color = "Ice"},
    ["картинки"] = {{Id = 1234567890, X = 500, Y = 100, Width = 80, Height = 80}},
})

Window:SetTransparency(400)
Window:SetRPG(20)
Window:SetParticles({Preset = 1, Count = 8})
```

### 6. Сохранение настроек
Сохраняются только элементы с `Id`. Нужны файловые функции инжектора.
```lua
local storage = BollUI:CreateFileProfileStorage()
if storage then
    BollUI:SetProfileStorage(storage)
    BollUI:SavePersistentProfile("main")
    BollUI:LoadPersistentProfile("main")
end
```

### 7. Дополнительно
```lua
Window:Confirm({Title = "Сбросить?", Message = "Вы уверены?",
    OnConfirm = function() print("да") end})
Window:RegisterCommand("Привет", function() print("привет") end, "Поздороваться")
Window:OpenCommandPalette()
Window:OpenDoctor()
Window:RemoveTab("Credits")
Window:Destroy()
```
