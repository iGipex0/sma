-- Piezas de interfaz reutilizables y traduccion.
local TweenService = game:GetService("TweenService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Texts = require(Shared:WaitForChild("Texts"))

local Ui = {}
Ui.Ink = Color3.fromRGB(15, 27, 34)
Ui.Panel = Color3.fromRGB(23, 40, 49)
Ui.Line = Color3.fromRGB(62, 92, 102)
Ui.Foam = Color3.fromRGB(232, 236, 226)
Ui.Muted = Color3.fromRGB(160, 182, 184)
Ui.Amber = Color3.fromRGB(246, 190, 92)
Ui.Coral = Color3.fromRGB(232, 104, 76)
Ui.Sea = Color3.fromRGB(94, 190, 180)
Ui.Title = Enum.Font.Merriweather
Ui.Body = Enum.Font.BuilderSansMedium
Ui.Bold = Enum.Font.BuilderSansBold

local locale = string.lower(LocalizationService.RobloxLocaleId)
Ui.Lang = if string.sub(locale, 1, 2) == "es" then "es" else "en"

-- Traduce; los argumentos que empiezan por "@" tambien son claves.
function Ui.t(key: string, ...: any): string
	local args = { ... }
	for i, a in args do
		if type(a) == "string" and string.sub(a, 1, 1) == "@" then
			args[i] = Texts.get(Ui.Lang, string.sub(a, 2))
		end
	end
	return Texts.get(Ui.Lang, key, table.unpack(args))
end

function Ui.new(class: string, props: { [string]: any }, children: { any }?): any
	local i: any = Instance.new(class)
	if i:IsA("GuiObject") then
		i.BorderSizePixel = 0
		if i:IsA("TextLabel") or i:IsA("TextButton") or i:IsA("TextBox") then
			i.Font = Ui.Body
			i.TextColor3 = Ui.Foam
			i.TextSize = 18
			i.TextWrapped = true
		end
		if i:IsA("TextLabel") then
			i.BackgroundTransparency = 1
		end
	end
	for k, v in props do
		if k ~= "Parent" then
			i[k] = v
		end
	end
	for _, c in children or {} do
		c.Parent = i
	end
	i.Parent = props.Parent
	return i
end

function Ui.corner(radius: number): any
	return Ui.new("UICorner", { CornerRadius = UDim.new(0, radius) })
end
function Ui.stroke(color: Color3?, thickness: number?): any
	return Ui.new("UIStroke", { Color = color or Ui.Line, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
function Ui.pad(x: number, y: number?): any
	local h, w = UDim.new(0, y or x), UDim.new(0, x)
	return Ui.new("UIPadding", { PaddingLeft = w, PaddingRight = w, PaddingTop = h, PaddingBottom = h })
end
function Ui.list(gap: number, horizontal: boolean?): any
	return Ui.new("UIListLayout", {
		Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		VerticalAlignment = if horizontal then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
	})
end

function Ui.button(props: { [string]: any }, primary: boolean?, onClick: () -> ()): any
	local base = if primary then Ui.Amber else Ui.Panel
	local b = Ui.new("TextButton", {
		BackgroundColor3 = base, TextColor3 = if primary then Ui.Ink else Ui.Foam, Font = Ui.Bold, AutoButtonColor = true,
		Size = UDim2.fromOffset(180, 46),
	}, { Ui.corner(8), Ui.stroke(if primary then Ui.Amber else Ui.Line) })
	for k, v in props do
		b[k] = v
	end
	b.Activated:Connect(onClick)
	return b
end

function Ui.tween(i: any, seconds: number, goal: { [string]: any }): any
	local t = TweenService:Create(i, TweenInfo.new(seconds, Enum.EasingStyle.Quad), goal)
	t:Play()
	return t
end

-- Pantalla que se adapta a moviles y monitores
function Ui.screen(name: string, order: number): any
	local gui = Ui.new("ScreenGui", { Name = name, DisplayOrder = order, ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	local scale = Ui.new("UIScale", { Parent = gui })
	local function fit()
		local cam = workspace.CurrentCamera
		if cam then
			scale.Scale = math.clamp(math.min(cam.ViewportSize.X / 1180, cam.ViewportSize.Y / 700), 0.55, 1.35)
		end
	end
	fit()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
	return gui
end

return Ui
