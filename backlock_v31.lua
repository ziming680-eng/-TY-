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
}

SFX = {
	click  = 0,
	toggle = 0,
	tick   = 0,
	open   = 0,
	close  = 0,
}
SFX_VOL = 0.35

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
}

SFX_GAIN  = { click = 1.00, toggle = 1.20, tick = 0.45, open = 1.15, close = 0.92 }
SFX_PITCH = { click = 1.00, toggle = 1.10, tick = 1.90, open = 1.25, close = 0.72 }
SFX_MODES = { "community", "builtin", "embed" }
SFX_LABEL = { community = "社区", builtin = "内置", embed = "内嵌" }
EMBED_ASSET = {}

IMG_B64 = {
	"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",
	"qfBH6T4XhHLWfH7vRHXHdw8Zie8OZycnl82e5oF5q9CFR6dfKlTpNcVOpLMN/Jpo8HGHhnZp19Kxruaip05rhnB/tIZI5V1DoxzEWiZfXS7Va1acNxc2FlXhF71qcd18U9jdb6PZS7Y2eq21SH5suIu6jlpcE/qterz8Guh5WmV7S5uX7LKrBqOZwlHbHgz12+CLajnC",
	"5Jc/I4LTx7RGpejXHF+8zuHy2sdotTvrqvF3lanbym+GjGXClHOyeN+XieKfaXFrR1azUq9GVGq88Lkvej+KPlL6xr2NXgrR91/RmvoyOvDek+2I1LjzYr190zuHOCIpu5nRQnlcL5rkDQnhprZgImFR0WFs7y/t7WL4XWqRhnwy+ZzG+yuJWl7QuYLMqNSM0vHDyVtv",
	"U6WjW+79burihoumUoW1u5KOKVCjDnJ9F/Nnk1db7QUZpS0yMOLku6lL7metb1LbWbShc2tbKhNVITjhuEvBr4tNHF2xvqFro3s86nDXrTiqcU8SwnvL0/E8GkbtxmNy+grelYiZ8OOXaHXYxzPTkkuroT/E0x7Xaiv9xb/wS/E8C0r3Maq7i4rxqZ24JvLPoqdnql1T",
	"j+cdNqXClhKtBRjVj5v6y9UazWlfMQ6+NI8wLtfqOc+zW7/4ZfidNHtpcRf6ewpyX7k3F/bk8y6jpVO5lCnK8UYe63GMZJtc3l4MY29pcNRtL6LqPlTuId236PLX2ojjSfheMeKY8PsdO7TafezjHjlb1nyjV2+UuRlrfZ2z1aEqrjG3vGtq8V9L/Guvrz9T4K5tZUqk",
	"qdWDpVYvDi1g9vs52iqWdSFjqE3K3e0KknvT+P1fuKzSa+6jO/TzT3UfOXdpcaZqPs93BwqQe/g0+TT6p+J10J4eD7ntHo8dZ01wgl7VSTdCXj+4/J/Yz85o1m33dTMakXhp7Pb+ZpW3qV236fNy8+XqY49nJqPgnjJjG2oQrRqwg4VIyUozjJpprrk54V8P3vmbVXj4",
	"k6mHbutvL9F7Farc6nfXML194qdNOGKSSy3h5a/55nt9qb382aNK7pQi6inGEU+W764PmvybXKcb6HEsKpB8vJ9T0fyj1f8A4bhGEn+vjxcKysYfPwOysz6W3zebHSet4RHbcPBodsbylN+0WkLiDTf6NqDT6c+aPz3VLTWdb1a4v529StUqzzKUY4jDGySb2wlhHrU7",
	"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",
	"N1zrbraTUsXVdeMnHhlLnDDzjL5nzW+TbCWEslYxVjuUw1rbbqi8dTdRpzq8fdrPBFzlulsuZyKosbmSqLHMvMOyLOjKMXSjLl7pgqkfFGSqR+siNL7iXXQ1DU7ZYoX1VRX7LllfJnSu0OtJY9oi/WnH8DzONZ5oKovFFZrE+YUnHjn4ehU1bVq8XGpfTjF9IYj9xyRS",
	"hmTbcnzlJ7sw7yPivmbbS+nZXlK5o93KpTeYqcVKPhuhEQtEVpHtgysE5VY48Ga3XTlKTxu8vCwSFXMnJ+i9CdL8od9prlDQrjvri3lVjWi4Zhjijjfr0/oc0fygagr6U/Z6MrRy92i1iSj/AIvH4Hzmr3SublRg806awn4vqcCOvH01Jru0d3yvXdVNs9uE9n6vq1jZ",
	"9sOzsL6xx7VCDdGbWJZXOlL/AJ2eGtmfnmkWPt104zbjTguKfj6H1n5LbqoquoWrbcOGFaK8JZw/5fI0wtY22v61GmsRV21FeC+lj/8AYyre2Hnj348KRSMs1vMefLZKpbWVCKnOFGlFYivwPPra0ppq0g8dJzX3I8DU67r6jXqZyuNqPklsbbaSlTis7xWMGnoRWvKe",
	"8rR1E2vxjtDbVq5cp1Z5k9228tnHVuHP3Y7R+811lKNaSm8vxNaTbwk2/BI6KY4ju5cmW09vDJb8ycUuja9GbKtx3lrQo91Rj3XF78IYlPLz7z645LyNGTVzvobO+rUacJU5ZhJZ4Xujvt9bt6laVKrGVKaeM84s8fS4uratfVlg4qcv+0HFc5SktjinFW0zv4ejGa0R",
	"WY+X2NWlRuoKWU3+zOO58/fTr0qs6EmopfVf0kepaUoada1K1xPhbWZ5e0V4ep4d7cPUeOtH3eJYivDHRmeOvf8Ag2yW7fxctS4hDbOX4I46lWVWWZfBeBg8ptPZoh31rFXnXyTbsp6OgT4NXprlxxlH7P6Hm5wdWltrVbXh596heN1lGOdXiX0ev1u60qaXOpJQ/m/u",
	"Pl6dxVpvMZtfae32pqYjbUl1cpP7EfPmWGscG3UWn1O3w9CnqdSP6yEZLy2Z03XBdac6kVyXFHxXieMerpElUoVKMuSefgyb1ivugx3m3tt8vKBZxdOcoPnFtE6Gzmb7yvC5up1qdtStoyxilRzwxwktstvfn8QaEAPqbClO8vKFtSlCM601CLnLhSb8WbryhOyva9pV",
	"lCVSjNwk6csxbXgzyIyN0KmNiHNMO1SOS+0+ndJzp4hW8ekvX8TONRZPU0alSubmSqriUY8Sj4lL2ilZtK2OtrXitfl8bKjKlcRpXGaW6zJrOF47czXnhn7suT2a2PttZtbadfu+4fDjdcLST8jwK2iSbzbTb/dmv5il4vWLfbe08LTWfMOSlfTSUZw4/Ncz1721nZWU",
	"Li5lGDljFPnLPgbtB0eNnGpqOprhjR3pw5/8X4I8fULi71fUlJUZ+8+ClSSey6L18TmmK3yar4jy9OnVZsePvO5nw6bCTv7lUaEZZxlylyivMXtanZ3MqE5cco/S4OSfge3cU6fZfQ40oRjV1G43bUc4fj6Lp4s+McKspNyhUbby24vcY6xkmbf9fj+K2Trc1IiPl6P5",
	"wpfVn9hY6hS+rP7Dze6qf3c/4WVU6n93P+Fm/o0Zf8h1H+w9RX1PP0Zj26H1ZfYcEYVHFPu5/wALL3dT+7n/AAsejRH/ACPUf7D0Ff087xmejTt51tOd7RanBJtwX0ljmfPd3V/u5/ws97sneO01JULmMlb3DUW5ReIS6P06Myy4oiu6fDXH+oZptqzh9up/Vl9h6On0",
	"Jajbzq20otweHCTxLPT5mvtZoVTSdVfc05O1r5nS4U3w+Mfh9zRxaFe1tL1OncOhUnRb4atPgfvR6/HqiJx1vj5YyOvz1vxuxlqFOMmpQqcUXhxaSwzlub+rWi4x9yD5pc38T6ztxoVOVKlrmlx46FdLvVCPV/Rnjz5PzPi+5rf3VT+Bl8MY7Vi0Ms/VdRMzSZ7fwSFK",
	"pUjUlCOVTjxT35LOM/ajA6KNheXE1ChZ3FWT5KNKT/kfXdnuwN5cVo1tZi7a3W/cp/pJ+W30V9ppfLTHG7S4647XnUQ9T8mthK30251G49yFw1GDe3uRzl+mfuPOt7yNzRvtR5RrV6tVenT7Ejs7bdpLe3s5aJpMoZ4e7rSp/RpxW3BHHXx8FseHRjOPZPhpxbnOm8JL",
	"feRwxW195LduUx/R21tWntj/AKxL5vLe75szp1HTmpLodFPTbub3pqH+KSR2R0mdRxdetCPDFRxThjOPHxfmelOnmc4r320XFNV6CqU92llefkcEJyjJShJxkuTi8M+i9hp0bd9w5Nrd8TzkztJw4eFRipLwSWTKs8Z4tcl4vT1K/wA3zao1pfRpTfpBmatLp8rer/Cz",
	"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",
}
IMG_ASSET = nil

sfxOK = {}
sfxGen = {}

EMBED = {
	click = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU4Ljc2LjEwMAAAAAAAAAAAAAAA//tAwAAAAAAAAAAAAAAAAAAAAAAAWGluZwAAAA8AAAAEAAAE/QC3t7e3t7e3t7e3t7e3t7e3t7e3t7e3t7fW1tbW1tbW1tbW1tbW1tbW1tbW1tbW1tbW6+vr6+vr6+vr6+vr6+vr6+vr6+vr6+vr6/////////////////////////////////8AAAAATGF2YzU4LjEzAAAAAAAAAAAAAAAAJALVAAAAAAAABP0Cb6DHAAAAAAD/+8DEAAAHaENLtPSAIlUQ7H89xoCEAAAAACbgAXv73u/V5pj0E4UDWW8W8Tcha2RittdGKxW2QADA2TzpQEATB8+CBwEDnB9/ggCADB/gg444AEAgAUAwAf0TggAAAAAwDQHVF1DTAWAhdswAgTjBGAGMIAx4uoYIA7kHEoHhq4EJGMqBaYD4G6EowNgKg4BMx+aTBhiAQGMJGyBTAImOgUw3qUA4REAxfC+YGGjpDoFAQfMcm8eewKGoEAwCBzU50DA5r3PCAOIgY3pdhVPfK2sv//+B4nTRSaoqolYey4LmTn8alZcAAAAAADgAABmJcFUqSjhBUAjA8BDD0HAUGxgyJxkfIBp0upmcOJh4DaVheJg0EytnL+iqsc1HmgD5hwGr2avSqXdfVEA045BwSkS41ehpbOV/6NwJwCRABD0Muksl6kPYkmshJMQsQzBNaopDaeWRUWiLUFY+1yl+tKYBzkwq78egjVJ7AADGyoBd0C+63VHmHgoDWjyo5lTod9AAsdhms6jtqwxfXsZfPIFQtZufUg2INXgBCCJyQqQkOGJWMFQN1CEixX6pWXRXPWVCBELTdq7jtBSUJstMQU1FMy4xMDCqqqqqqqqqqqqqqgB2UChRa8AAADbiMIr1SUJUAJwtUHCtte6cWglD9e+f9UiAHHtJegF8oVlCgsD4kHiWv7KiqkxBTUUzLjEwMKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqv/7MMT6gEpIUzf93YAgs4jqPZgxzKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqv/7EMT+AEXMR0/GYWPgqonpfBw0bKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq//sQxPEAxOBRN+A9Y2A7BCOgAaSNqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqo=",
	toggle = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU4Ljc2LjEwMAAAAAAAAAAAAAAA//tAwAAAAAAAAAAAAAAAAAAAAAAAWGluZwAAAA8AAAAGAAAH8QBlZWVlZWVlZWVlZWVlZWVlfHx8fHx8fHx8fHx8fHx8fHzY2NjY2NjY2NjY2NjY2NjY5eXl5eXl5eXl5eXl5eXl5eXy8vLy8vLy8vLy8vLy8vLy8v////////////////////8AAAAATGF2YzU4LjEzAAAAAAAAAAAAAAAAJAJbAAAAAAAAB/Hmv2tVAAAAAAD/+7DEAAAG0DNCdYSAKdEMqv89tIEubgADP5tpaJ5Zcs2uMGCO9zq0HHgZhixHEvSsDAIEkV0cw8A8AEbDw9/gBn/4eH/7vAABGHjwDAAAAgAkXlcPQwAAAAAAAoAiOAkhUAUwMgOBoAYwOADzECJMNIUIExQSATOdDGBIRIhAAMA8EIwMgMxoBEwLhjlWmASAAdUAsLOVNwwKDBrMvmpuyIwIDiLuq2f66IMfl/2xXIap///clv4xCocpJu/9D2noQQRgJ/AAAAoBVoT2LRW0EKEkCBzaeSYwrUu1dLuzu2wBCEcR5bqy6tufL2aoUAAgBKHADSVtMbTsYWSAAxkRhoFqEMCAnAyZOlTZnLhPCMuDmn4qmdLbQSlNKYFv0EAAAAJ3IyAAYFAAwBArMB8BclAMMBQCowUAPDArB9MEcP01/XAzKHFeMUAQIwogXzEnETMBENQw3AUDA1BnMJkF8y0w+ghlCwYyFIcu2KCRkgkYSfnsi55eWaGRGaFBmBgbQJm4xZw7KZCMGnKxtZ2ocYMFCQIIwEwcDUZLcFvFjAAEBQIskwEFL1pkGBAC3C3AKAG1Lrl23CLgIaNlLKJ8LTQDtnTkRQgVYdHx9Uh2DtwSEeRga6zIBwNlgCAQNgDNgOBtoKAYQgHDZwAYnEAGDwXBNoUBtYECQuCZ8gFDQoFCoXJygIOEAYZFYbWChImCBgjFbyAURIyRMVmygocRk6pGTpChguK3kYrkQEiYrNqE71EEUbdIG6QYujkgYpAwujbUQRQILRt0gYmgRngEdkeAZtoIAAAABX/0QABgrBgmGUEaVQPjBpBkMDUBowCgkf/7QMTZAEWgPVXdp4Agx4cnvd0ZHDDOCnMHQQMyDi8TIXF6MGUIMxOiLzPIL8NLUbkxZA9TCkBXHACjAeBbMBsBMwLgFTAAAFIgBTABASMB8CgwHwCTCmEzNWTEEjBawMExDMMaMKLBijAIAYkwSgEZMDKASTATwLgwNsC+MBvABzAawKQ6uAMzITaIs4JVMANDaXY2UwAima60GkhRjyWa0niyYZelGnnBhoSZknmakgyHmTFp//vAxPoAJrWhI69tL+5duKR97+5MjwCCRgyciHiIwYdMgG0UzEB8xwNFAAwsQBQsMAZhgaRAoMCTDAdUABCDCwBW8wIJBQai8hJXqvJB5s6cqYMOI9KavAkMyZuKYr2sCYlSMqZdE2GuLBTOoU4TOp9rLXZQ1pxoJZ1Az6tdkDhNep3Bd6StZgWAmvSd9Xdruy/Mw5UWiLkzj6u7SO07025MOx5yZDDTvW31d2o7UOzTlSKIu7OPs/1yGpddhmdlUatyqNZxmW3I1PTMavymM4RqXXYZtVYzelUazjMtuxmzlTdq0uFWzqmtbpeVsQP4A8CuAAABHUIlfq0OsvJspAYwngjhYgX2sA6cMOQ/csu6qwEDBQLKJO92ZcDG/wWATtICOAXgDiVxhKZCNuoY4YUEYPIAZeh9yI3SP5G6Sv+5gZEkzqvXmtUAmZMDcD+AAAAuI/M/YQ3VZsXVgMLiFgnndSX0j+Rukp/zsCFyYDsOMfC2oAmYUFgwuOVALcnZYi7yKIFoKEJObS3EYIdN+z0pi0gRoS1uTEFNRTMuMTAwAHmmF5BBgAAAImFmOUelPBaUsKS5KF3qld0/ypRKyGvaAm5OvXm8T8XE+C9AVy/QPBEVxUxBTUUzLjEwMFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+xDE9oBGJD03oGOC6KcHZ/wMbFxVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7EMTygMVwOzfgbwMgjgdm+Ay8ZFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//sQxPAAxBw5OeAF4iBLhuQgB5SdVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVU=",
	tick = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU4Ljc2LjEwMAAAAAAAAAAAAAAA//tAwAAAAAAAAAAAAAAAAAAAAAAAWGluZwAAAA8AAAADAAAEYAC4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLjo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Ojo6Oj///////////////////////////////////////////8AAAAATGF2YzU4LjEzAAAAAAAAAAAAAAAAJAU5AAAAAAAABGC7SU2oAAAAAAD/+7DEAAAIAEdJtPeAKfgQ63871IGIAAAAAGXgAXve973veAwIYWwegTQhChC/AAAAYDkaE+h7PHu8ePHkTL9+XPjh48AEf/h4ef7vAABGf/+AAAAIagROACAAAKADdFoYAAAAAL0kISlzh0C/8CAKYVhksKYLBz5hKIJgqORn8W4FFIk+5lBhSDBx8MJUAk0ZIcwxAwIB7NU67wqESRLwjABORHBUBTMIgjC8FatOZWiKKBNa6GAg2PnvzC6SepK12lq8////kFPnbuUw0m7/wpPaqru2AAAAOAAAKtmtTXYdgxYZpy+nCVN2IrlLqmAF54U+edQGiftyX5vZZf+8cai0gKcEbg4FdzXoelz5XWAAHfAFMxABk5HoaYE40QpAJGBs75Zer//2HhIFCUpMQU1FMy4xMDCqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqoACgAApIJBhIELLDLvULC9TEFNRTMuMTAwVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7UMTPgEesUT/9vIAgegkpvAYY7VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+xDE3gPB9CcZAATIIAAANIAAAARVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVQ==",
	open = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU4Ljc2LjEwMAAAAAAAAAAAAAAA//tAwAAAAAAAAAAAAAAAAAAAAAAAWGluZwAAAA8AAAAIAAAGNACCgoKCgoKCgoKCgoKbm5ubm5ubm5ubm5usrKysrKysrKysrKysvLy8vLy8vLy8vLy8zc3Nzc3Nzc3Nzc3Nzd7e3t7e3t7e3t7e3u/v7+/v7+/v7+/v7+////////////////8AAAAATGF2YzU4LjEzAAAAAAAAAAAAAAAAJAR3AAAAAAAABjSKrDE8AAAAAAD/+7DEAAAHACc9VYCAKc4Qq/889sAAAAlL+AAC5ZctFOFI2GJBsYaBK8YApo4kYllJSUlgYeHh+YAAAAB4eHh48AAAD/Dw8PHgHu4BjwAAACPBQCUCUJAiAAAAAAAqH+YjqVxhLCDmUjHfBYABFNGALIw7AwDO8JrME4JMOAefcSCAAQKZg0AACwAYkDkngJKP98XX8OQfxCCSn6pP+r0Cc9idKZzOX/8vZuLCGL7bFYoUb//ucO0SFM074OvAn9DVUgAAffAAAABaSJ0HhYBAAyapOGgiwFBDFwFnUGIlq2r+svu0GeKiLZYAADzwBpqr2aF62mGS1hrJW1IKXMIY2h1OTGKWxiGWhhOE+8uq+wAAC9AAAAAIiT/HkB+5MBSI8GGGiFTsLkwtgqSzAsTG2gIlvxgZV7/BFYvCu5AK7QiRCl7USZYXMZyufDpIO8EXa5D4DCCYittwIjq/AAAAaCqNPgODr8JiYUNnCLCzGYJoBx5puqWIut3KcmgDrQv6nAxQc8G0L1sQRTXQWjb0w80mqjwlUBQJAaRCV/b9MJhBzTFMQU1FVVX8kCACjgAAAG+S4WugMV2DgkjMRbAJloJ0shFoWM09Xe4FAIAmk1o/+EDkceD9OauNFhT5QCmEUSOV0y6LTEG6LtVNG0CDMVT1TEFNRTMuMTAwVVX/xQUBfgAAAINYAhmBDIJwAhpYWgZ+Q1mLGfluquLHarijVH5tcl1KEhvUDG6b0diJwQQVTcMYgdlg0ZWWmZT0iPSgMjmYhepMQU1FMy4xMDCqqqqqqqqqqqqqq+0EGEwAAADlCPGqggRGQqHGzoJ9RVUocv/7MMTYgMUAK1HdtIAglIWp+bw81ITytL6ihRV3FCd7rUIZu3b1U0CsaER2UjKG+5aiAVIWtfk/YiCGmkxBTUUzLjEwMKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqFsCslG6R2RpFxjCvBzgxSKACDwuJLp0+Y0eTTEFNRTMuMTAwVVVVVf/7EMT1AMSIIU3MbeKokQVr+ZwY3VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//sQxPoAxQgvV81gxuCOhep5rCTdVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+xDE+oDE7DNNzWEm4ISFanmMsNxVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7EMT6AMUcMU3MZwYoegUpuADgBFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//sQxPYAxFgvR8Hh4qhzBWn4nDycVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/+xDE44PDXC8qgD2BIAAANIAAAARVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVQ==",
	close = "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",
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
	if m == "builtin" then return BUILTIN[k] end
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
			local fb = BUILTIN[k]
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

function installImg()
	if type(writefile) ~= "function" then return end
	local g = (type(getgenv) == "function" and getgenv()) or _G
	local mk = rawget(g, "getcustomasset") or rawget(g, "getsynasset")
	if type(mk) ~= "function" then return end
	pcall(function()
		local path = "BackLockXmas.jpg"
		writefile(path, b64decode(table.concat(IMG_B64)))
		local a = mk(path)
		if a ~= nil then IMG_ASSET = a end
	end)
end

introBusy = false
function playIntro()
	if introBusy then return end
	introBusy = true
	main.Visible = false
	outfit.Visible = false
	reopen.Visible = false
	local rs = game:GetService("RunService")
	local layer = Instance.new("Frame")
	layer.Name = "BackLockIntro"
	layer.Size = UDim2.new(1, 0, 1, 0)
	layer.BackgroundColor3 = C.BG
	layer.BackgroundTransparency = 1
	layer.BorderSizePixel = 0
	layer.Active = true
	layer.ZIndex = 200
	layer.Parent = gui

	local function part(parent, w, h, col, z, r)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(0, w, 0, h)
		f.BackgroundColor3 = col
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.ZIndex = z
		f.Parent = parent
		if r then corner(f, r) end
		return f
	end

	local img = nil
	if IMG_ASSET then
		img = Instance.new("ImageLabel")
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.new(0.38, 0, 0.62, 0)
		img.Size = UDim2.new(1.7, 0, 1.7, 0)
		img.Image = IMG_ASSET
		img.ScaleType = Enum.ScaleType.Crop
		img.ImageTransparency = 1
		img.BackgroundTransparency = 1
		img.ZIndex = 201
		img.Parent = layer
	end

	local trees = {}
	for i = 1, 5 do
		local t1 = part(layer, 46, 46, C.FIR, 202, 8)
		local t2 = part(layer, 32, 32, C.FIR, 202, 8)
		local t3 = part(layer, 7, 16, C.BG, 202, 1)
		table.insert(trees, { t1, t2, t3 })
	end

	local stars = {}
	for i = 1, 10 do
		table.insert(stars, part(layer, 2, 2, ACCENT2, 203, 1))
	end

	local flakes = {}
	for i = 1, 20 do
		table.insert(flakes, part(layer, 3, 3, C.SNOW, 204, 1))
	end

	local sled = Instance.new("Frame")
	sled.AnchorPoint = Vector2.new(0.5, 0.5)
	sled.Size = UDim2.new(0, 160, 0, 70)
	sled.BackgroundTransparency = 1
	sled.ZIndex = 206
	sled.Parent = layer
	local sledParts = {}
	local function sp(w, h, col, x, y, r, rot)
		local f = part(sled, w, h, col, 206, r)
		f.Position = UDim2.new(0.5, x, 0.5, y)
		if rot then f.Rotation = rot end
		f.BackgroundTransparency = 1
		table.insert(sledParts, f)
		return f
	end
	sp(64, 3, C.GOLD, 0, 19, 1)
	sp(10, 10, C.GOLD, 32, 13, 5)
	sp(58, 17, ACCENT, -6, 9, 8)
	sp(18, 18, ACCENT, -30, -3, 9)
	sp(22, 24, ACCENT, -6, -6, 8)
	sp(13, 13, Color3.fromRGB(238, 204, 178), -6, -17, 6)
	sp(15, 8, C.SNOW, -6, -12, 4)
	sp(17, 8, ACCENT, -6, -26, 4)
	sp(19, 3, C.SNOW, -6, -22, 1)
	sp(6, 6, C.SNOW, 3, -30, 3)
	sp(18, 12, Color3.fromRGB(150, 96, 58), 44, 2, 5)
	sp(10, 9, Color3.fromRGB(150, 96, 58), 42, -7, 4)
	sp(2, 9, C.GOLD, 39, -14, 1, -28)
	sp(2, 9, C.GOLD, 45, -14, 1, 28)
	sp(4, 4, ACCENT, 48, -5, 2)
	sp(18, 12, Color3.fromRGB(150, 96, 58), 68, 2, 5)
	sp(10, 9, Color3.fromRGB(150, 96, 58), 66, -7, 4)
	sp(2, 9, C.GOLD, 63, -14, 1, -28)
	sp(2, 9, C.GOLD, 69, -14, 1, 28)
	sp(4, 4, ACCENT, 72, -5, 2)
	sp(30, 1, C.GOLD, 20, -2, 0, -12)

	local cap = Instance.new("TextLabel")
	cap.AnchorPoint = Vector2.new(0.5, 0.5)
	cap.Position = UDim2.new(0.5, 0, 0.34, 0)
	cap.Size = UDim2.new(0, 260, 0, 30)
	cap.BackgroundTransparency = 1
	cap.Font = Enum.Font.GothamBold
	cap.TextSize = 19
	cap.Text = "圣诞快乐"
	cap.TextColor3 = ACCENT2
	cap.TextTransparency = 1
	cap.ZIndex = 207
	cap.Parent = layer

	local bar = part(layer, 0, 2, ACCENT2, 207, 1)
	bar.Position = UDim2.new(0.5, 0, 0.5, 74)

	local DUR = 2.6
	local t = 0
	local skip = false
	local conn
	conn = rs.RenderStepped:Connect(function(dt)
		t = t + dt
		local cam = workspace.CurrentCamera
		local W = (cam and cam.ViewportSize.X) or 720
		local H = (cam and cam.ViewportSize.Y) or 1280
		local fi = math.min(t / 0.3, 1)
		local fo = math.min((DUR - t) / 0.45, 1)
		local a = math.max(0, math.min(fi, fo))
		layer.BackgroundTransparency = 1 - a * 0.96
		if img then
			img.ImageTransparency = 1 - a * 0.55
			img.Position = UDim2.new(0.38 + 0.28 * (t / DUR), 0, 0.62 - 0.16 * (t / DUR), 0)
		end
		for i, g in ipairs(trees) do
			local bx = (i - 1) * (W / 4) - 30
			g[1].Position = UDim2.new(0, bx, 0, H * 0.84)
			g[2].Position = UDim2.new(0, bx, 0, H * 0.80)
			g[3].Position = UDim2.new(0, bx, 0, H * 0.88)
			g[1].BackgroundTransparency = 1 - a * 0.85
			g[2].BackgroundTransparency = 1 - a * 0.85
			g[3].BackgroundTransparency = 1 - a * 0.85
		end
		for i, st in ipairs(stars) do
			local sx = ((i * 97) % 100) / 100 * W
			local sy = ((i * 53) % 100) / 100 * H * 0.55
			st.Position = UDim2.new(0, sx, 0, sy)
			st.BackgroundTransparency = 1 - a * (0.4 + 0.4 * math.abs(math.sin(t * 2 + i)))
		end
		for i, f in ipairs(flakes) do
			local fx = ((i * 71) % 100) / 100 * W
			local fy = ((i * 43) % 100) / 100 * H + t * (60 + i * 4)
			fy = fy % H
			f.Position = UDim2.new(0, fx + math.sin(t * 1.4 + i) * 9, 0, fy)
			f.BackgroundTransparency = 1 - a * 0.75
		end
		local prog = math.min(t / DUR, 1)
		sled.Position = UDim2.new(0, -180 + (W + 360) * prog, 0,
			H * 0.80 - H * 0.16 * prog + math.sin(t * 5) * 6)
		sled.Rotation = -4 + math.sin(t * 5) * 2
		for _, f in ipairs(sledParts) do
			f.BackgroundTransparency = 1 - a
		end
		cap.TextTransparency = 1 - a * math.min(t / 0.5, 1)
		bar.Size = UDim2.new(0, 150 * prog, 0, 2)
		bar.BackgroundTransparency = 1 - a
		if t >= DUR or skip then
			conn:Disconnect()
			pcall(function() layer:Destroy() end)
			main.Visible = true
			outfit.Visible = State.OutfitOpen
			introBusy = false
		end
	end)
	layer.InputBegan:Connect(function() skip = true end)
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

GH ={ gMain = 410, gTarget = 140, gTune = 204, gFlags = 408, gDraw = 232, gDrawTeam = 232, gAim = 546, gAimTeam = 262 }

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
	refreshPlayers()
end

if playIntro then
	task.spawn(function()
		pcall(installSfx)
		pcall(installImg)
		playIntro()
	end)
end
