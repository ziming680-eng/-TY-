local __G = (type(getfenv) == "function" and getfenv(0)) or _G
local __BL = setmetatable({}, {__index = __G})
if type(setfenv) == "function" then setfenv(1, __BL) end

Players    = game:GetService("Players")
RunService = game:GetService("RunService")
UIS        = game:GetService("UserInputService")
LP         = Players.LocalPlayer
PlayerGui  = LP:WaitForChild("PlayerGui")


function alive()
	return gui ~= nil and gui.Parent ~= nil
end

function purgeSoulRings()
	for _, o in ipairs(workspace:GetChildren()) do
		if o.Name == "SoulRing" or o.Name == "BackLockDraw" then
			pcall(function() o:Destroy() end)
		end
	end
end

do
	local old = PlayerGui:FindFirstChild("BackLockPanel")
	if old then pcall(function() old:Destroy() end) end
end
purgeSoulRings()

DEFAULTS = {
	Distance       = 3.5,
	Range          = 10,
	Interval       = 0.18,
	TeleportSpeed  = 120,
	HueSpeed       = 0.12,
	RingHeight     = 0.12,
	RingAlpha      = 0.55,
	ShowRing       = true,
	UseDisplayName = false,
	IgnoreRange    = false,
	AimRadius      = 120,
	AimSmooth      = 0.2,
	AimDist        = 200,
	AimSpeed       = 12,
	CrossSize      = 1,
	CrossThick     = 1.5,
	CrossLen       = 6,
	FlySpeed       = 1,
	TouchAlpha     = 0.35,
	SfxVol         = 0.75,
}

SFX = {
	click  = 0,
	toggle = 0,
	tick   = 0,
	open   = 0,
	close  = 0,
	laugh  = 0,
}
SFX_VOL = 0.75

BUILTIN = {
	click  = "rbxasset://sounds/clickfast.wav",
	toggle = "rbxasset://sounds/switch.wav",
	tick   = "rbxasset://sounds/clickfast.wav",
	open   = "rbxasset://sounds/electronicpingshort.wav",
	close  = "rbxasset://sounds/electronicpingshort.wav",
}

COMMUNITY = {
	click  = 72046313,
	toggle = 9119717523,
	tick   = 408524543,
	open   = 6895079853,
	close  = 6052548458,
	laugh  = 138079767,
}

SFX_GAIN  = { click = 1.15, toggle = 1.30, tick = 0.60, open = 1.25, close = 1.05, laugh = 1.40 }
SFX_PITCH = { click = 1.00, toggle = 1.10, tick = 1.90, open = 1.25, close = 0.72, laugh = 0.95 }
SFX_MODES = { "community", "builtin", "embed" }
SFX_LABEL = { community = "社区", builtin = "内置", embed = "内嵌" }
EMBED_ASSET = {}



sfxOK = {}
sfxGen = {}

EMBED = {
	click = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU4Ljc2LjEwMAAAAAAAAAAAAAAA//tAwAAAAAAAAAAAAAAAAAAAAAAAWGluZwAAAA8AAAAEAAAE/QC3t7e3t7e3t7e3t7e3t7e3t7e3t7e3t7fW1tbW1tbW1tbW1tbW1tbW1tbW1tbW1tbW6+vr6+vr6+vr6+vr6+vr6+vr6+vr6+vr6/////////////////////////////////8AAAAATGF2YzU4LjEzAAAAAAAAAAAAAAAAJALVAAAAAAAABP0Cb6DHAAAAAAD/+8DEAAAHaENLtPSAIlUQ7H89xoCEAAAAACbgAXv73u/V5pj0E4UDWW8W8Tcha2RittdGKxW2QADA2TzpQEATB8+CBwEDnB9/ggCADB/gg444AEAgAUAwAf0TggAAAAAwDQHVF1DTAWAhdswAgTjBGAGMIAx4uoYIA7kHEoHhq4EJGMqBaYD4G6EowNgKg4BMx+aTBhiAQGMJGyBTAImOgUw3qUA4REAxfC+YGGjpDoFAQfMcm8eewKGoEAwCBzU50DA5r3PCAOIgY3pdhVPfK2sv//+B4nTRSaoqolYey4LmTn8alZcAAAAAADgAABmJcFUqSjhBUAjA8BDD0HAUGxgyJxkfIBp0upmcOJh4DaVheJg0EytnL+iqsc1HmgD5hwGr2avSqXdfVEA045BwSkS41ehpbOV/6NwJwCRABD0Muksl6kPYkmshJMQsQzBNaopDaeWRUWiLUFY+1yl+tKYBzkwq78egjVJ7AADGyoBd0C+63VHmHgoDWjyo5lTod9AAsdhms6jtqwxfXsZfPIFQtZufUg2INXgBCCJyQqQkOGJWMFQN1CEixX6pWXRXPWVCBELTdq7jtBSUJstMQU1FMy4xMDCqqqqqqqqqqqqqqgB2UChRa8AAADbiMIr1SUJUAJwtUHCtte6cWglD9e+f9UiAHHtJegF8oVlCgsD4kHiWv7KiqkxBTUUzLjEwMKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqv/7MMT6gEpIUzf93YAgs4jqPZgxzKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqv/7EMT+AEXMR0/GYWPgqonpfBw0bKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq//sQxPEAxOBRN+A9Y2A7BCOgAaSNqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqo=",
	toggle = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU4Ljc2LjEwMAAAAAAAAAAAAAAA//tAwAAAAAAAAAAAAAAAAAAAAAAAWGluZwAAAA8AAAAGAAAH8QBlZWVlZWVlZWVlZWVlZWVlfHx8fHx8fHx8fHx8fHx8fHzY2NjY2NjY2NjY2NjY2NjY5eXl5eXl5eXl5eXl5eXl5eXy8vLy8vLy8vLy8vLy8vLy8v////////////////////8AAAAATGF2YzU4LjEzAAAAAAAAAAAAAAAAJAJbAAAAAAAAB/Hmv2tVAAAAAAD/+7DEAAAG0DNCdYSAKdEMqv89tIEubgADP5tpaJ5Zcs2uMGCO9zq0HHgZhixHEvSsDAIEkV0cw8A8AEbDw9/gBn/4eH/7vAABGHjwDAAAAgAkXlcPQwAAAAAAAoAiOAkhUAUwMgOBoAYwOADzECJMNIUIExQSATOdDGBIRIhAAMA8EIwMgMxoBEwLhjlWmASAAdUAsLOVNwwKDBrMvmpuyIwIDiLuq2f66IMfl/2xXIap///clv4xCocpJu/9D2noQQRgJ/AAAAoBVoT2LRW0EKEkCBzaeSYwrUu1dLuzu2wBCEcR5bqy6tufL2aoUAAgBKHADSVtMbTsYWSAAxkRhoFqEMCAnAyZOlTZnLhPCMuDmn4qmdLbQSlNKYFv0EAAAAJ3IyAAYFAAwBArMB8BclAMMBQCowUAPDArB9MEcP01/XAzKHFeMUAQIwogXzEnETMBENQw3AUDA1BnMJkF8y0w+ghlCwYyFIcu2KCRkgkYSfnsi55eWaGRGaFBmBgbQJm4xZw7KZCMGnKxtZ2ocYMFCQIIwEwcDUZLcFvFjAAEBQIskwEFL1pkGBAC3C3AKAG1Lrl23CLgIaNlLKJ8LTQDtnTkRQgVYdHx9Uh2DtwSEeRga6zIBwNlgCAQNgDNgOBtoKAYQgHDZwAYnEAGDwXBNoUBtYECQuCZ8gFDQoFCoXJygIOEAYZFYbWChImCBgjFbyAURIyRMVmygocRk6pGTpChguK3kYrkQEiYrNqE71EEUbdIG6QYujkgYpAwujbUQRQILRt0gYmgRngEdkeAZtoIAAAABX/0QABgrBgmGUEaVQPjBpBkMDUBowCgkf/7QMTZAEWgPVXdp4Agx4cnvd0ZHDDOCnMHQQMyDi8TIXF6MGUIMxOiLzPIL8NLUbkxZA9TCkBXHACjAeBbMBsBMwLgFTAAAFIgBTABASMB8CgwHwCTCmEzNWTEEjBawMExDMMaMKLBijAIAYkwSgEZMDKASTATwLgwNsC+MBvABzAawKQ6uAMzITaIs4JVMANDaXY2UwAima60GkhRjyWa0niyYZelGnnBhoSZknmakgyHmTFp//vAxPoAJrWhI69tL+5duKR97+5MjwCCRgyciHiIwYdMgG0UzEB8xwNFAAwsQBQsMAZhgaRAoMCTDAdUABCDCwBW8wIJBQai8hJXqvJB5s6cqYMOI9KavAkMyZuKYr2sCYlSMqZdE2GuLBTOoU4TOp9rLXZQ1pxoJZ1Az6tdkDhNep3Bd6StZgWAmvSd9Xdruy/Mw5UWiLkzj6u7SO07025MOx5yZDDTvW31d2o7UOzTlSKIu7OPs/1yGpddhmdlUatyqNZxmW3I1PTMavymM4RqXXYZtVYzelUazjMtuxmzlTdq0uFWzqmtbpeVsQP4A8CuAAABHUIlfq0OsvJspAYwngjhYgX2sA6cMOQ/csu6qwEDBQLKJO92ZcDG/wWATtICOAXgDiVxhKZCNuoY4YUEYPIAZeh9yI3SP5G6Sv+5gZEkzqvXmtUAmZMDcD+AAAAuI/M/YQ3VZsXVgMLiFgnndSX0j+Rukp/zsCFyYDsOMfC2oAmYUFgwuOVALcnZYi7yKIFoKEJObS3EYIdN+z0pi0gRoS1uTEFNRTMuMTAwAHmmF5BBgAAAImFmOUelPBaUsKS5KF3qld0/ypRKyGvaAm5OvXm8T8XE+C9AVy/QPBEVxUxBTUUzLjEwMFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+xDE9oBGJD03oGOC6KcHZ/wMbFxVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7EMTygMVwOzfgbwMgjgdm+Ay8ZFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//sQxPAAxBw5OeAF4iBLhuQgB5SdVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVU=",
	tick = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU4Ljc2LjEwMAAAAAAAAAAAAAAA//tAwAAAAAAAAAAAAAAAAAAAAAAAWGluZwAAAA8AAAADAAAEYAC4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLjo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Oj///////////////////////////////////////////8AAAAATGF2YzU4LjEzAAAAAAAAAAAAAAAAJAU5AAAAAAAABGC7SU2oAAAAAAD/+7DEAAAIAEdJtPeAKfgQ63871IGIAAAAAGXgAXve973veAwIYWwegTQhChC/AAAAYDkaE+h7PHu8ePHkTL9+XPjh48AEf/h4ef7vAABGf/+AAAAIagROACAAAKADdFoYAAAAAL0kISlzh0C/8CAKYVhksKYLBz5hKIJgqORn8W4FFIk+5lBhSDBx8MJUAk0ZIcwxAwIB7NU67wqESRLwjABORHBUBTMIgjC8FatOZWiKKBNa6GAg2PnvzC6SepK12lq8////kFPnbuUw0m7/wpPaqru2AAAAOAAAKtmtTXYdgxYZpy+nCVN2IrlLqmAF54U+edQGiftyX5vZZf+8cai0gKcEbg4FdzXoelz5XWAAHfAFMxABk5HoaYE40QpAJGBs75Zer//2HhIFCUpMQU1FMy4xMDCqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqoACgAApIJBhIELLDLvULC9TEFNRTMuMTAwVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7UMTPgEesUT/9vIAgegkpvAYY7VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+xDE3gPB9CcZAATIIAAANIAAAARVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVQ==",
	open = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU4Ljc2LjEwMAAAAAAAAAAAAAAA//tAwAAAAAAAAAAAAAAAAAAAAAAAWGluZwAAAA8AAAAIAAAGNACCgoKCgoKCgoKCgoKbm5ubm5ubm5ubm5usrKysrKysrKysrKysvLy8vLy8vLy8vLy8zc3Nzc3Nzc3Nzc3Nzd7e3t7e3t7e3t7e3u/v7+/v7+/v7+/v7+////////////////8AAAAATGF2YzU4LjEzAAAAAAAAAAAAAAAAJAR3AAAAAAAABjSKrDE8AAAAAAD/+7DEAAAHACc9VYCAKc4Qq/889sAAAAlL+AAC5ZctFOFI2GJBsYaBK8YApo4kYllJSUlgYeHh+YAAAAB4eHh48AAAD/Dw8PHgHu4BjwAAACPBQCUCUJAiAAAAAAAqH+YjqVxhLCDmUjHfBYABFNGALIw7AwDO8JrME4JMOAefcSCAAQKZg0AACwAYkDkngJKP98XX8OQfxCCSn6pP+r0Cc9idKZzOX/8vZuLCGL7bFYoUb//ucO0SFM074OvAn9DVUgAAffAAAABaSJ0HhYBAAyapOGgiwFBDFwFnUGIlq2r+svu0GeKiLZYAADzwBpqr2aF62mGS1hrJW1IKXMIY2h1OTGKWxiGWhhOE+8uq+wAAC9AAAAAIiT/HkB+5MBSI8GGGiFTsLkwtgqSzAsTG2gIlvxgZV7/BFYvCu5AK7QiRCl7USZYXMZyufDpIO8EXa5D4DCCYittwIjq/AAAAaCqNPgODr8JiYUNnCLCzGYJoBx5puqWIut3KcmgDrQv6nAxQc8G0L1sQRTXQWjb0w80mqjwlUBQJAaRCV/b9MJhBzTFMQU1FVVX8kCACjgAAAG+S4WugMV2DgkjMRbAJloJ0shFoWM09Xe4FAIAmk1o/+EDkceD9OauNFhT5QCmEUSOV0y6LTEG6LtVNG0CDMVT1TEFNRTMuMTAwVVX/xQUBfgAAAINYAhmBDIJwAhpYWgZ+Q1mLGfluquLHarijVH5tcl1KEhvUDG6b0diJwQQVTcMYgdlg0ZWWmZT0iPSgMjmYhepMQU1FMy4xMDCqqqqqqqqqqqqqq+0EGEwAAADlCPGqggRGQqHGzoJ9RVUocv/7MMTYgMUAK1HdtIAglIWp+bw81ITytL6ihRV3FCd7rUIZu3b1U0CsaER2UjKG+5aiAVIWtfk/YiCGmkxBTUUzLjEwMKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqFsCslG6R2RpFxjCvBzgxSKACDwuJLp0+Y0eTTEFNRTMuMTAwVVVVVf/7EMT1AMSIIU3MbeKokQVr+ZwY3VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//sQxPoAxQgvV81gxuCOhep5rCTdVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+xDE+oDE7DNNzWEm4ISFanmMsNxVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7EMT6AMUcMU3MZwYoegUpuADgBFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//sQxPYAxFgvR8Hh4qhzBWn4nDycVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+xDE44PDXC8qgD2BIAAANIAAAARVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVQ==",
	close = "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",	laugh = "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",
}

Config = {}
for k, v in pairs(DEFAULTS) do Config[k] = v end

BASE_W, BASE_H = 470, 330

ACCENT  = Color3.fromRGB(214, 56, 64)
ACCENT2 = Color3.fromRGB(240, 190, 90)
C = {
	BG    = Color3.fromRGB(13, 28, 30),
	PANEL = Color3.fromRGB(20, 38, 38),
	ROW   = Color3.fromRGB(30, 54, 50),
	LINE  = Color3.fromRGB(58, 90, 78),
	TXT   = Color3.fromRGB(244, 246, 240),
	DIM   = Color3.fromRGB(150, 174, 162),
	INK   = Color3.fromRGB(14, 26, 26),
	GOLD  = Color3.fromRGB(240, 190, 90),
	SNOW  = Color3.fromRGB(238, 244, 240),
	FIR   = Color3.fromRGB(24, 62, 52),
	COLD  = Color3.fromRGB(6, 18, 30),
	HAZE  = Color3.fromRGB(168, 206, 224),
	FUR   = Color3.fromRGB(126, 84, 54),
	FUR2  = Color3.fromRGB(158, 110, 72),
	SKIN  = Color3.fromRGB(232, 190, 166),
	GIFT  = Color3.fromRGB(46, 108, 82),
}

function xmasHue(h)
	return (0.94 + h * 0.42) % 1
end

State = {
	Master       = false,
	Outfit       = false,
	OutfitOpen   = false,
	OutfitLocked = true,
	Target       = nil,
	Locked       = nil,
	Hue          = 0,
	KeepReopen   = false,
	NoFallDamage = true,
	AntiFling    = true,
	DrawInit     = false,
	DrawHL       = false,
	DrawRay      = false,
	DrawName     = false,
	DrawDispName = false,
	DrawTeam     = false,
	Aim          = false,
	AimMode      = "cross",
	AimTouch     = false,
	TouchDots    = {},
	TouchSel     = 1,
	AimHolding   = false,
	AimTarget    = nil,
	AimRec       = nil,
	AimCamCF     = nil,
	AimCamDist   = nil,
	AimCamLift   = nil,
	AimPart      = "body",
	AimCurR      = 120,
	Fly          = false,
	FlyAdvOpt    = false,
	FlyVert      = false,
	FlyAdvY      = 0,
	FlyJoyPos    = nil,
	AimCover     = false,
	AimLeak      = false,
	DrawRaySide  = "top",
	DrawBox      = false,
	DrawDist     = false,
	InfJump      = false,
	Noclip       = false,
	LockHeight   = false,
	LockY        = nil,
	SfxOn        = true,
	SfxMode      = "community",
}

SEGMENTS   = 32
ringParts  = {}
ringFolder = nil
destroyRing = function() end
resizing  = false
scale     = 1
folded    = false

function active() return State.Master and State.Outfit end
function char() return LP.Character end
function hrp()
	local c = char()
	return c and c:FindFirstChild("HumanoidRootPart")
end
function targetHrp(p)
	local c = p and p.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

function corner(p, r)
	local u = Instance.new("UICorner")
	u.CornerRadius = UDim.new(0, r or 6)
	u.Parent = p
	return u
end
function stroke(p, col)
	local u = Instance.new("UIStroke")
	u.Color = col or C.LINE
	u.Thickness = 1
	u.Parent = p
	return u
end
function pad(p, l, r, t, b)
	local u = Instance.new("UIPadding")
	u.PaddingLeft   = UDim.new(0, l or 6)
	u.PaddingRight  = UDim.new(0, r or 6)
	u.PaddingTop    = UDim.new(0, t or 6)
	u.PaddingBottom = UDim.new(0, b or 6)
	u.Parent = p
end

function label(parent, text, h, size, dim)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, 0, 0, h or 18)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.Gotham
	t.TextSize = size or 10
	t.TextColor3 = dim and C.DIM or C.TXT
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.Text = text
	t.Parent = parent
	return t
end

function caption(parent, text)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 16)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 2, 0, 11)
	bar.Position = UDim2.new(0, 0, 0, 2)
	bar.BackgroundColor3 = ACCENT
	corner(bar, 1)
	bar.Parent = f
	local t = label(f, "  " .. text, 16, 9, true)
	t.TextColor3 = ACCENT
	t.Font = Enum.Font.GothamBold
	return f
end

function button(parent, text, size, bg)
	local b = Instance.new("TextButton")
	b.Size = size or UDim2.new(1, 0, 0, 26)
	b.BackgroundColor3 = bg or C.ROW
	b.TextColor3 = C.TXT
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 10
	b.Text = text
	b.AutoButtonColor = true
	corner(b, 5)
	b.Parent = parent
	b.MouseButton1Click:Connect(function()
		if b:GetAttribute("NoSfx") then return end
		playSfx("click")
	end)
	return b
end

function row(parent, h)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, h)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.Padding = UDim.new(0, 5)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = f
	return f
end

function group(parent)
	local g = Instance.new("Frame")
	g.BackgroundColor3 = C.BG
	corner(g, 7)
	pad(g, 7, 7, 6, 6)
	g.Parent = parent
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 5)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = g
	return g
end

function toggle(parent, text, default, cb)
	local b = button(parent, text, UDim2.new(1, 0, 0, 26), C.ROW)
	b:SetAttribute("NoSfx", true)
	b.TextXAlignment = Enum.TextXAlignment.Center
	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 8, 0, 8)
	dot.Position = UDim2.new(0, 9, 0, 9)
	dot.BackgroundTransparency = 1
	dot.ZIndex = 2
	dot.Parent = b
	corner(dot, 4)
	local ds = Instance.new("UIStroke")
	ds.Thickness = 1.2
	ds.Color = C.DIM
	ds.Parent = dot
	local on = default
	local function paint()
		b.BackgroundColor3 = on and ACCENT or C.ROW
		b.TextColor3 = on and C.INK or C.TXT
		if on then
			dot.BackgroundColor3 = C.INK
			dot.BackgroundTransparency = 0
			ds.Thickness = 0
		else
			dot.BackgroundTransparency = 1
			ds.Thickness = 1.2
			ds.Color = C.DIM
		end
	end
	local function set(v, fire)
		on = v
		paint()
		if fire and cb then cb(on) end
	end
	b.MouseButton1Click:Connect(function()
		playSfx("toggle")
		set(not on, true)
	end)
	paint()
	return { Frame = b, Set = set, Get = function() return on end }
end

function slider(parent, cap, min, max, default, fmt, cb)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 38)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local head = row(f, 16)
	local t = label(head, cap, 16, 10, false)
	t.Size = UDim2.new(1, -72, 0, 16)

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, 66, 0, 18)
	box.BackgroundColor3 = C.BG
	box.TextColor3 = ACCENT
	box.Font = Enum.Font.GothamBold
	box.TextSize = 10
	box.TextXAlignment = Enum.TextXAlignment.Right
	box.ClearTextOnFocus = false
	box.ZIndex = 5
	corner(box, 4)
	box.Parent = head
	box.Focused:Connect(function()
		box.SelectionStart = 1
		box.CursorPosition = #box.Text + 1
	end)

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 2, 0, 20)
	track.Size = UDim2.new(1, -4, 0, 6)
	track.BackgroundColor3 = C.BG
	track.ZIndex = 1
	corner(track, 3)
	track.Parent = f
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0.5, 0, 1, 0)
	fill.BackgroundColor3 = ACCENT
	corner(fill, 3)
	fill.Parent = track

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, 0, 0, 24)
	hit.Position = UDim2.new(0, 0, 0, -8)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.ZIndex = 1
	hit.Parent = track

	local val = default
	local dragging = false
	local function apply(v, fire)
		val = math.clamp(tonumber(v) or val, min, max)
		box.Text = string.format(fmt or "%.2f", val)
		fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
		if fire and cb then cb(val) end
	end
	local function fromX(x)
		local r = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		apply(min + r * (max - min), true)
	end
	hit.MouseButton1Down:Connect(function()
		if resizing then return end
		playSfx("tick")
		dragging = true
		fromX(UIS:GetMouseLocation().X)
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and not resizing and i.UserInputType == Enum.UserInputType.MouseMovement then
			fromX(i.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)
	box.FocusLost:Connect(function() apply(box.Text, true) end)
	apply(default, false)
	return { Frame = f, Set = function(v) apply(v, true) end, Get = function() return val end }
end

function numberInput(parent, cap, default, cb)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 22)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local head = row(f, 18)
	local t = label(head, cap, 18, 10, false)
	t.Size = UDim2.new(1, -100, 0, 18)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, 96, 0, 18)
	box.BackgroundColor3 = C.BG
	box.TextColor3 = ACCENT
	box.Font = Enum.Font.GothamBold
	box.TextSize = 10
	box.TextXAlignment = Enum.TextXAlignment.Right
	box.PlaceholderText = "任意数值"
	box.ClearTextOnFocus = false
	box.ZIndex = 5
	corner(box, 4)
	stroke(box, ACCENT)
	box.Parent = head
	box.Focused:Connect(function()
		box.SelectionStart = 1
		box.CursorPosition = #box.Text + 1
	end)
	local val = default
	local function apply(v, fire)
		local n = tonumber(v)
		if not n then n = val end
		val = math.max(n, 0)
		box.Text = tostring(val)
		if fire and cb then cb(val) end
	end
	box.FocusLost:Connect(function() apply(box.Text, true) end)
	apply(default, false)
	return { Frame = f, Set = function(v) apply(v, true) end, Get = function() return val end }
end

gui = Instance.new("ScreenGui")
gui.Name = "BackLockPanel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 100
gui.Parent = PlayerGui

sfxCache = {}
sfxLast = {}
function resolveSfx(k)
	local m = State.SfxMode
	if m == "embed" then return EMBED_ASSET[k] end
	if m == "builtin" then return BUILTIN[k] or EMBED_ASSET[k] end
	local c = COMMUNITY[k]
	if c then return "rbxassetid://" .. tostring(c) end
	return BUILTIN[k]
end

function playSfx(k)
	if not State.SfxOn then return end
	local now = os.clock()
	if sfxLast[k] and now - sfxLast[k] < 0.035 then return end
	sfxLast[k] = now
	local a = SFX[k]
	if a == nil or a == 0 then a = resolveSfx(k) end
	if a == nil or a == "" then return end
	if type(a) == "number" then a = "rbxassetid://" .. tostring(a) end
	local snd = sfxCache[k]
	if not snd or not snd.Parent then
		snd = Instance.new("Sound")
		snd.Name = "BackLockSfx_" .. k
		snd.Parent = gui
		sfxCache[k] = snd
	end
	snd.SoundId = a
	snd.Volume = math.clamp(SFX_VOL * (SFX_GAIN[k] or 1), 0, 1)
	snd.PlaybackSpeed = SFX_PITCH[k] or 1
	pcall(function()
		snd:Stop()
		snd:Play()
	end)
	if State.SfxMode == "community" and not sfxOK[a] then
		local gen = (sfxGen[k] or 0) + 1
		sfxGen[k] = gen
		task.delay(0.8, function()
			if sfxGen[k] ~= gen then return end
			local loaded = false
			pcall(function() loaded = snd and snd.Parent and snd.IsLoaded end)
			if loaded then
				sfxOK[a] = true
				return
			end
			local fb = EMBED_ASSET[k] or BUILTIN[k]
			if fb and snd and snd.Parent then
				pcall(function()
					snd.SoundId = fb
					snd:Stop()
					snd:Play()
				end)
			end
		end)
	end
end

function b64decode(str)
	local B = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local map = {}
	for i = 1, #B do map[B:sub(i, i)] = i - 1 end
	local out = {}
	local acc, n = 0, 0
	for i = 1, #str do
		local c = str:sub(i, i)
		if c == "=" then break end
		local v = map[c]
		if v then
			acc = acc * 64 + v
			n = n + 1
			if n == 4 then
				out[#out + 1] = string.char(math.floor(acc / 65536) % 256,
					math.floor(acc / 256) % 256, acc % 256)
				acc, n = 0, 0
			end
		end
	end
	if n == 2 then
		out[#out + 1] = string.char(math.floor(acc / 16) % 256)
	elseif n == 3 then
		out[#out + 1] = string.char(math.floor(acc / 1024) % 256,
			math.floor(acc / 4) % 256)
	end
	return table.concat(out)
end

function installSfx()
	if type(writefile) ~= "function" then return end
	local g = (type(getgenv) == "function" and getgenv()) or _G
	local mk = rawget(g, "getcustomasset") or rawget(g, "getsynasset")
	if type(mk) ~= "function" then return end
	for k, data in pairs(EMBED) do
		pcall(function()
			local path = "BackLockSfx_" .. k .. ".mp3"
			writefile(path, b64decode(data))
			local a = mk(path)
			if a ~= nil then EMBED_ASSET[k] = a end
		end)
	end
end

introBusy = false
function playIntro()
	if introBusy then return end
	introBusy = true
	main.Visible = false
	outfit.Visible = false
	reopen.Visible = false
	local pg = LP:WaitForChild("PlayerGui")
	local ig = Instance.new("ScreenGui")
	ig.Name = "BackLockIntroGui"
	ig.ResetOnSpawn = false
	ig.IgnoreGuiInset = true
	ig.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ig.DisplayOrder = 2147483647
	local cg = nil
	pcall(function() cg = game:GetService("CoreGui") end)
	local attached = false
	if cg then
		pcall(function()
			ig.Parent = cg
			attached = (ig.Parent == cg)
		end)
	end
	if not attached then ig.Parent = pg end
	introGuiRef = ig
	pcall(function() game:GetService("StarterGui"):SetCore("TopbarEnabled", false) end)
	local rs = game:GetService("RunService")
	local layer = Instance.new("Frame")
	layer.Size = UDim2.new(1, 0, 1, 0)
	layer.BackgroundColor3 = C.COLD
	layer.BackgroundTransparency = 0
	layer.BorderSizePixel = 0
	layer.Active = true
	layer.ZIndex = 1
	layer.Parent = ig

	local parts, strokes = {}, {}
	local function box(parent, w, h, col, x, y, z, r, rot, tr, keep)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = UDim2.new(0, w, 0, h)
		f.Position = UDim2.new(0.5, x, 0.5, y)
		f.BackgroundColor3 = col
		f.BackgroundTransparency = tr or 1
		f.BorderSizePixel = 0
		f.ZIndex = z or 10
		f.Parent = parent
		if rot then f.Rotation = rot end
		if r then corner(f, r) end
		if keep then f:SetAttribute("KeepAlpha", tr or 1) end
		table.insert(parts, f)
		return f
	end
	local function grp(parent, w, h, x, y)
		local g = Instance.new("Frame")
		g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Size = UDim2.new(0, w, 0, h)
		g.Position = UDim2.new(0.5, x, 0.5, y)
		g.BackgroundTransparency = 1
		g.ZIndex = 20
		g.Parent = parent
		return g
	end
	local function stroke(f, col, thick)
		local st = Instance.new("UIStroke")
		st.Thickness = thick or 2
		st.Color = col
		st.Transparency = 1
		st.Parent = f
		table.insert(strokes, st)
		return st
	end

	box(layer, 2400, 900, Color3.fromRGB(9, 24, 40), 0, -220, 2, 0, 0, 0)
	box(layer, 2400, 700, Color3.fromRGB(16, 42, 58), 0, 90, 2, 0, 0, 0.55)
	box(layer, 2400, 420, Color3.fromRGB(6, 16, 26), 0, 330, 2, 0, 0, 0.65)
	local moonHalo = box(layer, 300, 300, C.HAZE, 360, -250, 3, 150, 0, 0.88, true)
	local moon = box(layer, 108, 108, Color3.fromRGB(214, 232, 238), 360, -250, 4, 54, 0, 0.22, true)
	box(layer, 40, 40, Color3.fromRGB(198, 220, 230), 344, -262, 4, 20, 0, 0.30, true)
	box(layer, 26, 26, Color3.fromRGB(198, 220, 230), 378, -234, 4, 13, 0, 0.34, true)

	local clouds = {}
	for i = 1, 5 do
		local c = box(layer, 620 - i * 40, 130 + i * 18, Color3.fromRGB(12, 30, 44),
			-500 + i * 280, -300 + (i % 3) * 62, 3, 60, 0, 0.42, true)
		table.insert(clouds, { f = c, x = -500 + i * 280, y = -300 + (i % 3) * 62 })
	end

	local trees = {}
	for i = 1, 7 do
		local g = grp(layer, 130, 190, 0, 0)
		box(g, 74, 128, C.FIR, 0, 26, 5, 26)
		box(g, 56, 96, C.FIR, 0, -6, 5, 22)
		box(g, 38, 66, C.FIR, 0, -36, 5, 16)
		box(g, 12, 34, Color3.fromRGB(18, 44, 38), 0, 86, 5, 3)
		box(g, 66, 8, C.SNOW, 0, -34, 6, 4)
		box(g, 46, 6, C.SNOW, 0, -62, 6, 3)
		table.insert(trees, { g = g, x = (i - 1) * 230 - 690, y = 250 + (i % 2) * 28 })
	end

	local haze = {}
	for i = 1, 4 do
		local f = box(layer, 1700, 100 + i * 26, C.HAZE, 0, -160 + i * 120, 7, 46, 0, 0.92, true)
		table.insert(haze, { f = f, y = -160 + i * 120, ph = i })
	end

	local flakes = {}
	local function mkFlake(n, w, h, spd, z, alpha, rot)
		for i = 1, n do
			local f = box(layer, w, h, C.SNOW, 0, 0, z, 0, rot, 1)
			table.insert(flakes, {
				f = f, spd = spd, alpha = alpha,
				x = ((i * 61) % 101) / 101 * 1500,
				y = ((i * 43) % 101) / 101 * 980,
				ph = i * 1.7
			})
		end
	end
	mkFlake(46, 2, 2, 110, 8, 0.50, 0)
	mkFlake(34, 2, 12, 280, 9, 0.70, -26)
	mkFlake(22, 3, 22, 520, 10, 0.88, -26)

	local vign = {}
	for k = 1, 3 do
		table.insert(vign, box(layer, 2600, 70 + k * 54, C.COLD, 0, -440 + k * 22, 11, 0, 0, 1))
		table.insert(vign, box(layer, 2600, 70 + k * 54, C.COLD, 0, 440 - k * 22, 11, 0, 0, 1))
		table.insert(vign, box(layer, 70 + k * 54, 1100, C.COLD, -800 + k * 22, 0, 11, 0, 0, 1))
		table.insert(vign, box(layer, 70 + k * 54, 1100, C.COLD, 800 - k * 22, 0, 11, 0, 0, 1))
	end

	local shadow = box(layer, 760, 30, Color3.fromRGB(4, 12, 20), 0, 0, 12, 15, 0, 0.55, true)
	local sled = Instance.new("Frame")
	sled.AnchorPoint = Vector2.new(0.5, 0.5)
	sled.Size = UDim2.new(0, 1100, 0, 440)
	sled.BackgroundTransparency = 1
	sled.ZIndex = 20
	sled.Parent = layer
	local us = Instance.new("UIScale")
	us.Parent = sled
	local legs, heads, bells, tails, reins, spray = {}, {}, {}, {}, {}, {}
	local beardG, hatBall, noseGlow, giftG

	local function sleigh()
		local g = grp(sled, 460, 240, 170, 40)
		local body = box(g, 380, 94, ACCENT, 0, 8, 22, 26)
		stroke(body, C.GOLD, 3)
		box(g, 380, 14, C.SNOW, 0, -38, 23, 7)
		box(g, 350, 4, C.GOLD, 0, -16, 23, 2)
		box(g, 350, 4, C.GOLD, 0, 38, 23, 2)
		box(g, 74, 118, ACCENT, 158, -54, 23, 26)
		for k = 1, 3 do
			box(g, 18, 18, C.GOLD, 158, -92 + k * 34, 24, 9)
		end
		box(g, 420, 10, C.GOLD, 0, 74, 22, 5)
		box(g, 12, 10, C.GOLD, -206, 66, 22, 4, -40)
		box(g, 12, 10, C.GOLD, -214, 56, 22, 4, -72)
		box(g, 14, 9, C.GOLD, -218, 44, 22, 4, -104)
		box(g, 12, 60, C.GOLD, -116, 44, 22, 3)
		box(g, 12, 60, C.GOLD, 116, 44, 22, 3)
		for k = 1, 3 do
			local b = grp(g, 26, 26, -168 + k * 30, -34)
			box(b, 18, 18, C.GOLD, 0, 0, 25, 9)
			box(b, 6, 3, C.INK, 0, 6, 26, 1)
			box(b, 4, 4, C.SNOW, -5, -5, 26, 2)
			table.insert(bells, { f = b, ph = k * 1.8 })
		end
		giftG = grp(g, 130, 120, 54, -66)
		box(giftG, 116, 98, Color3.fromRGB(176, 150, 112), 0, 6, 25, 32)
		box(giftG, 76, 16, Color3.fromRGB(140, 116, 84), 0, -44, 26, 6)
		box(giftG, 84, 5, C.GOLD, 0, -36, 26, 2)
		box(giftG, 30, 30, C.GIFT, -30, -62, 26, 4, -16)
		box(giftG, 26, 26, ACCENT2, 2, -68, 26, 4, 6)
		box(giftG, 28, 28, ACCENT, 32, -60, 26, 4, 16)
		box(giftG, 6, 30, C.GOLD, -30, -62, 27, 2)
		box(giftG, 6, 26, C.GOLD, 2, -68, 27, 2)
		box(giftG, 116, 6, C.GOLD, 0, 30, 26, 3)
		for k = 1, 8 do
			local sp = box(g, 12, 5, C.SNOW, 232, 62, 24, 2, -20, 1)
			table.insert(spray, { f = sp, x = 232, y = 62, ph = k * 0.9 })
		end
	end

	local function santa()
		local g = grp(sled, 280, 340, -70, -56)
		local sbody = box(g, 138, 152, ACCENT, 0, 24, 24, 58)
		stroke(sbody, C.GOLD, 2)
		box(g, 30, 132, C.SNOW, 0, 24, 25, 8)
		box(g, 118, 26, C.SNOW, 0, -50, 25, 12)
		box(g, 140, 24, Color3.fromRGB(28, 26, 30), 0, 70, 25, 6)
		box(g, 30, 22, C.GOLD, 0, 70, 26, 5)
		box(g, 10, 10, C.INK, 0, 70, 27, 3)
		box(g, 40, 50, ACCENT, -34, 116, 24, 12)
		box(g, 40, 50, ACCENT, 34, 116, 24, 12)
		box(g, 50, 26, Color3.fromRGB(24, 22, 26), -34, 142, 25, 8)
		box(g, 50, 26, Color3.fromRGB(24, 22, 26), 34, 142, 25, 8)
		box(g, 34, 84, ACCENT, -78, 6, 24, 14, -38)
		box(g, 34, 84, ACCENT, 78, 6, 24, 14, 38)
		box(g, 28, 26, C.SNOW, -100, 48, 25, 10)
		box(g, 28, 26, C.SNOW, 100, 48, 25, 10)
		local hd = grp(g, 130, 130, 0, -104)
		box(hd, 88, 78, C.SKIN, 0, 0, 26, 36)
		box(hd, 16, 22, C.SKIN, -46, 6, 25, 8)
		box(hd, 16, 22, C.SKIN, 46, 6, 25, 8)
		box(hd, 20, 12, Color3.fromRGB(214, 138, 132), -28, 16, 27, 6)
		box(hd, 20, 12, Color3.fromRGB(214, 138, 132), 28, 16, 27, 6)
		box(hd, 22, 18, Color3.fromRGB(216, 142, 134), 0, 12, 27, 9)
		box(hd, 26, 7, C.SNOW, -24, -26, 28, 3, -14)
		box(hd, 26, 7, C.SNOW, 24, -26, 28, 3, 14)
		box(hd, 20, 6, C.INK, -24, -12, 28, 3, -20)
		box(hd, 20, 6, C.INK, 24, -12, 28, 3, 20)
		box(hd, 6, 6, C.SNOW, -27, -15, 29, 3)
		box(hd, 6, 6, C.SNOW, 21, -15, 29, 3)
		beardG = grp(hd, 110, 90, 0, 44)
		box(beardG, 92, 54, C.SNOW, 0, -2, 28, 28)
		box(beardG, 28, 46, C.SNOW, -36, -8, 28, 12, -16)
		box(beardG, 28, 46, C.SNOW, 36, -8, 28, 12, 16)
		box(beardG, 22, 30, C.SNOW, -26, 30, 28, 10, 10)
		box(beardG, 24, 34, C.SNOW, 0, 34, 28, 11)
		box(beardG, 22, 30, C.SNOW, 26, 30, 28, 10, -10)
		box(beardG, 28, 10, Color3.fromRGB(150, 62, 60), 0, -16, 29, 5)
		local hat = grp(hd, 130, 110, 0, -78)
		box(hat, 104, 30, ACCENT, 0, 8, 29, 14)
		box(hat, 86, 28, ACCENT, -6, -16, 29, 13)
		box(hat, 66, 28, ACCENT, -12, -40, 29, 12)
		box(hat, 46, 26, ACCENT, -18, -60, 29, 11)
		box(hat, 108, 16, C.SNOW, 0, 24, 30, 8)
		hatBall = grp(hat, 34, 34, -26, -78)
		box(hatBall, 26, 26, C.SNOW, 0, 0, 31, 13)
		box(hatBall, 8, 8, Color3.fromRGB(255, 255, 255), -6, -6, 32, 4)
		return g
	end

	local function deer(cx, lead, ph)
		local g = grp(sled, 260, 280, cx, -6)
		box(g, 158, 82, C.FUR, 0, 22, 22, 38)
		box(g, 126, 36, C.FUR2, 0, 38, 23, 18)
		box(g, 114, 12, C.FUR2, -8, -12, 23, 6)
		box(g, 44, 78, C.FUR, -64, -24, 22, 14, -26)
		box(g, 64, 10, ACCENT, -58, -14, 24, 5, -20)
		local bl = grp(g, 26, 26, -54, -2)
		box(bl, 18, 18, C.GOLD, 0, 0, 25, 9)
		box(bl, 5, 3, C.INK, 0, 6, 26, 1)
		table.insert(bells, { f = bl, ph = ph + 4.1 })
		local hd = grp(g, 140, 150, -96, -66)
		box(hd, 82, 50, C.FUR, 0, 2, 24, 22)
		box(hd, 46, 32, C.FUR2, -32, 14, 25, 14)
		box(hd, 24, 18, Color3.fromRGB(78, 56, 42), -52, 12, 26, 8)
		box(hd, 10, 3, C.INK, -48, 22, 27, 1)
		box(hd, 10, 10, C.INK, -8, -10, 27, 5)
		box(hd, 3, 3, C.SNOW, -9, -11, 28, 1)
		box(hd, 22, 12, C.FUR, 22, -18, 25, 6, -30)
		box(hd, 20, 11, C.FUR, 8, -22, 25, 6, 16)
		if lead then
			box(hd, 16, 16, Color3.fromRGB(232, 68, 60), -56, 10, 28, 8)
			noseGlow = box(hd, 44, 44, Color3.fromRGB(232, 68, 60), -56, 10, 27, 22, 0, 0.72, true)
			box(hd, 5, 5, Color3.fromRGB(255, 190, 180), -59, 7, 29, 2)
		end
		for side = -1, 1, 2 do
			local ax = side * 16
			box(hd, 6, 66, Color3.fromRGB(198, 174, 132), ax - side * 8, -58, 23, 3, -side * 16)
			box(hd, 6, 46, Color3.fromRGB(198, 174, 132), ax + side * 12, -92, 23, 3, side * 24)
			for k = 1, 4 do
				box(hd, 5, 26 - k * 2, Color3.fromRGB(198, 174, 132),
					ax + side * (16 + k * 5), -78 - k * 12, 23, 2, side * (52 - k * 6))
			end
		end
		table.insert(heads, { f = hd, ph = ph })
		local tl = grp(g, 30, 40, 80, 4)
		box(tl, 18, 30, C.FUR, 0, 0, 23, 9, 32)
		box(tl, 12, 12, C.SNOW, 4, 12, 24, 6)
		table.insert(tails, { f = tl, ph = ph + 2.2 })
		for k = 1, 4 do
			local lx = -46 + (k % 2) * 82 + (k > 2 and 8 or 0)
			local lg = Instance.new("Frame")
			lg.AnchorPoint = Vector2.new(0.5, 0)
			lg.Size = UDim2.new(0, 40, 0, 130)
			lg.Position = UDim2.new(0.5, lx, 0.5, 56)
			lg.BackgroundTransparency = 1
			lg.ZIndex = 21
			lg.Parent = g
			box(lg, 14, 58, C.FUR, 0, 28, 21, 5)
			box(lg, 10, 50, C.FUR2, 0, 78, 21, 4)
			box(lg, 20, 13, Color3.fromRGB(42, 34, 30), 0, 106, 22, 3)
			table.insert(legs, { f = lg, ph = ph + k * 1.6 })
		end
	end

	deer(-620, true, 0)
	deer(-400, false, 2.4)
	santa()
	sleigh()
	for k = 1, 2 do
		local r = box(sled, 300, 3, C.GOLD, -250, -22 + k * 14, 23, 1, 8 + k * 3, 1)
		table.insert(reins, { f = r, rot = 8 + k * 3 })
	end

	local DUR = 3.4
	local t = 0
	local laughed = false
	local conn
	local cam = workspace.CurrentCamera
	local W = (cam and cam.ViewportSize.X) or 1280
	local H = (cam and cam.ViewportSize.Y) or 720
	us.Scale = math.max(W / 1200, H / 600)
	local halfW = 550 * us.Scale

	conn = rs.RenderStepped:Connect(function(dt)
		t = t + dt
		local fi = math.min(t / 0.26, 1)
		local fo = math.min((DUR - t) / 0.42, 1)
		local a = math.max(0, math.min(fi, fo))
		local raw = math.min(t / DUR, 1)
		local prog = math.pow(raw, 1.22)
		local bob = math.sin(t * 10.5) * 9 + math.sin(t * 23) * 3
		local sx = W + halfW - (W + halfW * 2) * prog
		local sy = H * 0.58 + bob
		layer.BackgroundTransparency = 1 - a
		for _, f in ipairs(parts) do
			if not (f == shadow or f == moonHalo or f == moon) then
				local ka = f:GetAttribute("KeepAlpha")
				if ka then
					f.BackgroundTransparency = 1 - a * (1 - ka)
				else
					f.BackgroundTransparency = 1 - a
				end
			end
		end
		for _, st in ipairs(strokes) do st.Transparency = 1 - a end
		moonHalo.BackgroundTransparency = 1 - a * 0.12
		moon.BackgroundTransparency = 1 - a * 0.78
		for i, c in ipairs(clouds) do
			c.f.Position = UDim2.new(0.5, c.x - prog * (180 + i * 26), 0.5,
				c.y + math.sin(t * 0.8 + i) * 8)
		end
		for i, tr in ipairs(trees) do
			tr.g.Position = UDim2.new(0.5, tr.x - prog * 90, 0.5, tr.y)
		end
		for i, hz in ipairs(haze) do
			hz.f.Position = UDim2.new(0.5, math.sin(t * 0.7 + hz.ph) * 160 - prog * 300,
				0.5, hz.y + math.sin(t * 1.2 + hz.ph) * 14)
		end
		for i, d in ipairs(flakes) do
			d.x = d.x - d.spd * dt
			d.y = d.y + d.spd * 0.36 * dt
			if d.x < -40 then d.x = W + 40 end
			if d.y > H + 40 then d.y = -40 end
			d.f.Position = UDim2.new(0, d.x + math.sin(t * 1.9 + d.ph) * 8, 0, d.y)
			d.f.BackgroundTransparency = 1 - a * d.alpha
		end
		for i, v in ipairs(vign) do
			v.BackgroundTransparency = 1 - a * (0.10 + 0.11 * ((i - 1) % 3 + 1))
				+ math.sin(t * 2.2) * 0.02
		end
		sled.Position = UDim2.new(0, sx, 0, sy)
		sled.Rotation = -1.4 + math.sin(t * 7.5) * 1.8
		shadow.Position = UDim2.new(0, sx + 30, 0, H * 0.83)
		shadow.Size = UDim2.new(0, 760 * us.Scale * (1 - math.abs(bob) * 0.004), 0, 30 * us.Scale)
		shadow.BackgroundTransparency = 1 - a * 0.45
		for _, l in ipairs(legs) do l.f.Rotation = math.sin(t * 13 + l.ph) * 26 end
		for _, h in ipairs(heads) do h.f.Rotation = math.sin(t * 10.5 + h.ph) * 4 end
		for _, b in ipairs(bells) do b.f.Rotation = math.sin(t * 15 + b.ph) * 14 end
		for _, tl in ipairs(tails) do tl.f.Rotation = 32 + math.sin(t * 11 + tl.ph) * 16 end
		for _, r in ipairs(reins) do r.f.Rotation = r.rot + math.sin(t * 9) * 4 end
		if beardG then beardG.Rotation = math.sin(t * 8.5) * 5 end
		if hatBall then
			hatBall.Rotation = math.sin(t * 9) * 12
			hatBall.Position = UDim2.new(0.5, -26, 0.5, -78 + math.sin(t * 10) * 3)
		end
		if noseGlow then
			local g = 1 + math.sin(t * 6) * 0.22
			noseGlow.Size = UDim2.new(0, 44 * g, 0, 44 * g)
		end
		if giftG then giftG.Rotation = math.sin(t * 7) * 3 end
		for i, sp in ipairs(spray) do
			local q = (t * 1.6 + sp.ph) % 1
			sp.f.Position = UDim2.new(0.5, 232 + q * 260, 0.5, 62 - q * 120 + math.sin(q * 9) * 12)
			sp.f.BackgroundTransparency = 1 - a * (1 - q) * 0.9
		end
		if not laughed and t >= 0.30 then
			laughed = true
			playSfx("laugh")
		end
		if t >= DUR then
			conn:Disconnect()
			pcall(function() game:GetService("StarterGui"):SetCore("TopbarEnabled", true) end)
			pcall(function() ig:Destroy() end)
			introGuiRef = nil
			main.Visible = true
			outfit.Visible = State.OutfitOpen
			introBusy = false
		end
	end)
	playSfx("open")
end


reopen = button(gui, "菜单", UDim2.new(0, 38, 0, 38), ACCENT)
reopen.AnchorPoint = Vector2.new(0.5, 0.5)
reopen.Position = UDim2.new(0.5, 0, 0.5, 0)
reopen.TextSize = 9
reopen:SetAttribute("NoSfx", true)
reopen.TextColor3 = C.INK
reopen.Visible = false
corner(reopen, 19)

main = Instance.new("Frame")
main.Size = UDim2.new(0, BASE_W, 0, BASE_H)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.Active = true
main.BackgroundColor3 = C.PANEL
corner(main, 10)
stroke(main)
main.Parent = gui

title = Instance.new("Frame")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = C.BG
title.Active = true
corner(title, 10)
title.Parent = main
hlMark = Instance.new("Frame")
hlMark.AnchorPoint = Vector2.new(0.5, 0.5)
hlMark.Position = UDim2.new(0, 15, 0, 15)
hlMark.Size = UDim2.new(0, 4, 0, 4)
hlMark.BackgroundColor3 = ACCENT2
hlMark.ZIndex = 3
hlMark.Parent = title
corner(hlMark, 2)
for i = 1, 3 do
	local ln = Instance.new("Frame")
	ln.AnchorPoint = Vector2.new(0.5, 0.5)
	ln.Position = UDim2.new(0, 15, 0, 15)
	ln.Size = UDim2.new(0, 15, 0, 1.5)
	ln.Rotation = (i - 1) * 60
	ln.BackgroundColor3 = C.SNOW
	ln.ZIndex = 2
	ln.Parent = title
end
tLabel = label(title, "菜单", 30, 11)
tLabel.Position = UDim2.new(0, 28, 0, 0)
tLabel.Size = UDim2.new(1, -92, 0, 30)
bFold = button(title, "收", UDim2.new(0, 30, 0, 22), C.ROW)
bFold.Position = UDim2.new(1, -64, 0, 4)
bFold:SetAttribute("NoSfx", true)
bClose = button(title, "关闭", UDim2.new(0, 30, 0, 22), C.ROW)
bClose.Position = UDim2.new(1, -32, 0, 4)
bClose.TextSize = 9
bClose:SetAttribute("NoSfx", true)

nav = Instance.new("Frame")
nav.Position = UDim2.new(0, 0, 0, 30)
nav.Size = UDim2.new(1, 0, 0, 28)
nav.BackgroundTransparency = 1
nav.Parent = main
bDraw = button(nav, "绘制", UDim2.new(0.25, -10, 0, 22), ACCENT)
bDraw.Position = UDim2.new(0, 6, 0, 3)
bDraw.TextColor3 = C.INK
bFunc = button(nav, "功能", UDim2.new(0.25, -10, 0, 22), C.ROW)
bFunc.Position = UDim2.new(0.25, 2, 0, 3)
bAim = button(nav, "辅描", UDim2.new(0.25, -10, 0, 22), C.ROW)
bAim.Position = UDim2.new(0.5, -2, 0, 3)
bSet = button(nav, "设置", UDim2.new(0.25, -10, 0, 22), C.ROW)
bSet.Position = UDim2.new(0.75, -6, 0, 3)

body = Instance.new("Frame")
body.Position = UDim2.new(0, 0, 0, 58)
body.Size = UDim2.new(1, 0, 1, -58)
body.BackgroundTransparency = 1
body.ClipsDescendants = true
body.Parent = main

ScrollCols = {}

function dualPage()
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Parent = body
	local function col(x)
		local s = Instance.new("ScrollingFrame")
		s.Position = UDim2.new(0, x, 0, 0)
		s.Size = UDim2.new(0, 100, 1, 0)
		s.BackgroundTransparency = 1
		s.ScrollBarThickness = 2
		s.ScrollBarImageColor3 = C.LINE
		s.BorderSizePixel = 0
		s.ClipsDescendants = true
		s.Parent = holder
		table.insert(ScrollCols, s)
		return s
	end
	local L = col(7)
	local R = col(120)
	return holder, L, R
end

hDraw, pDrawL, pDrawR = dualPage()
hFunc, pFuncL, pFuncR = dualPage()
hAim,  pAimL,  pAimR  = dualPage()
hSet,  pSetL,  pSetR  = dualPage()
hFunc.Visible = false
hAim.Visible = false
hSet.Visible = false

function switch(which)
	hDraw.Visible = which == "draw"
	hFunc.Visible = which == "func"
	hAim.Visible  = which == "aim"
	hSet.Visible  = which == "set"
	for _, s in ipairs(ScrollCols) do
		s.CanvasPosition = Vector2.new(0, 0)
	end
	bDraw.BackgroundColor3 = which == "draw" and ACCENT or C.ROW
	bDraw.TextColor3 = which == "draw" and C.INK or C.TXT
	bFunc.BackgroundColor3 = which == "func" and ACCENT or C.ROW
	bFunc.TextColor3 = which == "func" and C.INK or C.TXT
	bAim.BackgroundColor3  = which == "aim"  and ACCENT or C.ROW
	bAim.TextColor3  = which == "aim"  and C.INK or C.TXT
	bSet.BackgroundColor3  = which == "set"  and ACCENT or C.ROW
	bSet.TextColor3  = which == "set"  and C.INK or C.TXT
end
bDraw.MouseButton1Click:Connect(function() switch("draw") end)
bFunc.MouseButton1Click:Connect(function() switch("func") end)
bAim.MouseButton1Click:Connect(function() switch("aim") end)
bSet.MouseButton1Click:Connect(function() switch("set") end)

gMain     = group(pFuncL)
gTarget   = group(pFuncR)
gTune     = group(pSetL)
gFlags    = group(pSetR)
gDraw     = group(pDrawL)
gDrawTeam = group(pDrawR)
gAim      = group(pAimL)
gAimTeam  = group(pAimR)

caption(gMain, "主控")
r1 = row(gMain, 28)
tgMaster = toggle(r1, "锁定玩家背身", false, function(v)
	State.Master = v
	if not v then destroyRing(); State.Locked = nil end
end)
tgMaster.Frame.Size = UDim2.new(1, -62, 0, 26)
bQuick = button(r1, "快捷", UDim2.new(0, 58, 0, 26), C.ROW)

caption(gMain, "参数")
sDist  = slider(gMain, "贴背距离", 0.5, 20, Config.Distance, "%.1f", function(v) Config.Distance = v end)
sRange = slider(gMain, "魂环范围（半径）", 3, 80, Config.Range, "%.0f", function(v) Config.Range = v end)
nSpeed = numberInput(gMain, "瞬移速度", Config.TeleportSpeed,
	function(v) Config.TeleportSpeed = v end)

caption(gMain, "飞行")
bFly = button(gMain, "飞行", UDim2.new(1, 0, 0, 28), C.ROW)
tgFlyAdvOpt = toggle(gMain, "高级飞行", false, function(v)
	State.FlyAdvOpt = v
	tgFlyVert.Frame.Visible = v
	bFlySetPos.Visible = v
	if not v then
		State.FlyVert = false
		State.FlyAdvY = 0
		joyKnobY = 0
		joyDragging = false
		tgFlyVert.Set(false, false)
		flyJoy.Visible = false
	end
	flyWin:SetAttribute("FullH", v and 158 or 96)
	if flyWin.Size.Y.Offset > 30 then
		flyWin.Size = UDim2.new(0, 198, 0, v and 158 or 96)
	end
end)

caption(gMain, "移动")
tgInfJump = toggle(gMain, "无限跳", false, function(v) State.InfJump = v end)
tgNoclip = toggle(gMain, "穿墙", false, function(v)
	State.Noclip = v
	if not v then restoreExtras() end
end)
tgLockHeight = toggle(gMain, "锁定上下高度", false, function(v)
	State.LockHeight = v
	if v then
		local h = hrp()
		State.LockY = h and h.Position.Y or nil
	else
		State.LockY = nil
	end
end)

caption(gTarget, "目标玩家")
tRow = row(gTarget, 96)
list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -62, 0, 96)
list.BackgroundColor3 = C.BG
list.ScrollBarThickness = 2
list.ScrollBarImageColor3 = C.LINE
list.BorderSizePixel = 0
list:SetAttribute("NoDrag", true)
corner(list, 5)
list.Parent = tRow
lList = Instance.new("UIListLayout")
lList.Padding = UDim.new(0, 2)
lList.SortOrder = Enum.SortOrder.LayoutOrder
lList.Parent = list
pad(list, 3, 3, 3, 3)
function resizeList()
	list.CanvasSize = UDim2.new(0, 0, 0, lList.AbsoluteContentSize.Y + 6)
end
lList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeList)
task.defer(resizeList)
bRefresh = button(tRow, "刷新\n玩家", UDim2.new(0, 56, 0, 96), C.ROW)
bRefresh.TextSize = 10

function pname(p)
	local ok, s = pcall(function()
		return Config.UseDisplayName and p.DisplayName or p.Name
	end)
	return ok and s or "?"
end
function refreshPlayers()
	for _, c in ipairs(list:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local function add(text, player)
		local b = button(list, text, UDim2.new(1, -6, 0, 22), C.ROW)
		b.TextXAlignment = Enum.TextXAlignment.Left
		local sel = (player == nil and State.Target == nil)
			or (player ~= nil and State.Target == player)
		if sel then
			b.BackgroundColor3 = ACCENT
			b.TextColor3 = C.INK
			b.Font = Enum.Font.GothamBold
		end
		b.MouseButton1Click:Connect(function()
			State.Target = player
			refreshPlayers()
		end)
	end
	add("无 自动选范围内最近", nil)
	local names = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then table.insert(names, p) end
	end
	table.sort(names, function(a, b) return pname(a):lower() < pname(b):lower() end)
	for _, p in ipairs(names) do add(pname(p), p) end
end
bRefresh.MouseButton1Click:Connect(refreshPlayers)
Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(function(p)
	if State.Target == p then State.Target = nil end
	refreshPlayers()
end)
refreshPlayers()

caption(gTune, "运行调参")
sInt   = slider(gTune, "目标刷新间隔 (s)", 0.05, 1.5, Config.Interval, "%.2f", function(v) Config.Interval = v end)
sHue   = slider(gTune, "变色速度", 0.01, 1.0, Config.HueSpeed, "%.2f", function(v) Config.HueSpeed = v end)
sHigh  = slider(gTune, "魂环离地", -1, 3, Config.RingHeight, "%.2f", function(v) Config.RingHeight = v end)
sAlpha = slider(gTune, "魂环不透明度", 0.1, 1.0, Config.RingAlpha, "%.2f", function(v) Config.RingAlpha = v end)

caption(gFlags, "开关")

tgNoFall = toggle(gFlags, "删除坠落伤害", true, function(v)
	State.NoFallDamage = v
	setAntiFall(v)
end)

tgFling = toggle(gFlags, "防甩飞", true, function(v)
	State.AntiFling = v
	setAntiFling(v)
end)
tgRing = toggle(gFlags, "显示魂环", true, function(v) Config.ShowRing = v end)
tgName = toggle(gFlags, "列表用显示名 DisplayName", false, function(v)
	Config.UseDisplayName = v
	refreshPlayers()
end)
tgIgnore = toggle(gFlags, "锁定目标无视范围", false, function(v) Config.IgnoreRange = v end)
tgReopen = toggle(gFlags, "关闭后显示唤出球", false, function(v) State.KeepReopen = v end)
tgSfx = toggle(gFlags, "点击音效", true, function(v) State.SfxOn = v end)
sSfxVol = slider(gFlags, "音效音量", 0, 1.5, 0.75, "%.2f", function(v)
	SFX_VOL = v
	playSfx("tick")
end)
bSfxMode = button(gFlags, "音效方案 社区", UDim2.new(1, 0, 0, 28), C.ROW)
bSfxMode:SetAttribute("NoSfx", true)
paintSfxMode = function()
	bSfxMode.Text = "音效方案 " .. (SFX_LABEL[State.SfxMode] or "社区")
end
bSfxMode.MouseButton1Click:Connect(function()
	local i = 1
	for n, m in ipairs(SFX_MODES) do
		if m == State.SfxMode then i = n end
	end
	State.SfxMode = SFX_MODES[i % #SFX_MODES + 1]
	for _, o in pairs(sfxCache) do pcall(function() o:Destroy() end) end
	sfxCache = {}
	paintSfxMode()
	playSfx("tick")
end)
bIntro = button(gFlags, "播放启动动画", UDim2.new(1, 0, 0, 28), C.ROW)
bIntro.MouseButton1Click:Connect(function()
	if playIntro then playIntro() end
end)
bReset = button(gFlags, "恢复默认配置", UDim2.new(1, 0, 0, 28), C.ROW)
bReset.MouseButton1Click:Connect(function()
	for k, v in pairs(DEFAULTS) do Config[k] = v end
	sInt.Set(DEFAULTS.Interval);    sHue.Set(DEFAULTS.HueSpeed)
	sHigh.Set(DEFAULTS.RingHeight); sAlpha.Set(DEFAULTS.RingAlpha)
	sDist.Set(DEFAULTS.Distance);   sRange.Set(DEFAULTS.Range)
	nSpeed.Set(DEFAULTS.TeleportSpeed)
	sAimR.Set(DEFAULTS.AimRadius); sAimS.Set(DEFAULTS.AimSmooth)
	sAimD.Set(DEFAULTS.AimDist);  sAimSpeed.Set(DEFAULTS.AimSpeed)
	sCrossSize.Set(DEFAULTS.CrossSize); sCrossThick.Set(DEFAULTS.CrossThick)
	sCrossLen.Set(DEFAULTS.CrossLen)
	sTouchAlpha.Set(DEFAULTS.TouchAlpha)
	sSfxVol.Set(DEFAULTS.SfxVol)
	nFlySpeed.Set(DEFAULTS.FlySpeed)
	updateCross()
	tgNoFall.Set(true, false); tgFling.Set(true, false); tgRing.Set(true, false)
	tgName.Set(false, false);  tgIgnore.Set(false, false)
	tgReopen.Set(false, false)
	tgSfx.Set(true, false)
	tgDrawInit.Set(false, false); tgDrawHL.Set(false, false)
	tgDrawRay.Set(false, false);  tgDrawName.Set(false, false)
	tgDrawDispName.Set(false, false); tgDrawTeam.Set(false, false)
	tgAim.Set(false, false); tgAimTouch.Set(false, false); tgAimTeam.Set(false, false)
	tgAimCover.Set(false, false)
	tgAimLeak.Set(false, false)
	tgSfx.Set(true, false)
	tgDrawBox.Set(false, false); tgDrawDist.Set(false, false)
	tgInfJump.Set(false, false); tgNoclip.Set(false, false)
	tgLockHeight.Set(false, false)
	tgFly.Set(false, false); tgFlyVert.Set(false, false)
	tgFlyAdvOpt.Set(false, false)
	if stopFly then stopFly() end
	paintRaySide()
	applyTouchAlpha()
	State.AimMode = "cross"
	State.AimPart = "body"
	paintMode()
	paintAimPart()
	State.NoFallDamage = true
	State.AntiFling = true
	State.KeepReopen = false
	State.SfxOn = true
	SFX_VOL = DEFAULTS.SfxVol
	State.SfxMode = "community"
	paintSfxMode()
	State.DrawInit = false
	State.DrawHL = false
	State.DrawRay = false
	State.DrawName = false
	State.DrawDispName = false
	State.DrawTeam = false
	State.Aim = false
	State.AimTouch = false
	State.AimHolding = false
	State.AimTarget = nil
	State.AimRec = nil
	State.AimCamCF = nil
	State.AimCamDist = nil
	State.AimCamLift = nil
	State.AimCurR = DEFAULTS.AimRadius
	State.AimCover = false
	State.AimLeak = false
	State.DrawRaySide = "top"
	State.DrawBox = false
	State.DrawDist = false
	State.InfJump = false
	State.Noclip = false
	State.LockHeight = false
	State.LockY = nil
	State.TouchDots = {}
	State.TouchSel = 1
	leakWP = {}
	restoreExtras()
	refreshTouchDots()
	State.Fly = false
	State.FlyAdvOpt = false
	State.FlyVert = false
	tgFlyVert.Frame.Visible = false
	bFlySetPos.Visible = false
	flyWin:SetAttribute("FullH", 96)
	if flyWin.Size.Y.Offset > 30 then flyWin.Size = UDim2.new(0, 198, 0, 96) end
	State.FlyAdvY = 0
	joyKnobY = 0
	joyDragging = false
	aimRing.Visible = false
	crossHolder.Visible = false
	for _, f in ipairs(touchFrames) do f.Visible = false end
	aimSetLayer.Visible = false
	flyJoy.Visible = false
	flySetLayer.Visible = false
	flyWin.Visible = false
	clearDraw()
	setAntiFall(true)
	setAntiFling(true)
	refreshPlayers()
end)

bPurge = button(gFlags, "清除上次残骸", UDim2.new(1, 0, 0, 28), C.ROW)
bPurge.MouseButton1Click:Connect(function()
	purgeRemnants()
	bPurge.Text = "已清理"
	task.delay(1.2, function()
		if bPurge and bPurge.Parent then bPurge.Text = "清除上次残骸" end
	end)
end)

caption(gDraw, "初始优化")
tgDrawInit = toggle(gDraw, "初始优化", false, function(v)
	State.DrawInit = v
	if not v then clearDraw() end
end)
caption(gDraw, "绘制项")
tgDrawHL = toggle(gDraw, "高光", false, function(v) State.DrawHL = v end)
tgDrawRay = toggle(gDraw, "射线", false, function(v) State.DrawRay = v end)
tgDrawName = toggle(gDraw, "显示用户名", false, function(v) State.DrawName = v end)
tgDrawDispName = toggle(gDraw, "名字", false, function(v) State.DrawDispName = v end)

caption(gDrawTeam, "队伍")
tgDrawTeam = toggle(gDrawTeam, "队伍判定", false, function(v)
	State.DrawTeam = v
	if tgAimTeam then tgAimTeam.Set(v, false) end
end)
caption(gDrawTeam, "射线起点")
raySideRow = row(gDrawTeam, 28)
bRayTop = button(raySideRow, "顶部", UDim2.new(0.5, -4, 0, 26), ACCENT)
bRayTop.TextColor3 = C.INK
bRayBottom = button(raySideRow, "底部", UDim2.new(0.5, -4, 0, 26), C.ROW)
paintRaySide = function()
	local a = State.DrawRaySide == "top"
	bRayTop.BackgroundColor3 = a and ACCENT or C.ROW
	bRayTop.TextColor3 = a and C.INK or C.TXT
	bRayBottom.BackgroundColor3 = (not a) and ACCENT or C.ROW
	bRayBottom.TextColor3 = (not a) and C.INK or C.TXT
end
bRayTop.MouseButton1Click:Connect(function() State.DrawRaySide = "top"; paintRaySide() end)
bRayBottom.MouseButton1Click:Connect(function() State.DrawRaySide = "bottom"; paintRaySide() end)
caption(gDrawTeam, "绘制项")
tgDrawBox = toggle(gDrawTeam, "边框", false, function(v) State.DrawBox = v end)
tgDrawDist = toggle(gDrawTeam, "距离", false, function(v) State.DrawDist = v end)

caption(gAim, "辅瞄")
tgAim = toggle(gAim, "开启辅瞄", false, function(v)
	State.Aim = v
	State.AimTarget = nil
	State.AimRec = nil
	State.AimCamCF = nil
	State.AimCamDist = nil
	State.AimCamLift = nil
	State.AimCurR = Config.AimRadius
	aimRing.Visible = v
	crossHolder.Visible = v
	refreshTouchDots()
end)
tgAimTouch = toggle(gAim, "触摸功能", false, function(v)
	State.AimTouch = v
	State.AimHolding = false
	if v and #State.TouchDots == 0 then
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
		addTouchDot(vp and Vector2.new(vp.X * 0.78, vp.Y * 0.7) or Vector2.new(500, 400), 55)
	end
	refreshTouchDots()
end)
sTouchAlpha = slider(gAim, "触摸球可见度", 0, 1, Config.TouchAlpha, "%.2f", function(v)
	Config.TouchAlpha = v
	applyTouchAlpha()
end)
caption(gAim, "漏打")
tgAimLeak = toggle(gAim, "漏打模式", false, function(v)
	State.AimLeak = v
	leakWP = {}
	State.AimTarget = nil
end)
bAimTouchSet = button(gAim, "触摸设置", UDim2.new(1, 0, 0, 28), C.ROW)

caption(gAim, "锁定目标方式")
modeRow = row(gAim, 28)
bModeCross = button(modeRow, "准星", UDim2.new(0.5, -4, 0, 26), ACCENT)
bModeCross.TextColor3 = C.INK
bModeNear = button(modeRow, "最近玩家", UDim2.new(0.5, -4, 0, 26), C.ROW)
paintMode = function()
	local a = State.AimMode == "cross"
	bModeCross.BackgroundColor3 = a and ACCENT or C.ROW
	bModeCross.TextColor3 = a and C.INK or C.TXT
	bModeNear.BackgroundColor3 = (not a) and ACCENT or C.ROW
	bModeNear.TextColor3 = (not a) and C.INK or C.TXT
	State.AimTarget = nil
end
bModeCross.MouseButton1Click:Connect(function() State.AimMode = "cross"; paintMode() end)
bModeNear.MouseButton1Click:Connect(function() State.AimMode = "near"; paintMode() end)

caption(gAim, "锁定部位")
partRow = row(gAim, 28)
bAimPartHead = button(partRow, "头部", UDim2.new(0.5, -4, 0, 26), C.ROW)
bAimPartBody = button(partRow, "身体", UDim2.new(0.5, -4, 0, 26), ACCENT)
bAimPartBody.TextColor3 = C.INK
paintAimPart = function()
	local a = State.AimPart == "head"
	bAimPartHead.BackgroundColor3 = a and ACCENT or C.ROW
	bAimPartHead.TextColor3 = a and C.INK or C.TXT
	bAimPartBody.BackgroundColor3 = (not a) and ACCENT or C.ROW
	bAimPartBody.TextColor3 = (not a) and C.INK or C.TXT
	State.AimTarget = nil
end
bAimPartHead.MouseButton1Click:Connect(function() State.AimPart = "head"; paintAimPart() end)
bAimPartBody.MouseButton1Click:Connect(function() State.AimPart = "body"; paintAimPart() end)

caption(gAim, "参数")
sAimR = slider(gAim, "圈大小", 30, 400, Config.AimRadius, "%.0f", function(v) Config.AimRadius = v end)
sAimS = slider(gAim, "平滑度", 0.01, 1.0, Config.AimSmooth, "%.2f", function(v) Config.AimSmooth = v end)
sAimD = slider(gAim, "距离", 10, 1000, Config.AimDist, "%.0f", function(v) Config.AimDist = v end)
sAimSpeed = slider(gAim, "锁定速度", 1, 60, Config.AimSpeed, "%.0f", function(v) Config.AimSpeed = v end)

caption(gAimTeam, "队伍")
tgAimTeam = toggle(gAimTeam, "队伍判定", false, function(v)
	State.DrawTeam = v
	if tgDrawTeam then tgDrawTeam.Set(v, false) end
end)
caption(gAimTeam, "判定")
tgAimCover = toggle(gAimTeam, "掩体判断", false, function(v)
	State.AimCover = v
	State.AimTarget = nil
end)
caption(gAimTeam, "准星")
sCrossSize = slider(gAimTeam, "准星大小", 0.4, 3, Config.CrossSize, "%.2f", function(v) Config.CrossSize = v; if updateCross then updateCross() end end)
sCrossThick = slider(gAimTeam, "准星粗度", 1, 8, Config.CrossThick, "%.1f", function(v) Config.CrossThick = v; if updateCross then updateCross() end end)
sCrossLen = slider(gAimTeam, "准星长度", 3, 40, Config.CrossLen, "%.0f", function(v) Config.CrossLen = v; if updateCross then updateCross() end end)

aimRing = Instance.new("Frame")
aimRing.Name = "AimRing"
aimRing.AnchorPoint = Vector2.new(0.5, 0.5)
aimRing.Position = UDim2.new(0.5, 0, 0.5, 0)
aimRing.Size = UDim2.new(0, 240, 0, 240)
aimRing.BackgroundTransparency = 1
aimRing.ZIndex = 40
aimRing.Visible = false
aimRing.Parent = gui
aimCorner = Instance.new("UICorner")
aimCorner.CornerRadius = UDim.new(0.5, 0)
aimCorner.Parent = aimRing
aimStroke = Instance.new("UIStroke")
aimStroke.Thickness = 2
aimStroke.Color = ACCENT
aimStroke.Parent = aimRing

crossHolder = Instance.new("Frame")
crossHolder.Name = "AimCross"
crossHolder.AnchorPoint = Vector2.new(0.5, 0.5)
crossHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
crossHolder.Size = UDim2.new(0, 0, 0, 0)
crossHolder.BackgroundTransparency = 1
crossHolder.ZIndex = 42
crossHolder.Visible = false
crossHolder.Parent = gui
crossH = Instance.new("Frame")
crossH.AnchorPoint = Vector2.new(0.5, 0.5)
crossH.Position = UDim2.new(0.5, 0, 0.5, 0)
crossH.BackgroundColor3 = ACCENT
crossH.ZIndex = 42
crossH.Parent = crossHolder
crossV = Instance.new("Frame")
crossV.AnchorPoint = Vector2.new(0.5, 0.5)
crossV.Position = UDim2.new(0.5, 0, 0.5, 0)
crossV.BackgroundColor3 = ACCENT
crossV.ZIndex = 42
crossV.Parent = crossHolder
updateCross = function()
	local L = Config.CrossLen * Config.CrossSize * 2
	local T = math.max(Config.CrossThick * Config.CrossSize, 1)
	crossH.Size = UDim2.new(0, L, 0, T)
	crossV.Size = UDim2.new(0, T, 0, L)
end
updateCross()

touchFrames = {}
aimSetDots = {}
touchPts = {}
touchPtOrder = {}
touchZoom = nil
touchDrag = nil
leakWP = {}
extraCC = {}
extraAcc = 0
leakSweep = 0

function newCircle(parent, r, z, alpha)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.new(0, r * 2, 0, r * 2)
	f.BackgroundColor3 = ACCENT
	f.BackgroundTransparency = alpha
	f.BorderSizePixel = 0
	f.ZIndex = z
	f.Parent = parent
	local u = Instance.new("UICorner")
	u.CornerRadius = UDim.new(0.5, 0)
	u.Parent = f
	return f
end

function addTouchDot(p, r)
	table.insert(State.TouchDots, { x = p.X, y = p.Y, r = r or 55 })
	State.TouchSel = #State.TouchDots
	return State.TouchDots[#State.TouchDots]
end

function applyTouchAlpha()
	local a = 1 - math.clamp(Config.TouchAlpha, 0, 1)
	for _, f in ipairs(touchFrames) do
		pcall(function() f.BackgroundTransparency = a end)
	end
end

function refreshTouchDots()
	for _, f in ipairs(touchFrames) do pcall(function() f:Destroy() end) end
	touchFrames = {}
	local show = State.AimTouch and State.Aim
	for _, d in ipairs(State.TouchDots) do
		local f = newCircle(gui, d.r, 43, 1 - math.clamp(Config.TouchAlpha, 0, 1))
		f.Name = "AimTouchDot"
		f.Position = UDim2.new(0, d.x, 0, d.y)
		f.Active = false
		f.Visible = show
		table.insert(touchFrames, f)
	end
end

function paintSetSel()
	for k, f in ipairs(aimSetDots) do
		local st = f:FindFirstChildOfClass("UIStroke")
		if st then
			st.Thickness = (k == State.TouchSel) and 3 or 1
			st.Color = (k == State.TouchSel) and ACCENT2 or ACCENT
		end
	end
end

function rebuildSetDots()
	for _, f in ipairs(aimSetDots) do pcall(function() f:Destroy() end) end
	aimSetDots = {}
	State.TouchSel = math.clamp(State.TouchSel, 1, math.max(#State.TouchDots, 1))
	for i, d in ipairs(State.TouchDots) do
		local f = newCircle(aimSetLayer, d.r, 51, 0.65)
		f.Position = UDim2.new(0, d.x, 0, d.y)
		local st = Instance.new("UIStroke")
		st.Thickness = 1
		st.Color = ACCENT
		st.Parent = f
		table.insert(aimSetDots, f)
	end
	paintSetSel()
end

aimSetLayer = Instance.new("Frame")
aimSetLayer.Name = "AimTouchSet"
aimSetLayer.Size = UDim2.new(1, 0, 1, 0)
aimSetLayer.BackgroundTransparency = 1
aimSetLayer.Active = true
aimSetLayer.ZIndex = 50
aimSetLayer.Visible = false
aimSetLayer.Parent = gui
bAimLockPos = button(aimSetLayer, "锁定", UDim2.new(0, 76, 0, 30), ACCENT)
bAimLockPos.Position = UDim2.new(1, -164, 0, 12)
bAimLockPos.ZIndex = 52
bAimLockPos.TextColor3 = C.INK
bAimDone = button(aimSetLayer, "完成", UDim2.new(0, 76, 0, 30), C.ROW)
bAimDone.Position = UDim2.new(1, -84, 0, 12)
bAimDone.ZIndex = 52
bAimTouchAdd = button(aimSetLayer, "增加触控", UDim2.new(0, 76, 0, 30), C.ROW)
bAimTouchAdd.Position = UDim2.new(1, -164, 0, 48)
bAimTouchAdd.ZIndex = 52
bAimTouchDel = button(aimSetLayer, "删除触控", UDim2.new(0, 76, 0, 30), C.ROW)
bAimTouchDel.Position = UDim2.new(1, -84, 0, 48)
bAimTouchDel.ZIndex = 52

bAimTouchSet.MouseButton1Click:Connect(function()
	main.Visible = false
	outfit.Visible = false
	aimRing.Visible = false
	crossHolder.Visible = false
	State.AimHolding = false
	for _, f in ipairs(touchFrames) do f.Visible = false end
	if #State.TouchDots == 0 then
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
		addTouchDot(vp and Vector2.new(vp.X * 0.78, vp.Y * 0.7) or Vector2.new(500, 400), 55)
	end
	rebuildSetDots()
	aimSetLayer.Visible = true
end)

bAimTouchAdd.MouseButton1Click:Connect(function()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
	addTouchDot(vp and Vector2.new(vp.X * 0.5, vp.Y * 0.55) or Vector2.new(500, 400), 55)
	rebuildSetDots()
end)

bAimTouchDel.MouseButton1Click:Connect(function()
	if #State.TouchDots <= 1 then return end
	table.remove(State.TouchDots, State.TouchSel)
	State.TouchSel = math.clamp(State.TouchSel, 1, #State.TouchDots)
	rebuildSetDots()
end)

bAimLockPos.MouseButton1Click:Connect(function()
	for i, f in ipairs(aimSetDots) do
		local d = State.TouchDots[i]
		if d then
			d.x = f.Position.X.Offset
			d.y = f.Position.Y.Offset
			d.r = math.clamp(f.AbsoluteSize.X / 2, 24, 220)
		end
	end
	refreshTouchDots()
	for _, f in ipairs(touchFrames) do f.Visible = false end
	bAimLockPos.Text = "已保存"
	task.delay(1, function()
		if bAimLockPos and bAimLockPos.Parent then bAimLockPos.Text = "锁定" end
	end)
end)

bAimDone.MouseButton1Click:Connect(function()
	aimSetLayer.Visible = false
	main.Visible = true
	aimRing.Visible = State.Aim
	crossHolder.Visible = State.Aim
	refreshTouchDots()
	outfit.Visible = State.OutfitOpen
end)

function onSetButton(pos)
	for _, b in ipairs({ bAimLockPos, bAimDone, bAimTouchAdd, bAimTouchDel }) do
		local ap, sz = b.AbsolutePosition, b.AbsoluteSize
		if pos.X >= ap.X and pos.X <= ap.X + sz.X
			and pos.Y >= ap.Y and pos.Y <= ap.Y + sz.Y then
			return true
		end
	end
	return false
end

UIS.InputBegan:Connect(function(i)
	if not aimSetLayer.Visible then return end
	if i.UserInputType ~= Enum.UserInputType.Touch
		and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	local pos = Vector2.new(i.Position.X, i.Position.Y)
	if onSetButton(pos) then return end
	if touchPts[i] then return end
	touchPts[i] = pos
	table.insert(touchPtOrder, i)
	if #touchPtOrder >= 2 then
		touchDrag = nil
		local a = touchPts[touchPtOrder[1]]
		local b = touchPts[touchPtOrder[2]]
		local f = aimSetDots[State.TouchSel]
		if a and b then
			touchZoom = { d0 = (a - b).Magnitude, r0 = f and f.AbsoluteSize.X / 2 or 55 }
		end
	else
		for k, f in ipairs(aimSetDots) do
			local ap, sz = f.AbsolutePosition, f.AbsoluteSize
			local c = Vector2.new(ap.X + sz.X / 2, ap.Y + sz.Y / 2)
			if (pos - c).Magnitude <= sz.X / 2 then
				State.TouchSel = k
				break
			end
		end
		paintSetSel()
		local f = aimSetDots[State.TouchSel]
		touchDrag = { start = pos, origin = f and f.Position or UDim2.new(0, 0, 0, 0) }
	end
end)

UIS.InputChanged:Connect(function(i)
	if not aimSetLayer.Visible then return end
	if not touchPts[i] then return end
	local pos = Vector2.new(i.Position.X, i.Position.Y)
	touchPts[i] = pos
	if #touchPtOrder >= 2 and touchZoom then
		local a = touchPts[touchPtOrder[1]]
		local b = touchPts[touchPtOrder[2]]
		if a and b and touchZoom.d0 > 1 then
			local r = math.clamp(touchZoom.r0 * ((a - b).Magnitude / touchZoom.d0), 24, 220)
			local f = aimSetDots[State.TouchSel]
			if f then f.Size = UDim2.new(0, r * 2, 0, r * 2) end
		end
	elseif #touchPtOrder == 1 and touchDrag then
		local f = aimSetDots[State.TouchSel]
		if f then
			local d = pos - touchDrag.start
			f.Position = UDim2.new(0, touchDrag.origin.X.Offset + d.X,
				0, touchDrag.origin.Y.Offset + d.Y)
		end
	end
end)

UIS.InputEnded:Connect(function(i)
	if not aimSetLayer.Visible then return end
	if not touchPts[i] then return end
	touchPts[i] = nil
	for k, v in ipairs(touchPtOrder) do
		if v == i then table.remove(touchPtOrder, k) break end
	end
	if #touchPtOrder < 2 then touchZoom = nil end
	if #touchPtOrder == 1 then
		local f = aimSetDots[State.TouchSel]
		touchDrag = { start = touchPts[touchPtOrder[1]],
			origin = f and f.Position or UDim2.new(0, 0, 0, 0) }
	elseif #touchPtOrder == 0 then
		touchDrag = nil
	end
end)

UIS.InputBegan:Connect(function(i)
	if aimSetLayer.Visible then return end
	if not State.AimTouch or not State.Aim then return end
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	local pt = Vector2.new(i.Position.X, i.Position.Y)
	for _, f in ipairs(touchFrames) do
		if f.Visible then
			local ap, sz = f.AbsolutePosition, f.AbsoluteSize
			local c = Vector2.new(ap.X + sz.X / 2, ap.Y + sz.Y / 2)
			if (pt - c).Magnitude <= sz.X / 2 then
				State.AimHolding = true
				break
			end
		end
	end
end)

UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then
		State.AimHolding = false
		State.AimTarget = nil
		State.AimRec = nil
		State.AimCamCF = nil
		State.AimCamDist = nil
		State.AimCamLift = nil
	end
end)

function speedStepper(parent, cap, default, onChange)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 28)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local t = label(f, cap, 28, 10, false)
	t.Size = UDim2.new(0, 66, 0, 28)
	local minus = button(f, "减", UDim2.new(0, 28, 0, 24), C.ROW)
	minus.Position = UDim2.new(0, 68, 0, 2)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, 58, 0, 24)
	box.Position = UDim2.new(0, 100, 0, 2)
	box.BackgroundColor3 = C.BG
	box.TextColor3 = ACCENT
	box.Font = Enum.Font.GothamBold
	box.TextSize = 10
	box.TextXAlignment = Enum.TextXAlignment.Center
	box.ClearTextOnFocus = false
	box.ZIndex = 5
	corner(box, 4)
	stroke(box, ACCENT)
	box.Parent = f
	local plus = button(f, "加", UDim2.new(0, 28, 0, 24), C.ROW)
	plus.Position = UDim2.new(0, 162, 0, 2)
	box.Focused:Connect(function()
		box.SelectionStart = 1
		box.CursorPosition = #box.Text + 1
	end)
	local val = default
	local function apply(v, fire)
		local n = tonumber(v)
		if not n then n = val end
		val = math.clamp(n, 1, 100000)
		box.Text = tostring(val)
		if fire and onChange then onChange(val) end
	end
	box.FocusLost:Connect(function() apply(box.Text, true) end)
	minus.MouseButton1Click:Connect(function() apply(val - 1, true) end)
	plus.MouseButton1Click:Connect(function() apply(val + 1, true) end)
	apply(default, false)
	return { Set = function(v) apply(v, true) end, Get = function() return val end }
end

function winDrag(w, bar)
	local d, sP, sW = false, nil, nil
	bar.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local ok, objs = pcall(function()
			return PlayerGui:GetGuiObjectsAtPosition(i.Position.X, i.Position.Y)
		end)
		if ok and objs then
			for _, o in ipairs(objs) do
				if (o == bar or o:IsDescendantOf(bar))
					and (o:IsA("TextButton") or o:IsA("TextBox")
						or o:GetAttribute("NoDrag")) then return end
			end
		end
		d, sP, sW = true, i.Position, w.Position
	end)
	UIS.InputChanged:Connect(function(i)
		if not d then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local dd = i.Position - sP
		w.Position = UDim2.new(sW.X.Scale, sW.X.Offset + dd.X,
			sW.Y.Scale, sW.Y.Offset + dd.Y)
	end)
	UIS.InputEnded:Connect(function() d = false end)
end

function makeFlyWindow(txt)
	local w = Instance.new("Frame")
	w.Name = "FlyWin"
	w.Size = UDim2.new(0, 198, 0, 158)
	w.AnchorPoint = Vector2.new(0.5, 0.5)
	w.Position = UDim2.new(0.5, 280, 0.5, 20)
	w.Active = true
	w.BackgroundColor3 = C.PANEL
	w.Visible = false
	corner(w, 10)
	stroke(w, ACCENT)
	w.Parent = gui
	local t = Instance.new("Frame")
	t.Size = UDim2.new(1, 0, 0, 30)
	t.BackgroundColor3 = C.BG
	t.Active = true
	corner(t, 10)
	t.Parent = w
	label(t, "  " .. txt, 30, 11).Size = UDim2.new(1, -60, 0, 30)
	local bf = button(t, "收", UDim2.new(0, 30, 0, 22), C.ROW)
	bf.Position = UDim2.new(1, -64, 0, 4)
	bf:SetAttribute("NoDrag", true)
	bf:SetAttribute("NoSfx", true)
	local bc = button(t, "关闭", UDim2.new(0, 30, 0, 22), C.ROW)
	bc.Position = UDim2.new(1, -32, 0, 4)
	bc.TextSize = 9
	bc:SetAttribute("NoDrag", true)
	bc:SetAttribute("NoSfx", true)
	local body = Instance.new("Frame")
	body.Position = UDim2.new(0, 0, 0, 30)
	body.Size = UDim2.new(1, 0, 1, -30)
	body.BackgroundTransparency = 1
	body.ClipsDescendants = true
	body.Parent = w
	pad(body, 7, 7, 7, 7)
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 6)
	lay.Parent = body
	local isFold = false
	local fullH = 158
	bf.MouseButton1Click:Connect(function()
		playSfx("toggle")
		isFold = not isFold
		body.Visible = not isFold
		local curH = tonumber(w:GetAttribute("FullH")) or fullH
		local delta = (curH - 30) / 2 * (isFold and -1 or 1)
		w.Position = UDim2.new(w.Position.X.Scale, w.Position.X.Offset,
			w.Position.Y.Scale, w.Position.Y.Offset + delta)
		w.Size = UDim2.new(0, 198, 0, isFold and 30 or curH)
		bf.Text = isFold and "展" or "收"
	end)
	bc.MouseButton1Click:Connect(function()
		playSfx("close")
		w.Visible = false
	end)
	winDrag(w, t)
	return w, body
end

flyWin, flyBody = makeFlyWindow("飞行")

tgFly = toggle(flyBody, "开启飞行", false, function(v)
	State.Fly = v
	State.FlyAdvY = 0
	joyKnobY = 0
	joyDragging = false
	flyJoy.Visible = v and State.FlyVert and State.FlyAdvOpt
	if v then
		if startFly then startFly() end
	else
		if stopFly then stopFly() end
	end
end)
nFlySpeed = speedStepper(flyBody, "速度", Config.FlySpeed,
	function(v)
		Config.FlySpeed = v
		if setFlySpeeds then setFlySpeeds(v) end
	end)
tgFlyVert = toggle(flyBody, "上下调整", false, function(v)
	State.FlyVert = v
	State.FlyAdvY = 0
	joyKnobY = 0
	joyDragging = false
	flyJoy.Visible = v and State.Fly and State.FlyAdvOpt
end)
tgFlyVert.Frame.Visible = false
bFlySetPos = button(flyBody, "调整按键位置", UDim2.new(1, 0, 0, 28), C.ROW)
bFlySetPos.Visible = false
flyWin:SetAttribute("FullH", 96)
flyWin.Size = UDim2.new(0, 198, 0, 96)

bFly.MouseButton1Click:Connect(function() flyWin.Visible = true end)

flyJoy = Instance.new("Frame")
flyJoy.Name = "FlyJoy"
flyJoy.AnchorPoint = Vector2.new(0.5, 0.5)
flyJoy.Size = UDim2.new(0, 48, 0, 170)
flyJoy.BackgroundColor3 = C.BG
flyJoy.BackgroundTransparency = 0.45
flyJoy.Active = true
flyJoy.ZIndex = 44
flyJoy.Visible = false
flyJoy.Parent = gui
joyCorner = Instance.new("UICorner")
joyCorner.CornerRadius = UDim.new(0.5, 0)
joyCorner.Parent = flyJoy
joyStroke = Instance.new("UIStroke")
joyStroke.Thickness = 2
joyStroke.Color = ACCENT
joyStroke.Parent = flyJoy
flyJoyKnob = Instance.new("Frame")
flyJoyKnob.AnchorPoint = Vector2.new(0.5, 0.5)
flyJoyKnob.Position = UDim2.new(0.5, 0, 0.5, 0)
flyJoyKnob.Size = UDim2.new(0, 40, 0, 54)
flyJoyKnob.BackgroundColor3 = ACCENT
flyJoyKnob.BackgroundTransparency = 0.3
flyJoyKnob.Active = true
flyJoyKnob.ZIndex = 45
flyJoyKnob.Parent = flyJoy
knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(0.5, 0)
knobCorner.Parent = flyJoyKnob
local joyCap = Instance.new("Frame")
joyCap.AnchorPoint = Vector2.new(0.5, 0.5)
joyCap.Position = UDim2.new(0.5, 0, 0.5, 0)
joyCap.Size = UDim2.new(0, 22, 0, 4)
joyCap.BackgroundColor3 = C.INK
joyCap.BackgroundTransparency = 0.4
joyCap.ZIndex = 46
joyCap.Parent = flyJoyKnob
local capCorner = Instance.new("UICorner")
capCorner.CornerRadius = UDim.new(0.5, 0)
capCorner.Parent = joyCap

joyKnobY = 0
joyDragging = false
joyStartY, joyStartKnob = 0, 0

flyJoyKnob.InputBegan:Connect(function(i)
	if not (State.Fly and State.FlyVert) then return end
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	joyDragging = true
	joyStartY = i.Position.Y
	joyStartKnob = joyKnobY
end)
UIS.InputChanged:Connect(function(i)
	if not joyDragging or not (State.Fly and State.FlyVert) then return end
	if i.UserInputType ~= Enum.UserInputType.MouseMovement
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	joyKnobY = math.clamp(joyStartKnob + (i.Position.Y - joyStartY), -52, 52)
end)
UIS.InputEnded:Connect(function() joyDragging = false end)

flySetLayer = Instance.new("Frame")
flySetLayer.Name = "FlyJoySet"
flySetLayer.Size = UDim2.new(1, 0, 1, 0)
flySetLayer.BackgroundTransparency = 1
flySetLayer.ZIndex = 50
flySetLayer.Visible = false
flySetLayer.Parent = gui
flySetJoy = Instance.new("Frame")
flySetJoy.AnchorPoint = Vector2.new(0.5, 0.5)
flySetJoy.Size = UDim2.new(0, 48, 0, 170)
flySetJoy.BackgroundColor3 = ACCENT
flySetJoy.BackgroundTransparency = 0.65
flySetJoy.Active = true
flySetJoy.ZIndex = 51
flySetJoy.Parent = flySetLayer
setJoyCorner = Instance.new("UICorner")
setJoyCorner.CornerRadius = UDim.new(0.5, 0)
setJoyCorner.Parent = flySetJoy
bFlySetLock = button(flySetLayer, "锁定", UDim2.new(0, 76, 0, 30), ACCENT)
bFlySetLock.Position = UDim2.new(1, -164, 0, 12)
bFlySetLock.ZIndex = 52
bFlySetLock.TextColor3 = C.INK
bFlySetDone = button(flySetLayer, "完成", UDim2.new(0, 76, 0, 30), C.ROW)
bFlySetDone.Position = UDim2.new(1, -84, 0, 12)
bFlySetDone.ZIndex = 52

draggingFlySet, flySetStart, flySetOrigin = false, nil, nil
flySetJoy.InputBegan:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	draggingFlySet, flySetStart, flySetOrigin = true, i.Position, flySetJoy.Position
end)
UIS.InputChanged:Connect(function(i)
	if not draggingFlySet or not flySetLayer.Visible then return end
	if i.UserInputType ~= Enum.UserInputType.MouseMovement
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	local d = i.Position - flySetStart
	flySetJoy.Position = UDim2.new(0, flySetOrigin.X.Offset + d.X,
		0, flySetOrigin.Y.Offset + d.Y)
end)
UIS.InputEnded:Connect(function() draggingFlySet = false end)

bFlySetPos.MouseButton1Click:Connect(function()
	main.Visible = false
	flyWin.Visible = false
	outfit.Visible = false
	flyJoy.Visible = false
	flySetLayer.Visible = true
end)
bFlySetLock.MouseButton1Click:Connect(function()
	setFlyJoyPos(Vector2.new(flySetJoy.Position.X.Offset, flySetJoy.Position.Y.Offset))
	bFlySetLock.Text = "已保存"
	task.delay(1, function()
		if bFlySetLock and bFlySetLock.Parent then bFlySetLock.Text = "锁定" end
	end)
end)
bFlySetDone.MouseButton1Click:Connect(function()
	flySetLayer.Visible = false
	main.Visible = true
	flyWin.Visible = true
	flyJoy.Visible = State.Fly and State.FlyVert and State.FlyAdvOpt
	bFlySetPos.Visible = State.FlyAdvOpt
	outfit.Visible = State.OutfitOpen
end)

setFlyJoyPos = function(p)
	State.FlyJoyPos = p
	flyJoy.Position = UDim2.new(0, p.X, 0, p.Y)
	flySetJoy.Position = UDim2.new(0, p.X, 0, p.Y)
end
if State.FlyJoyPos then
	setFlyJoyPos(State.FlyJoyPos)
else
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
	setFlyJoyPos(vp and Vector2.new(vp.X * 0.9, vp.Y * 0.6) or Vector2.new(900, 500))
end

GH ={ gMain = 410, gTarget = 140, gTune = 204, gFlags = 450, gDraw = 232, gDrawTeam = 232, gAim = 546, gAimTeam = 262 }

function reflow(W)
	local inner = W - 14
	local wa = math.floor(inner * 0.56) - 4
	local wb = math.max(math.floor(inner - wa - 6), 120)

	local function layout(L, R, gl, gr, hl, hr)
		L.Position = UDim2.new(0, 7, 0, 0)
		L.Size = UDim2.new(0, wa, 1, 0)
		R.Position = UDim2.new(0, wa + 13, 0, 0)
		R.Size = UDim2.new(0, wb, 1, 0)
		gl.Size = UDim2.new(0, wa - 14, 0, hl)
		gl.Position = UDim2.new(0, 7, 0, 7)
		gr.Size = UDim2.new(0, wb - 14, 0, hr)
		gr.Position = UDim2.new(0, 7, 0, 7)
		L.CanvasSize = UDim2.new(0, 0, 0, hl + 14)
		R.CanvasSize = UDim2.new(0, 0, 0, hr + 14)
	end

	layout(pDrawL, pDrawR, gDraw, gDrawTeam, GH.gDraw, GH.gDrawTeam)
	layout(pFuncL, pFuncR, gMain, gTarget, GH.gMain, GH.gTarget)
	layout(pAimL,  pAimR,  gAim, gAimTeam, GH.gAim, GH.gAimTeam)
	layout(pSetL,  pSetR,  gTune, gFlags, GH.gTune, GH.gFlags)
end

function applySize()
	local W = math.floor(BASE_W * scale)
	local H = folded and 30 or math.floor(BASE_H * scale)
	main.Size = UDim2.new(0, W, 0, H)
	reflow(W)
end

outfit = Instance.new("Frame")
outfit.Size = UDim2.new(0, 205, 0, 96)
outfit.AnchorPoint = Vector2.new(0.5, 0.5)
outfit.Position = UDim2.new(0.5, 240, 0.5, -20)
outfit.Active = true
outfit.BackgroundColor3 = C.PANEL
outfit.Visible = false
corner(outfit, 10)
stroke(outfit, ACCENT)
outfit.Parent = gui

oTitle = Instance.new("Frame")
oTitle.Size = UDim2.new(1, 0, 0, 30)
oTitle.BackgroundColor3 = C.BG
oTitle.Active = true
corner(oTitle, 10)
oTitle.Parent = outfit
label(oTitle, "  背刺 魂环", 30, 11).Size = UDim2.new(1, -32, 0, 30)
oClose = button(oTitle, "关闭", UDim2.new(0, 34, 0, 22), C.ROW)
oClose.Position = UDim2.new(1, -38, 0, 4)
oClose:SetAttribute("NoSfx", true)

oBody = Instance.new("Frame")
oBody.Position = UDim2.new(0, 0, 0, 30)
oBody.Size = UDim2.new(1, 0, 1, -30)
oBody.BackgroundTransparency = 1
oBody.Parent = outfit
pad(oBody, 7, 7, 7, 7)
oList = Instance.new("UIListLayout")
oList.Padding = UDim.new(0, 6)
oList.Parent = oBody

tgOutfit = toggle(oBody, "启用背刺", false, function(v)
	State.Outfit = v
	if not v then destroyRing(); State.Locked = nil end
end)
lockBar = button(outfit, "已锁定位置", UDim2.new(0, 112, 0, 18), C.ROW)
lockBar.Position = UDim2.new(1, -116, 1, -22)
lockBar.TextSize = 9
lockBar:SetAttribute("NoDrag", true)
function paintLock()
	lockBar.Text = State.OutfitLocked and "已锁定位置" or "未锁定 可拖动"
	lockBar.BackgroundColor3 = State.OutfitLocked and ACCENT or C.ROW
	lockBar.TextColor3 = State.OutfitLocked and C.INK or C.DIM
end
lockBar.MouseButton1Click:Connect(function()
	State.OutfitLocked = not State.OutfitLocked
	paintLock()
end)
paintLock()

bQuick.MouseButton1Click:Connect(function()
	State.OutfitOpen = not State.OutfitOpen
	outfit.Visible = State.OutfitOpen
end)
oClose.MouseButton1Click:Connect(function()
	playSfx("close")
	State.OutfitOpen = false
	outfit.Visible = false
end)

grip = Instance.new("Frame")
grip.Name = "EllipseTriangleGrip"
grip.Size = UDim2.new(0, 26, 0, 26)
grip.Position = UDim2.new(1, -30, 1, -30)
grip.BackgroundColor3 = C.ROW
grip.BackgroundTransparency = 0.35
grip.Active = true
grip.Parent = main
corner(grip, 13)
stroke(grip, ACCENT)
grip:SetAttribute("NoDrag", true)
for i = 1, 3 do
	local ln = Instance.new("Frame")
	ln.Size = UDim2.new(0, 4 + i * 3, 0, 2)
	ln.BackgroundColor3 = ACCENT
	ln.AnchorPoint = Vector2.new(0.5, 0.5)
	ln.Position = UDim2.new(0.5, 0, 0.5, -4 + (i - 1) * 4)
	ln.Rotation = -45
	ln.Parent = grip
	ln:SetAttribute("NoDrag", true)
	corner(ln, 1)
end

function makeTitleDrag(win, bar, gate)
	local dragging, sPos, sStart = false, nil, nil
	bar.InputBegan:Connect(function(i)
		if resizing then return end
		if gate and not gate() then return end
		if i.UserInputType ~= Enum.UserInputType.MouseButton1
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local ok, objs = pcall(function()
			return PlayerGui:GetGuiObjectsAtPosition(i.Position.X, i.Position.Y)
		end)
		if ok and objs then
			for _, o in ipairs(objs) do
				if (o == bar or o:IsDescendantOf(bar))
					and (o:IsA("TextButton") or o:IsA("TextBox")
						or o:IsA("ImageButton") or o:GetAttribute("NoDrag")) then
					return
				end
			end
		end
		dragging, sPos, sStart = true, win.Position, i.Position
	end)
	UIS.InputChanged:Connect(function(i)
		if not dragging or resizing then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = i.Position - sStart
		if d.Magnitude < 3 then return end
		win.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X,
			sPos.Y.Scale, sPos.Y.Offset + d.Y)
	end)
	UIS.InputEnded:Connect(function() dragging = false end)
end

makeTitleDrag(main, title, nil)
makeTitleDrag(outfit, oTitle, function() return not State.OutfitLocked end)

do
	local sStart, sScale = nil, 1
	grip.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			sStart, sScale = i.Position, scale
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not resizing then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = i.Position - sStart
		scale = math.clamp(sScale + (d.X + d.Y) / 2 / 300, 0.72, 1.25)
		applySize()
	end)
	UIS.InputEnded:Connect(function(i)
		if not resizing then return end
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch then
			resizing = false
			if scale <= 0.735 then
				scale = 1
				applySize()
				if not folded then setFolded(true) end
			end
		end
	end)
end

setFolded = function(v)
	folded = v
	body.Visible = not v
	nav.Visible = not v
	grip.Visible = not v
	local W = math.floor(BASE_W * scale)
	local H = math.floor(BASE_H * scale)
	local p = main.Position
	if v then
		local top = p.Y.Offset - H / 2
		main.Size = UDim2.new(0, W, 0, 30)
		main.Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, top + 15)
	else
		local top = p.Y.Offset - 15
		main.Size = UDim2.new(0, W, 0, H)
		main.Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, top + H / 2)
	end
	bFold.Text = v and "展" or "收"
end
bFold.MouseButton1Click:Connect(function()
	playSfx("toggle")
	setFolded(not folded)
end)

bClose.MouseButton1Click:Connect(function()
	playSfx("close")
	shutdownFeatures()
	main.Visible = false
	outfit.Visible = false
	reopen.Visible = State.KeepReopen
	switch("draw")
end)
reopen.MouseButton1Click:Connect(function()
	playSfx("open")
	main.Visible = true
	outfit.Visible = State.OutfitOpen
	reopen.Visible = false
end)

applySize()

do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local lp = Players.LocalPlayer
	GOD = { conns = {}, charConns = {}, hooked = false }
	local canHook = (type(hookfunction) == "function")

	restoreStates = function()
		if State.NoFallDamage or State.AntiFling then return end
		local c = lp.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if not h then return end
		pcall(function()
			h:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
			h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
			h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
			h:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
		end)
	end

	local function applyGodMode(character)
		if not character or not character.Parent then return end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
			or character:WaitForChild("Humanoid", 5)
		local rootPart = character:FindFirstChild("HumanoidRootPart")
			or character:WaitForChild("HumanoidRootPart", 5)
		if not humanoid or not rootPart then return end
		pcall(function()
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
		end)

		if canHook and not GOD.hooked then
			GOD.hooked = true
			pcall(function()
				local fn = function(self, amount) return nil end
				if type(newcclosure) == "function" then fn = newcclosure(fn) end
				hookfunction(humanoid.TakeDamage, fn)
			end)
		end

		local velocityConn = RunService.Heartbeat:Connect(function(dt)
			if not alive() then return end
			if not rootPart or not rootPart.Parent then return end
			if humanoid and humanoid.Parent and humanoid.Health < humanoid.MaxHealth then
				pcall(function() humanoid.Health = humanoid.MaxHealth end)
			end
			if State.Fly then return end
			local vel = rootPart.AssemblyLinearVelocity
			if vel.Magnitude > 300 then
				rootPart.AssemblyLinearVelocity = Vector3.new(vel.X * 0.1, vel.Y * 0.1, vel.Z * 0.1)
			end
			rootPart.AssemblyAngularVelocity = Vector3.zero
		end)
		table.insert(GOD.conns, velocityConn)
		local ac = character.AncestryChanged:Connect(function(_, parent)
			if not parent then pcall(function() velocityConn:Disconnect() end) end
		end)
		table.insert(GOD.charConns, ac)
	end

	setAntiFall = function(on)
		for _, c in ipairs(GOD.conns) do pcall(function() c:Disconnect() end) end
		for _, c in ipairs(GOD.charConns) do pcall(function() c:Disconnect() end) end
		GOD.conns = {}
		GOD.charConns = {}
		if not on then
			restoreExtras()
			restoreStates()
			return
		end
		if lp.Character then
			task.spawn(function() pcall(function() applyGodMode(lp.Character) end) end)
		end
	end

	GODCh = lp.CharacterAdded:Connect(function(c)
		if State.NoFallDamage then
			task.spawn(function() pcall(function() applyGodMode(c) end) end)
		end
	end)

	if State.NoFallDamage and lp.Character then
		task.spawn(function() pcall(function() applyGodMode(lp.Character) end) end)
	end
end

do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local LocalPlayer = Players.LocalPlayer
	AF = { on = true, lastCF = nil, graceUntil = 0, pinUntil = 0, pinned = false, cleanTimer = 0 }
	local CFG = {
		MaxSpeed = 420, Margin = 8, SpinLimit = 40, PinTime = 0.2,
		CleanInterval = 0.4, SpawnGrace = 1.0, TeleportGrace = 0.5,
	}
	local MOVERS = {
		"BodyVelocity", "BodyAngularVelocity", "BodyPosition", "BodyGyro",
		"BodyForce", "VectorForce", "Torque", "LinearVelocity",
		"AngularVelocity", "AlignPosition", "AlignOrientation", "LineForce",
	}
	local char, hum, hrp
	local baseSpeed, baseJumpPower, baseJumpHeight

	local function isMover(o)
		for _, n in ipairs(MOVERS) do
			if o:IsA(n) then return true end
		end
		return false
	end

	local function cleanCharacter()
		if not (char and char.Parent and hrp and hrp.Parent) then return end
		if os.clock() < AF.graceUntil then return end
		for _, o in ipairs(char:GetDescendants()) do
			local ok, kill = pcall(function()
				if isMover(o) then return true end
				if o:IsA("Weld") or o:IsA("WeldConstraint") or o:IsA("Motor6D") then
					local a, b = o.Part0, o.Part1
					if not (a and b and a:IsDescendantOf(char) and b:IsDescendantOf(char)) then
						return true
					end
				elseif o:IsA("Constraint") then
					local a = o.Attachment0 and o.Attachment0.Parent
					local b = o.Attachment1 and o.Attachment1.Parent
					if not (a and b and a:IsDescendantOf(char) and b:IsDescendantOf(char)) then
						return true
					end
				end
				if o:IsA("BasePart") and o ~= hrp and o.Anchored then
					o.Anchored = false
				end
				return false
			end)
			if ok and kill then pcall(function() o:Destroy() end) end
		end
	end

	local function upright()
		local look = hrp.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.05 then
			flat = Vector3.new(0, 0, -1)
		else
			flat = flat.Unit
		end
		hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
	end

	local function releasePin()
		if AF.pinned and hrp and hrp.Parent then
			pcall(function() hrp.Anchored = false end)
		end
		AF.pinned = false
		if hrp and hrp.Parent then AF.lastCF = hrp.CFrame end
	end

	local pre = nil
	pcall(function() pre = RunService.PreSimulation end)
	if pre then
		AF.pre = pre:Connect(function(dt)
			if not alive() or not AF.on then return end
			if not (char and char.Parent and hrp and hrp.Parent) then return end
			if State.Fly then releasePin(); return end
			local now = os.clock()
			if AF.pinned and now >= AF.pinUntil then
				pcall(function() hrp.Anchored = false end)
				AF.pinned = false
			end
			if hum and hum.Parent then
				if hum.WalkSpeed ~= baseSpeed then hum.WalkSpeed = baseSpeed end
				if hum.JumpPower ~= baseJumpPower then hum.JumpPower = baseJumpPower end
				if hum.JumpHeight ~= baseJumpHeight then hum.JumpHeight = baseJumpHeight end
				if hum.PlatformStand then hum.PlatformStand = false end
			end
			if not hrp.Anchored then
				local av = hrp.AssemblyAngularVelocity
				if av.Magnitude > CFG.SpinLimit then
					pcall(function()
						hrp.AssemblyAngularVelocity = Vector3.zero
						hrp.RotVelocity = Vector3.zero
					end)
				end
				if hrp.AssemblyLinearVelocity.Magnitude > CFG.MaxSpeed then
					pcall(function()
						hrp.AssemblyLinearVelocity = Vector3.zero
						hrp.Velocity = Vector3.zero
					end)
				end
			end
		end)
	end

	local stepped = nil
	pcall(function() stepped = RunService.Stepped end)
	if stepped then
		AF.step = stepped:Connect(function(t, dt)
			if not alive() or not AF.on then return end
			if not (char and char.Parent and hrp and hrp.Parent) then return end
			if State.Fly then AF.lastCF = hrp.CFrame; return end
			local now = os.clock()
			AF.cleanTimer = AF.cleanTimer + dt
			if AF.cleanTimer >= CFG.CleanInterval then
				AF.cleanTimer = 0
				cleanCharacter()
			end
			if now < AF.graceUntil then
				AF.lastCF = hrp.CFrame
				return
			end
			if not AF.lastCF then AF.lastCF = hrp.CFrame end
			local moved = (hrp.Position - AF.lastCF.Position).Magnitude
			local cap = CFG.MaxSpeed * dt + CFG.Margin
			local v = hrp.AssemblyLinearVelocity
			if moved > cap then
				local travel = v.Magnitude * dt
				if moved > travel * 2 + 12 then
					AF.lastCF = hrp.CFrame
					AF.graceUntil = now + CFG.TeleportGrace
				else
					hrp.CFrame = AF.lastCF
					hrp.Anchored = true
					AF.pinned = true
					AF.pinUntil = now + CFG.PinTime
					pcall(function()
						hrp.AssemblyLinearVelocity = Vector3.zero
						hrp.AssemblyAngularVelocity = Vector3.zero
						hrp.Velocity = Vector3.zero
						hrp.RotVelocity = Vector3.zero
					end)
					upright()
					AF.lastCF = hrp.CFrame
					return
				end
			else
				AF.lastCF = hrp.CFrame
			end
			if hrp.CFrame.UpVector.Y < 0.6 and not AF.pinned then
				upright()
				pcall(function()
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.RotVelocity = Vector3.zero
				end)
				AF.lastCF = hrp.CFrame
			end
		end)
	end

	local function bindCharacter(c)
		char = c
		hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
		hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 10)
		if not (hum and hrp) then return end
		baseSpeed = hum.WalkSpeed
		baseJumpPower = hum.JumpPower
		baseJumpHeight = hum.JumpHeight
		AF.lastCF = hrp.CFrame
		AF.graceUntil = os.clock() + CFG.SpawnGrace
		AF.pinUntil = 0
		AF.pinned = false
		AF.cleanTimer = 0
		pcall(function()
			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		end)
	end

	if LocalPlayer.Character then task.spawn(bindCharacter, LocalPlayer.Character) end
	AF.ch = LocalPlayer.CharacterAdded:Connect(function(c)
		if AF.on then task.spawn(bindCharacter, c) end
	end)

	syncAntiFling = function()
		if hrp and hrp.Parent then
			AF.lastCF = hrp.CFrame
			AF.graceUntil = os.clock() + CFG.TeleportGrace
		end
	end

	setAntiFling = function(on)
		AF.on = on
		if not on then
			releasePin()
			AF.lastCF = nil
			restoreStates()
		elseif hrp and hrp.Parent then
			AF.lastCF = hrp.CFrame
		end
	end

	print("[Anti-Fling] 已启动")
end

do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local lp = Players.LocalPlayer
	FLY = { on = false, speeds = 1, walkGen = 0, moveGen = 0, bg = nil, bv = nil, torso = nil, tracks = {} }
	local OFF = {}
	local FLY_ONLY = {}
	pcall(function()
		local E = Enum.HumanoidStateType
		OFF = { E.Climbing, E.FallingDown, E.Flying, E.Freefall, E.GettingUp,
			E.Jumping, E.Landed, E.Physics, E.PlatformStanding, E.Ragdoll,
			E.Running, E.RunningNoPhysics, E.Seated, E.StrafingNoPhysics, E.Swimming }
		FLY_ONLY = { E.Climbing, E.Flying, E.Freefall, E.GettingUp, E.Jumping,
			E.Landed, E.Physics, E.Running, E.RunningNoPhysics, E.Seated,
			E.StrafingNoPhysics, E.Swimming }
	end)

	local function curChar() return lp.Character end
	local function curHum()
		local c = curChar()
		return c and c:FindFirstChildOfClass("Humanoid")
	end

	local function setStates(on)
		local h = curHum()
		if not h then return end
		pcall(function()
			for _, st in ipairs(OFF) do h:SetStateEnabled(st, on) end
		end)
	end

	local function restoreFlyOnly()
		local h = curHum()
		if not h then return end
		pcall(function()
			for _, st in ipairs(FLY_ONLY) do h:SetStateEnabled(st, true) end
		end)
	end

	local function makeMovers()
		local c = curChar()
		local h = curHum()
		if not c or not h then return end
		local part
		if h.RigType == Enum.HumanoidRigType.R6 then
			part = c:FindFirstChild("Torso")
		else
			part = c:FindFirstChild("UpperTorso")
		end
		if not part then part = c:FindFirstChild("HumanoidRootPart") end
		if not part then return end
		FLY.torso = part
		FLY.bg = Instance.new("BodyGyro", part)
		FLY.bg.P = 9e4
		FLY.bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
		FLY.bg.cframe = part.CFrame
		FLY.bv = Instance.new("BodyVelocity", part)
		FLY.bv.velocity = Vector3.new(0, 0.1, 0)
		FLY.bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
	end

	local function killMovers()
		pcall(function() if FLY.bg then FLY.bg:Destroy() end end)
		pcall(function() if FLY.bv then FLY.bv:Destroy() end end)
		FLY.bg = nil
		FLY.bv = nil
		FLY.torso = nil
	end

	local function lockAnimate()
		local c = curChar()
		if not c then return end
		local a = c:FindFirstChild("Animate")
		if a then pcall(function() a.Disabled = true end) end
		local h = curHum()
		if h then
			pcall(function()
				for _, v in ipairs(h:GetPlayingAnimationTracks()) do
					table.insert(FLY.tracks, v)
					v:AdjustSpeed(0)
				end
			end)
		end
	end

	local function unlockAnimate()
		local c = curChar()
		if c then
			local a = c:FindFirstChild("Animate")
			if a then pcall(function() a.Disabled = false end) end
		end
		for _, v in ipairs(FLY.tracks) do
			pcall(function() v:AdjustSpeed(1) end)
		end
		FLY.tracks = {}
	end

	local function spawnWalkers()
		FLY.walkGen = FLY.walkGen + 1
		local myGen = FLY.walkGen
		task.spawn(function()
			local hb = RunService.Heartbeat
			local c = lp.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			while FLY.on and FLY.walkGen == myGen and c and h and h.Parent and hb:Wait() do
				if h.MoveDirection.Magnitude > 0 then
					pcall(function() c:TranslateBy(h.MoveDirection * FLY.speeds) end)
				end
			end
		end)
	end

	local function startMoverLoop()
		FLY.moveGen = FLY.moveGen + 1
		local myGen = FLY.moveGen
		task.spawn(function()
			local ctrl = { f = 0, b = 0, l = 0, r = 0 }
			local lastctrl = { f = 0, b = 0, l = 0, r = 0 }
			local maxspeed = 50
			local speed = 0
			local rs = RunService.RenderStepped
			while FLY.on and FLY.moveGen == myGen and rs:Wait() do
				if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
					speed = speed + 0.5 + (speed / maxspeed)
					if speed > maxspeed then speed = maxspeed end
				elseif speed ~= 0 then
					speed = speed - 1
					if speed < 0 then speed = 0 end
				end
				local cam = workspace.CurrentCamera
				local cf = cam and cam.CFrame
				if cf and FLY.bv then
					local look = cf.lookVector
					local v
					if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
						local right = (cf * CFrame.new(ctrl.l + ctrl.r, (ctrl.f + ctrl.b) * 0.2, 0)).p - cf.p
						v = (look * (ctrl.f + ctrl.b) + right) * speed
						lastctrl = { f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r }
					elseif speed ~= 0 then
						local right = (cf * CFrame.new(lastctrl.l + lastctrl.r, (lastctrl.f + lastctrl.b) * 0.2, 0)).p - cf.p
						v = (look * (lastctrl.f + lastctrl.b) + right) * speed
					else
						v = Vector3.new(0, 0, 0)
					end
					pcall(function() FLY.bv.velocity = v end)
				end
				if cf and FLY.bg then
					pcall(function()
						FLY.bg.cframe = cf * CFrame.Angles(-math.rad((ctrl.f + ctrl.b) * 50 * speed / maxspeed), 0, 0)
					end)
				end
			end
		end)
	end

	startFly = function()
		if FLY.on then return end
		local c = curChar()
		local h = curHum()
		if not c or not h then return end
		FLY.on = true
		FLY.speeds = math.max(math.floor(Config.FlySpeed), 1)
		setStates(false)
		pcall(function() h:ChangeState(Enum.HumanoidStateType.Swimming) end)
		pcall(function() h.PlatformStand = true end)
		lockAnimate()
		makeMovers()
		spawnWalkers()
		startMoverLoop()
	end

	stopFly = function()
		if not FLY.on then return end
		FLY.on = false
		FLY.walkGen = FLY.walkGen + 1
		FLY.moveGen = FLY.moveGen + 1
		killMovers()
		unlockAnimate()
		restoreFlyOnly()
		local h = curHum()
		if h then
			pcall(function() h.PlatformStand = false end)
			pcall(function() h:ChangeState(Enum.HumanoidStateType.RunningNoPhysics) end)
		end
		restoreStates()
		if syncAntiFling then syncAntiFling() end
	end

	setFlySpeeds = function(v)
		FLY.speeds = math.max(math.floor(v), 1)
		if FLY.on then spawnWalkers() end
	end

	FLY.ch = lp.CharacterAdded:Connect(function(c)
		task.wait(0.7)
		if FLY.on then stopFly() end
		local h = c:FindFirstChildOfClass("Humanoid")
		if h then pcall(function() h.PlatformStand = false end) end
		local a = c:FindFirstChild("Animate")
		if a then pcall(function() a.Disabled = false end) end
	end)
end

destroyRing = function()
	if ringFolder then pcall(function() ringFolder:Destroy() end) end
	ringFolder = nil
	ringParts = {}
end
function createRing()
	local folder = Instance.new("Folder")
	folder.Name = "SoulRing"
	folder.Parent = workspace
	for i = 1, SEGMENTS do
		local p = Instance.new("Part")
		p.Name = "Seg" .. i
		p.Shape = Enum.PartType.Block
		p.Material = Enum.Material.Neon
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Transparency = 1 - Config.RingAlpha
		p.Parent = folder
		table.insert(ringParts, p)
	end
	return folder
end

rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
function groundY(h, c)
	rayParams.FilterDescendantsInstances = c and { c } or {}
	local res = workspace:Raycast(h.Position + Vector3.new(0, 2, 0),
		Vector3.new(0, -14, 0), rayParams)
	if res then return res.Position.Y end
	return h.Position.Y - 2.85
end

function updateRing(dt)
	local on = active() and Config.ShowRing
	if not on then
		for _, p in ipairs(ringParts) do p.Transparency = 1 end
		return
	end
	local h = hrp()
	if not h then return end
	if not ringFolder or not ringFolder.Parent then
		destroyRing()
		ringFolder = createRing()
	end
	local col = Color3.fromHSV(xmasHue(State.Hue), 0.72, 1)
	local R  = Config.Range
	local cx, cz = h.Position.X, h.Position.Z
	local y  = groundY(h, char()) + Config.RingHeight + 0.06
	local segLen = (2 * math.pi * R / SEGMENTS) * 1.12
	for i, p in ipairs(ringParts) do
		local a = (i - 1) * 2 * math.pi / SEGMENTS
		local pos = Vector3.new(cx + math.cos(a) * R, y, cz + math.sin(a) * R)
		local tangent = Vector3.new(-math.sin(a), 0, math.cos(a))
		p.CFrame = CFrame.lookAt(pos, pos + tangent)
		p.Size = Vector3.new(0.35, 0.12, segLen)
		p.Color = col
		p.Transparency = 1 - Config.RingAlpha
	end
end
LP.CharacterRemoving:Connect(destroyRing)

function pickTarget()
	local myH = hrp()
	if not myH then return nil end
	if State.Target then
		if State.Target.Parent ~= Players then return nil end
		local th = targetHrp(State.Target)
		if not th then return nil end
		if Config.IgnoreRange or (th.Position - myH.Position).Magnitude <= Config.Range then
			return State.Target
		end
		return nil
	end
	local best, bestD = nil, Config.Range
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local th = targetHrp(p)
			if th then
				local d = (th.Position - myH.Position).Magnitude
				if d <= Config.Range and d < bestD then best, bestD = p, d end
			end
		end
	end
	return best
end

function goalBehind(p)
	local tH = targetHrp(p)
	if not tH then return nil end
	local look = tH.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 1e-3 then flat = Vector3.new(0, 0, 1) end
	flat = flat.Unit
	local pos = tH.Position - flat * Config.Distance
	pos = Vector3.new(pos.X, tH.Position.Y, pos.Z)
	return CFrame.lookAt(pos, Vector3.new(tH.Position.X, pos.Y, tH.Position.Z))
end

task.spawn(function()
	while alive() do
		task.wait(Config.Interval)
		State.Locked = active() and pickTarget() or nil
	end
end)

function updateMove(dt)
	if not State.Locked then return end
	local g = goalBehind(State.Locked)
	if not g then return end
	local h = hrp()
	if not h then return end
	local s = Config.TeleportSpeed
	if s <= 0 then return end
	local dist = (h.Position - g.Position).Magnitude
	if dist < 0.05 then
		h.CFrame = g
		if syncAntiFling then syncAntiFling() end
		return
	end
	h.CFrame = h.CFrame:Lerp(g, math.clamp(s * dt / dist, 0, 1))

	if syncAntiFling then syncAntiFling() end
end

drawCache = {}
drawAcc = 0

function drawRoot()
	if drawFolder and drawFolder.Parent then return drawFolder end
	drawFolder = Instance.new("Folder")
	drawFolder.Name = "BackLockDraw"
	drawFolder.Parent = workspace
	return drawFolder
end

function screenLine()
	local f = Instance.new("Frame")
	f.Name = "BackLockLine"
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = ACCENT
	f.ZIndex = 38
	f.Parent = gui
	return f
end

function setScreenLine(f, sx, sy, ex, ey, col, thick)
	local dx, dy = ex - sx, ey - sy
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 1 then f.Visible = false return end
	f.Visible = true
	f.Position = UDim2.fromOffset((sx + ex) / 2, (sy + ey) / 2)
	f.Size = UDim2.fromOffset(len, thick)
	local ang
	if math.atan2 then ang = math.atan2(dy, dx) else ang = math.atan(dy, dx) end
	f.Rotation = math.deg(ang)
	f.BackgroundColor3 = col
end

function screenBox()
	local f = Instance.new("Frame")
	f.Name = "BackLockBox"
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ZIndex = 39
	f.Parent = gui
	local st = Instance.new("UIStroke")
	st.Thickness = 1.5
	st.Color = ACCENT
	st.Parent = f
	return f
end

function distLabel()
	local t = Instance.new("TextLabel")
	t.Name = "BackLockDist"
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.BackgroundTransparency = 1
	t.TextSize = 10
	t.TextStrokeColor3 = C.INK
	t.TextStrokeTransparency = 0
	t.ZIndex = 40
	local fnt = nil
	pcall(function() fnt = Enum.Font.Arcade end)
	if not fnt then pcall(function() fnt = Enum.Font.Code end) end
	t.Font = fnt or Enum.Font.GothamBold
	t.Parent = gui
	return t
end

function nameLabel()
	local t = Instance.new("TextLabel")
	t.Name = "BackLockName"
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 12
	t.TextStrokeColor3 = C.INK
	t.TextStrokeTransparency = 0
	t.ZIndex = 39
	t.Parent = gui
	return t
end

function removeCache(rec)
	if not rec then return end
	pcall(function() if rec.hl and rec.hl.Parent then rec.hl:Destroy() end end)
	pcall(function() if rec.ray and rec.ray.Parent then rec.ray:Destroy() end end)
	pcall(function() if rec.box and rec.box.Parent then rec.box:Destroy() end end)
	pcall(function() if rec.dist and rec.dist.Parent then rec.dist:Destroy() end end)
	pcall(function() if rec.name and rec.name.Parent then rec.name:Destroy() end end)
end

clearDraw = function()
	for _, rec in pairs(drawCache) do removeCache(rec) end
	drawCache = {}
	if drawFolder then pcall(function() drawFolder:Destroy() end) end
	drawFolder = nil
	for _, o in ipairs(workspace:GetChildren()) do
		if o.Name == "BackLockDraw" then
			pcall(function() o:Destroy() end)
		end
	end
	local names = { BackLockName = true, BackLockLine = true,
		BackLockBox = true, BackLockDist = true }
	for _, o in ipairs(gui:GetChildren()) do
		if names[o.Name] then pcall(function() o:Destroy() end) end
	end
end

function skipDraw(p)
	if not State.DrawTeam then return false end
	local t = LP.Team
	return t ~= nil and p.Team == t
end

function updateDraw(dt)
	if not State.DrawInit then
		if next(drawCache) then clearDraw() end
		return
	end
	drawAcc = drawAcc + dt
	if drawAcc < 0.06 then return end
	drawAcc = 0
	local myH = hrp()
	local cam = workspace.CurrentCamera
	if not myH or not cam then return end
	local want = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and not skipDraw(p) then
			local c = p.Character
			local tH = c and c:FindFirstChild("HumanoidRootPart")
			if c and tH then
				want[p] = true
				local rec = drawCache[p]
				if not rec or rec.c ~= c then
					if rec then removeCache(rec) end
					rec = { c = c }
					drawCache[p] = rec
				end
				local col = Color3.fromHSV(xmasHue((State.Hue + ((p.UserId or 0) % 20) / 40) % 1), 0.72, 1)

				if State.DrawHL then
					if not rec.hl or not rec.hl.Parent then
						local h = Instance.new("Highlight")
						h.FillColor = col
						h.OutlineColor = col
						h.FillTransparency = 0.75
						h.OutlineTransparency = 0
						pcall(function() h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
						h.Adornee = c
						h.Parent = drawRoot()
						rec.hl = h
					end
				elseif rec.hl then
					pcall(function() rec.hl:Destroy() end)
					rec.hl = nil
				end

				if State.DrawRay or State.DrawBox or State.DrawDist then
					local sp, vis = cam:WorldToViewportPoint(tH.Position)
					if vis and sp.Z > 0 then
						if State.DrawRay then
							if not rec.ray or not rec.ray.Parent then rec.ray = screenLine() end
							local vp = cam.ViewportSize
							local sx = vp.X / 2
							local sy = (State.DrawRaySide == "bottom") and vp.Y or 0
							setScreenLine(rec.ray, sx, sy, sp.X, sp.Y, col, 1.5)
						end
						if State.DrawBox then
							if not rec.box or not rec.box.Parent then rec.box = screenBox() end
							local a = cam:WorldToViewportPoint(tH.Position + Vector3.new(0, 2.2, 0))
							local b = cam:WorldToViewportPoint(tH.Position - Vector3.new(0, 3, 0))
							local hh = math.abs(b.Y - a.Y)
							local ww = math.max(hh * 0.55, 14)
							rec.box.Position = UDim2.fromOffset(sp.X, sp.Y)
							rec.box.Size = UDim2.fromOffset(ww, hh)
							local st = rec.box:FindFirstChildOfClass("UIStroke")
							if st then st.Color = col end
							rec.box.Visible = true
						end
						if State.DrawDist then
							if not rec.dist or not rec.dist.Parent then rec.dist = distLabel() end
							local ft = cam:WorldToViewportPoint(tH.Position - Vector3.new(0, 3, 0))
							rec.dist.Position = UDim2.fromOffset(sp.X, ft.Y + 4)
							rec.dist.Text = string.format("%.0fm", (tH.Position - myH.Position).Magnitude)
							rec.dist.TextColor3 = col
							rec.dist.Visible = true
						end
					else
						if rec.ray then rec.ray.Visible = false end
						if rec.box then rec.box.Visible = false end
						if rec.dist then rec.dist.Visible = false end
					end
				end
				if not State.DrawRay and rec.ray then
					pcall(function() rec.ray:Destroy() end)
					rec.ray = nil
				end
				if not State.DrawBox and rec.box then
					pcall(function() rec.box:Destroy() end)
					rec.box = nil
				end
				if not State.DrawDist and rec.dist then
					pcall(function() rec.dist:Destroy() end)
					rec.dist = nil
				end

				if State.DrawName or State.DrawDispName then
					if not rec.name or not rec.name.Parent then rec.name = nameLabel() end
					local sp, vis = cam:WorldToViewportPoint(tH.Position + Vector3.new(0, 2.6, 0))
					if vis and sp.Z > 0 then
						local lines = {}
						if State.DrawDispName then table.insert(lines, p.DisplayName) end
						if State.DrawName then table.insert(lines, p.Name) end
						rec.name.Position = UDim2.fromOffset(sp.X, sp.Y)
						rec.name.Text = table.concat(lines, "\n")
						rec.name.TextColor3 = col
						rec.name.Visible = true
					else
						rec.name.Visible = false
					end
				elseif rec.name then
					pcall(function() rec.name:Destroy() end)
					rec.name = nil
				end
			end
		end
	end
	for p, rec in pairs(drawCache) do
		if not want[p] then
			removeCache(rec)
			drawCache[p] = nil
		end
	end
end

LEAK_PARTS = {
	"Head", "UpperTorso", "LowerTorso", "Torso",
	"LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
	"RightUpperLeg", "RightLowerLeg", "RightFoot",
	"LeftArm", "RightArm", "LeftLeg", "RightLeg",
}

function aimWorld(c, tH, origin)
	local wp
	if State.AimPart == "head" then
		local hd = c and c:FindFirstChild("Head")
		wp = (hd and hd.Parent) and hd.Position or (tH.Position + Vector3.new(0, 1.8, 0))
	else
		wp = tH.Position
	end
	if not State.AimLeak or not origin or not c then return wp end
	local hitRec = leakWP[c]
	if hitRec and os.clock() - hitRec.t < 0.12 then return hitRec.p end
	if next(leakWP) and (os.clock() - (leakSweep or 0)) > 8 then
		leakWP = {}
		leakSweep = os.clock()
	end
	leakSweep = leakSweep or os.clock()
	local me = char()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = (me and c) and { me, c } or (c and { c } or {})
	params.IgnoreWater = true
	local function seen(q)
		local dir = q - origin
		if dir.Magnitude < 0.01 then return true end
		local ok, hit = pcall(function() return workspace:Raycast(origin, dir, params) end)
		if not ok or not hit then return true end
		return (hit.Position - origin).Magnitude >= dir.Magnitude - 0.6
	end
	local result = wp
	if not seen(wp) then
		for _, n in ipairs(LEAK_PARTS) do
			local o = c:FindFirstChild(n)
			if o and o:IsA("BasePart") and seen(o.Position) then
				result = o.Position
				break
			end
		end
	end
	leakWP[c] = { p = result, t = os.clock() }
	return result
end

function targetScreenRadius(rec, cam)
	local c = rec.wp or rec.tH.Position
	local a = cam:WorldToViewportPoint(c)
	local b = cam:WorldToViewportPoint(c + Vector3.new(0, 3, 0))
	local h = math.abs(b.Y - a.Y)
	return math.clamp(h * 0.55, 18, Config.AimRadius)
end

function smoothRing(targetR, dt)
	local a = math.clamp(dt * 7, 0, 1)
	State.AimCurR = State.AimCurR + (targetR - State.AimCurR) * a
	aimRing.Size = UDim2.new(0, State.AimCurR * 2, 0, State.AimCurR * 2)
end

function updateAim(dt)
	if not State.Aim or aimSetLayer.Visible then
		State.AimCamCF = nil
		State.AimCamDist = nil
		return
	end
	local cam = workspace.CurrentCamera
	local h = hrp()
	if not cam or not h then return end

	local t = os.clock()
	aimStroke.Color = Color3.fromHSV(xmasHue(State.Hue), 0.72, 1)
	aimStroke.Transparency = 0.2 + 0.25 * math.sin(t * 3)
	aimRing.Rotation = (aimRing.Rotation + dt * 8) % 360

	local maxR = Config.AimRadius
	if State.AimTouch and not State.AimHolding then
		State.AimTarget = nil
		State.AimRec = nil
		State.AimCamCF = nil
		State.AimCamDist = nil
		smoothRing(maxR * (0.97 + 0.03 * math.sin(t * 4)), dt)
		return
	end

	local vp = cam.ViewportSize
	local cx, cy = vp.X / 2, vp.Y / 2

	local function covered(wp, c)
		if not State.AimCover then return false end
		local ok, res = pcall(function()
			local me = char()
			local mh = me and me:FindFirstChild("HumanoidRootPart")
			if not mh then return false end
			local origin = mh.Position + Vector3.new(0, 1.5, 0)
			local dir = wp - origin
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local excl = {}
			if me then table.insert(excl, me) end
			if c then table.insert(excl, c) end
			params.FilterDescendantsInstances = excl
			params.IgnoreWater = true
			local hit = workspace:Raycast(origin, dir, params)
			if hit then
				return (hit.Position - origin).Magnitude < dir.Magnitude - 0.6
			end
			return false
		end)
		return ok and res == true
	end

	local function probe(p, sticky)
		if not p or p == LP or p.Parent ~= Players or skipDraw(p) then return nil end
		local c = p.Character
		local tH = c and c:FindFirstChild("HumanoidRootPart")
		if not tH then return nil end
		local d3 = (tH.Position - h.Position).Magnitude
		if d3 > Config.AimDist then return nil end
		local myHead = h.Position + Vector3.new(0, 1.5, 0)
		local wp = aimWorld(c, tH, myHead)
		local sp, vis = cam:WorldToViewportPoint(wp)
		if not vis or sp.Z <= 0 then return nil end
		local d2 = math.sqrt((sp.X - cx) ^ 2 + (sp.Y - cy) ^ 2)
		if not sticky and d2 > Config.AimRadius then return nil end
		if covered(wp, c) then return nil end
		return { p = p, c = c, tH = tH, wp = wp, d2 = d2, d3 = d3 }
	end

	local cur = probe(State.AimTarget, State.AimTarget ~= nil)
	if not cur then
		State.AimTarget = nil
		local bestKey = math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			local r = probe(p)
			if r then
				local key = State.AimMode == "near" and r.d3 or r.d2
				if key < bestKey then
					bestKey, cur = key, r
				end
			end
		end
		if cur then State.AimTarget = cur.p end
	end
	State.AimRec = cur

	if cur then
		smoothRing(targetScreenRadius(cur, cam), dt)
	else
		State.AimCamCF = nil
		State.AimCamDist = nil
		State.AimCamLift = nil
		smoothRing(maxR * (0.97 + 0.03 * math.sin(t * 4)), dt)
	end
end

RunService:BindToRenderStep("BackLockAimCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not alive() then return end
	if not State.Aim or aimSetLayer.Visible then
		State.AimCamCF = nil
		State.AimCamDist = nil
		State.AimCamLift = nil
		return
	end
	if State.AimTouch and not State.AimHolding then
		State.AimCamCF = nil
		State.AimCamDist = nil
		return
	end
	local rec = State.AimRec
	local cam = workspace.CurrentCamera
	local h = hrp()
	if not rec or not cam or not h then
		State.AimCamCF = nil
		State.AimCamDist = nil
		return
	end
	local focus = h.Position + Vector3.new(0, 1.5, 0)
	local wp = rec.wp or aimWorld(rec.c, rec.tH)
	if State.AimCamDist == nil then
		local rel = cam.CFrame.Position - focus
		State.AimCamDist = math.clamp(Vector3.new(rel.X, 0, rel.Z).Magnitude, 0.6, 30)
		State.AimCamLift = math.clamp(rel.Y, 0, 6)
		State.AimCamCF = cam.CFrame
	end
	local flat = Vector3.new(wp.X - focus.X, 0, wp.Z - focus.Z)
	if flat.Magnitude < 1e-3 then flat = Vector3.new(0, 0, 1) end
	local camPos = focus - flat.Unit * State.AimCamDist + Vector3.new(0, State.AimCamLift, 0)
	local desired = CFrame.lookAt(camPos, wp)
	local alpha = math.clamp((1 - Config.AimSmooth) * Config.AimSpeed * dt, 0.01, 1)
	State.AimCamCF = State.AimCamCF:Lerp(desired, alpha)
	cam.CFrame = State.AimCamCF
	local f = State.AimCamCF.LookVector
	local f2 = Vector3.new(f.X, 0, f.Z)
	if f2.Magnitude > 1e-3 then
		h.CFrame = CFrame.lookAt(h.Position, h.Position + f2.Unit)
	end
end)

if UIS.JumpRequest then
	UIS.JumpRequest:Connect(function()
		if not State.InfJump or State.Fly then return end
		local c = char()
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if hum and hum.Parent then
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
		end
	end)
end

function restoreExtras()
	if not (State.Noclip or State.NoFallDamage) then
		for p, v in pairs(extraCC) do
			pcall(function() if p and p.Parent then p.CanCollide = v end end)
		end
		extraCC = {}
	end
	if not State.LockHeight then State.LockY = nil end
end

function updateExtras(dt)
	local c = char()
	local h = hrp()
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if State.InfJump and hum and hum.Parent and not State.Fly then
		pcall(function() hum.Jump = true end)
	end
	if State.LockHeight and h and not State.Fly then
		if State.LockY == nil then State.LockY = h.Position.Y end
		local p = h.Position
		if math.abs(p.Y - State.LockY) > 0.04 then
			pcall(function()
				local cf = h.CFrame
				h.CFrame = CFrame.new(p.X, State.LockY, p.Z) * (cf - cf.Position)
			end)
			if syncAntiFling then syncAntiFling() end
		end
	end
	extraAcc = extraAcc + dt
	if extraAcc < 0.12 then return end
	extraAcc = 0
	if (State.Noclip or State.NoFallDamage) and c and not State.Fly then
		for _, o in ipairs(c:GetDescendants()) do
			if o:IsA("BasePart") and o.Name ~= "HumanoidRootPart" and o.CanCollide then
				if extraCC[o] == nil then extraCC[o] = o.CanCollide end
				o.CanCollide = false
			end
		end
	elseif not (State.Noclip or State.NoFallDamage) and next(extraCC) then
		restoreExtras()
	end
end

function updateAutoRotate()
	local c = char()
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if hum then hum.AutoRotate = not (State.Aim and State.AimRec ~= nil) end
end

function updateFly(dt)
	if not joyDragging then
		joyKnobY = joyKnobY * (1 - math.clamp(dt * 12, 0, 1))
	end
	flyJoyKnob.Position = UDim2.new(0.5, 0, 0.5, joyKnobY)
	State.FlyAdvY = -joyKnobY / 52
	if not State.Fly or not State.FlyVert or not State.FlyAdvOpt then return end
	if flySetLayer.Visible then return end
	local h = hrp()
	if not h then return end
	local dy = State.FlyAdvY * 60 * dt
	if math.abs(dy) > 0.001 then
		pcall(function() h.CFrame = h.CFrame * CFrame.new(0, dy, 0) end)
	end
end

RunService.RenderStepped:Connect(function(dt)
	if not alive() then return end
	State.Hue = (State.Hue + dt * Config.HueSpeed) % 1
	updateAutoRotate()
	updateExtras(dt)
	updateRing(dt)
	updateMove(dt)
	updateDraw(dt)
	updateAim(dt)
	updateFly(dt)
end)

purgeRemnants = function()

	purgeSoulRings()
	destroyRing()
	clearDraw()
	State.Locked = nil

	for _, g in ipairs(PlayerGui:GetChildren()) do
		if g ~= gui and g.Name == "BackLockPanel" then
			pcall(function() g:Destroy() end)
		end
	end

	setAntiFall(State.NoFallDamage)
	setAntiFling(State.AntiFling)
end

shutdownFeatures = function()

	if stopFly then stopFly() end
	State.Master = false
	State.Outfit = false
	State.OutfitOpen = false
	State.Locked = nil
	State.Target = nil
	State.NoFallDamage = false
	State.AntiFling = false
	State.DrawInit = false
	State.DrawHL = false
	State.DrawRay = false
	State.DrawName = false
	State.DrawDispName = false
	State.DrawTeam = false
	State.Aim = false
	State.AimTouch = false
	State.AimHolding = false
	State.AimTarget = nil
	State.AimRec = nil
	State.AimCamCF = nil
	State.AimCamDist = nil
	State.AimCamLift = nil
	State.AimCurR = Config.AimRadius
	State.AimCover = false
	State.AimLeak = false
	State.DrawBox = false
	State.DrawDist = false
	State.InfJump = false
	State.Noclip = false
	State.LockHeight = false
	State.LockY = nil
	State.SfxOn = true
	State.SfxMode = "community"
	leakWP = {}
	State.Fly = false
	State.FlyAdvOpt = false
	State.FlyVert = false
	tgFlyVert.Frame.Visible = false
	bFlySetPos.Visible = false
	flyWin:SetAttribute("FullH", 96)
	if flyWin.Size.Y.Offset > 30 then flyWin.Size = UDim2.new(0, 198, 0, 96) end
	State.FlyAdvY = 0
	joyKnobY = 0
	joyDragging = false

	tgMaster.Set(false, false)
	tgOutfit.Set(false, false)
	tgNoFall.Set(false, false)
	tgFling.Set(false, false)
	tgDrawInit.Set(false, false)
	tgDrawHL.Set(false, false)
	tgDrawRay.Set(false, false)
	tgDrawName.Set(false, false)
	tgDrawDispName.Set(false, false)
	tgDrawTeam.Set(false, false)
	tgAim.Set(false, false)
	tgAimTouch.Set(false, false)
	tgAimTeam.Set(false, false)
	tgAimCover.Set(false, false)
	tgAimLeak.Set(false, false)
	tgDrawBox.Set(false, false); tgDrawDist.Set(false, false)
	tgInfJump.Set(false, false); tgNoclip.Set(false, false)
	tgLockHeight.Set(false, false)
	tgFly.Set(false, false)
	tgFlyVert.Set(false, false)
	tgFlyAdvOpt.Set(false, false)

	setAntiFall(false)
	setAntiFling(false)
	restoreExtras()
	refreshTouchDots()
	paintSfxMode()
	if GODCh then pcall(function() GODCh:Disconnect() end) end
	if AF then
		pcall(function() if AF.pre then AF.pre:Disconnect() end end)
		pcall(function() if AF.step then AF.step:Disconnect() end end)
		pcall(function() if AF.ch then AF.ch:Disconnect() end end)
	end
	if FLY then pcall(function() if FLY.ch then FLY.ch:Disconnect() end end) end

	aimRing.Visible = false
	crossHolder.Visible = false
	for _, f in ipairs(touchFrames) do f.Visible = false end
	aimSetLayer.Visible = false
	flyJoy.Visible = false
	flySetLayer.Visible = false
	flyWin.Visible = false
	destroyRing()
	purgeSoulRings()
	clearDraw()

	outfit.Visible = false
	if introGuiRef then
		pcall(function() introGuiRef:Destroy() end)
		introGuiRef = nil
	end
	pcall(function() game:GetService("StarterGui"):SetCore("TopbarEnabled", true) end)
	refreshPlayers()
end

if playIntro then
	task.spawn(function()
		pcall(installSfx)
		playIntro()
	end)
end
