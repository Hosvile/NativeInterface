-- Linh: Nate's holiday looks, how to is in DOCS.md

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local EaseFast = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local EaseSmooth = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local Today = os.date("*t")
local Year = Today.month > 6 and Today.year + 1 or Today.year

-- placeholder
local Letters = {
	{ Dev = "Ob", Text = `Happy {Year}! Thank you for being here with us` },
	{ Dev = "Mute", Text = "New year, new wins. We're rooting for you!" },
	{ Dev = "Nhi", Text = `We hope {Year} is really kind to you` },
	{ Dev = "Mel", Text = "Thanks for spending your time with us!" },
	{ Dev = "Doki", Text = `Drink some water and have a great {Year}!` },
	{ Dev = "Van", Text = "May your ping be low and your luck be high" },
	{ Dev = "Zero", Text = "You made our year better. Thank you!" },
	{ Dev = "Thai", Text = "Rest a little today, you've earned it" },
	{ Dev = "uwkz8", Text = `Happy {Year} to you and your family!` },
	{ Dev = "linh", Text = "See you in game. Nate says hi too!" },
}

local MailClips = {
	Give = { Row = 9, Frames = 4, Pace = 0.16 },
	Peek = { Row = 12, Frames = 8, Pace = 0.45 },
	Cheer = { Row = 13, Frames = 4, Pace = 0.24 },
}

local Deliver = function(Kit)
	local Layer, New, SmoothTween, Calm = Kit.Layer, Kit.New, Kit.SmoothTween, Kit.Calm
	local White = Color3.new(1, 1, 1)
	local Screen = Layer.AbsoluteSize
	local Scale = math.min(math.max(1, Screen.Y / 720), (Screen.Y - 8) / 436, (Screen.X - 16) / 300)
	local FeetX, Floor, Rim = 29 / 66, 183, 33
	local Read, Count = false, 0
	local Clip, ClipStart

	local IsClosed = function()
		return not Layer.Parent
	end

	local Act = function(name)
		Clip, ClipStart = MailClips[name], os.clock()
	end

	local Play = function(seconds, step)
		local Started = os.clock()

		while not IsClosed() do
			local Skip = Calm or Read and Count == 0
			local Time = Skip and 1 or math.min((os.clock() - Started) / seconds, 1)

			step(Time)

			if Time == 1 then
				return
			end

			RunService.PreRender:Wait()
		end
	end

	local Ease = function(time, style, direction)
		return TweenService:GetValue(time, Enum.EasingStyle[style], Enum.EasingDirection[direction])
	end

	local Scene = New(
		"Frame",
		{ Name = "Scene", BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new() },
		Layer
	)
	New("UIScale", { Scale = Scale }, Scene)

	local Face = New("Frame", {
		Name = "Mascot",
		AnchorPoint = Vector2.new(FeetX, 1),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(66 * 4.2, 42 * 4.2),
		ZIndex = 6,
	}, Scene)
	local Sprite = New("ImageLabel", {
		Name = "Nate",
		AnchorPoint = Vector2.new(FeetX, 1),
		BackgroundTransparency = 1,
		Image = Kit.Sheet,
		ImageRectSize = Vector2.new(66, 42),
		Position = UDim2.fromScale(FeetX, 1),
		ResampleMode = Enum.ResamplerMode.Pixelated,
	}, Face)

	local Squash = function(amount)
		Sprite.Size = UDim2.fromScale(1 + amount, 1 - amount)
	end

	local Stand = function(x, y)
		Face.Position = UDim2.fromOffset(x, y)
	end

	Layer.MouseButton1Click:Connect(function()
		Read = true
	end)

	Act("Give")
	task.spawn(function()
		while not IsClosed() do
			local Frame = math.floor((os.clock() - ClipStart) / Clip.Pace) % Clip.Frames

			Sprite.ImageRectOffset = Vector2.new(Frame * 66, Clip.Row * 42)
			RunService.PreRender:Wait()
		end
	end)

	local Sky = -Screen.Y / 2 / Scale

	SmoothTween(Layer, EaseSmooth, { BackgroundTransparency = 0.5 })
	Play(0.5, function(time)
		Stand(0, Sky + (Floor - Sky) * time * time)
		Squash(-0.16 * time)
	end)
	Play(0.24, function(time)
		Squash(0.24 * (1 - Ease(time, "Back", "Out")))
	end)
	task.wait(Calm and 0 or 0.15)

	local Picture = function(name, cell, zIndex)
		return New("ImageLabel", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 30 / 44),
			BackgroundTransparency = 1,
			Image = Kit.Sheet,
			ImageRectOffset = Vector2.new(cell * 66 + 7, 10 * 42 + 4),
			ImageRectSize = Vector2.new(52, 44),
			Position = UDim2.fromOffset(0, 110),
			ResampleMode = Enum.ResamplerMode.Pixelated,
			Size = UDim2.fromOffset(286, 242),
			ZIndex = zIndex,
		}, Scene)
	end
	local Mail = Picture("Mail", 0, 1)
	local HandX, HandY = 13.5 * 4.2, Floor - 15.5 * 4.2

	Act("Cheer")
	Play(0.62, function(time)
		local Big = 13 * 4.2 / 286 + (1 - 13 * 4.2 / 286) * Ease(time, "Quad", "In")

		Mail.Position = UDim2.fromOffset(HandX * (1 - time), HandY + (110 - HandY) * time - 4 * 215 * time * (1 - time))
		Mail.Rotation = 360 * time
		Mail.Size = UDim2.fromOffset(286 * Big, 242 * Big)
		Squash(-0.12 * math.sin(math.min(time * 3, 1) * math.pi))
	end)
	Mail.Rotation = 0

	local Front

	Play(0.52, function(time)
		local Thud = math.max(0, 1 - time * 3)

		Mail.Size = UDim2.fromOffset(286 * (1 + 0.05 * Thud), 242 * (1 - 0.07 * Thud))
		Stand(0, Floor - 4 * 235 * time * (1 - time))
		Squash(-0.14 * math.sin(time * math.pi))

		if time > 0.2 and not Front then
			Mail.ImageRectOffset = Vector2.new(66 + 7, 10 * 42 + 4)
		end

		if time >= 0.5 and not Front then
			Front = Picture("Front", 3, 5)
			Mail.ImageRectOffset = Vector2.new(2 * 66 + 7, 10 * 42 + 4)
			Face.ZIndex = 2
		end
	end)
	Squash(0)

	if IsClosed() or Read then
		return
	end

	local Wiggle = function(seconds, angle)
		Play(seconds, function(time)
			Front.Rotation = angle * (1 - time) * math.sin(time * seconds * 45)
			Mail.Rotation = Front.Rotation
		end)
	end

	local Confetti = function()
		local Colors = {
			Color3.fromRGB(92, 242, 184),
			Color3.fromRGB(201, 169, 255),
			Color3.fromRGB(140, 199, 255),
			Color3.fromRGB(255, 138, 143),
			Color3.fromRGB(243, 192, 79),
		}
		local Rng, Bits = Random.new(), {}

		for index = 1, 18 do
			Bits[index] = {
				Frame = New(
					"Frame",
					{
						Name = "Confetti",
						BackgroundColor3 = Colors[index % #Colors + 1],
						BorderSizePixel = 0,
						Size = UDim2.fromOffset(6, 6),
						ZIndex = 2,
					},
					Scene
				),
				X = Rng:NextNumber(-90, 90),
				Side = Rng:NextNumber(-260, 260),
				Up = Rng:NextNumber(800, 1150),
			}
		end

		Play(1.1, function(time)
			for _, Bit in Bits do
				Bit.Frame.Position =
					UDim2.fromOffset(Bit.X + Bit.Side * time, Rim + 30 - Bit.Up * time + 1000 * time * time)
				Bit.Frame.BackgroundTransparency = math.max(0, time * 3 - 2)
			end
		end)

		for _, Bit in Bits do
			Bit.Frame:Destroy()
		end
	end

	local Paper = New("TextButton", {
		Name = "Paper",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(255, 249, 238),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Text = "",
		ZIndex = 3,
	}, Scene)
	Kit.Corner(Paper, UDim.new(0, 8))

	local Write = function(name, x, y, width, height, size, color)
		return New("TextLabel", {
			Name = name,
			BackgroundTransparency = 1,
			FontFace = Kit.TitleFace,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(width, height),
			TextColor3 = color,
			TextSize = size,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, Paper)
	end

	local Message = Write("Message", 20, 14, 216, 80, 19, Color3.fromRGB(44, 38, 48))
	local Name = Write("From", 20, 94, 216, 22, 17, Color3.fromRGB(229, 52, 60))
	local Next = Write("Next", 20, 128, 150, 18, 14, Color3.fromRGB(112, 100, 108))

	Name.TextTruncate = Enum.TextTruncate.AtEnd
	Name.TextWrapped = false
	Name.TextXAlignment = Enum.TextXAlignment.Right

	local Hide = New("TextButton", {
		Name = "Hide",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(229, 52, 60),
		FontFace = Kit.TitleFace,
		Position = UDim2.fromOffset(20, 121),
		Size = UDim2.fromOffset(136, 32),
		Text = "Don't show again",
		TextColor3 = White,
		TextSize = 15,
		Visible = false,
	}, Paper)
	Kit.Corner(Hide, UDim.new(0, 8))
	Hide.MouseEnter:Connect(function()
		SmoothTween(Hide, EaseFast, { BackgroundColor3 = Color3.fromRGB(204, 40, 50) })
	end)
	Hide.MouseLeave:Connect(function()
		SmoothTween(Hide, EaseFast, { BackgroundColor3 = Color3.fromRGB(229, 52, 60) })
	end)

	local Paws = {}

	for index = 1, 2 do
		Paws[index] = New("ImageLabel", {
			Name = "Paw",
			BackgroundTransparency = 1,
			Image = Kit.Sheet,
			ImageRectOffset = Vector2.new(4 * 66 + 4, 13 * 42 + 4),
			ImageRectSize = Vector2.new(4, 4),
			ResampleMode = Enum.ResamplerMode.Pixelated,
			Size = UDim2.fromOffset(17, 17),
			ZIndex = 4,
		}, Scene)
	end

	-- Linh: keep the bottom still, or it pokes out under the mail
	local Lift = function(amount)
		local Top = 85 - 212 * amount

		Paper.Position = UDim2.fromOffset(-128, Top)
		Paper.Size = UDim2.fromOffset(256, 140 - Top)
		Stand(0, math.max(Floor - 297 * amount, Top + 13))

		for index, Paw in Paws do
			Paw.Position = UDim2.fromOffset(index == 1 and -52 or 35, Top - 8)
		end
	end

	local First, Opened = Random.new():NextInteger(1, #Letters), 0
	local Turning = true
	local Turn = function()
		local Letter = Letters[(First + Count - 1) % #Letters + 1]

		Message.Text = Letter.Text
		Name.Text = `- {Letter.Dev}`
		Count += 1
		Next.Text = `Next letter ({Count}/{#Letters})`
		Next.Visible = Count < #Letters
		Hide.Visible = Count == #Letters
		Act("Peek")
		Play(0.4, function(time)
			Lift(Ease(time, "Back", "Out"))
		end)
		Opened = os.clock()
		Turning = false
	end

	Lift(0)
	Wiggle(0.35, 4)

	if IsClosed() or Read then
		return
	end

	if not Calm then
		task.spawn(Confetti)
	end

	Turn()

	if IsClosed() then
		return
	end

	New("TextLabel", {
		Name = "Hint",
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		FontFace = Kit.SmallFace,
		Position = UDim2.new(0.5, 0, 0.5, 192 * Scale),
		Size = UDim2.fromOffset(300, 20),
		Text = "Click outside the letter to continue",
		TextColor3 = White,
		TextSize = 14,
		TextTransparency = 0.35,
	}, Layer)

	Paper.MouseButton1Click:Connect(function()
		if Turning or Read or Count == #Letters then
			return
		end

		Turning = true
		Play(0.14, function(time)
			Lift(1 - Ease(time, "Quad", "In"))
		end)
		Wiggle(0.14, 2.5)

		if not Read then
			Turn()
		end
	end)
	Hide.MouseButton1Click:Connect(function()
		Kit.Save:Set("MailSeen", true)
		Read = true
	end)

	repeat
		task.wait()
	until Read or IsClosed() or not Turning and os.clock() - Opened > 8

	if not Turning then
		Turning = true
		task.spawn(Play, 0.2, function(time)
			Lift(1 - Ease(time, "Quad", "In"))
		end)
	end
end

local Looks = {
	Christmas = {
		Row = 9,
		Lines = { "Hi!", "Ho ho ho!", "Merry Christmas!", "Brr!", "Nice hat!" },
	},
	NewYear = {
		Picture = "natenewyear",
		Clips = {
			Error = { Row = 4, Frames = 8, Pace = 0.16, Loop = 5 },
		},
		Greeting = `Happy {Year}!`,
		Lines = { `Happy {Year}!`, "Happy New Year!", "Cheers!", "Boom!", "Nice hat!" },
		Mail = Deliver,
	},
}

local Picked = ...

if Picked then
	return Looks[Picked]
elseif Today.month == 12 then
	return Looks.Christmas
elseif Today.month == 1 and Today.day <= 6 then
	return Looks.NewYear
end

return nil
