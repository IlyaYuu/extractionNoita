-- проверка: при открытом меню игрок не стреляет и не ходит; скорость отрисовки. Нажатия мыши шлёт post.ps1. M - сейв и моды игрока, N - без модов
TT = TT or { n = 0, shots = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local raw_draw, spent, frames = EX.draw, 0, 0
function EX.draw() local t = os.clock(); raw_draw(); spent = spent + os.clock() - t; frames = frames + 1 end
local PH = { { "база без меню", "" }, { "меню", "shop" }, { "меню2", "stash" }, { "журнал", "journal" }, { "меню закрыто", "" } }
-- ÐºÐ»Ð°Ð²Ð¸ÑÐ° D Ð·Ð°Ð¶Ð¸Ð¼Ð°ÐµÑÑÑ Ð½Ð°Ð´Ð¾Ð»Ð³Ð¾: ÑÐ´Ð²Ð¸Ð³ Ð²Ð¸Ð´ÐµÐ½ ÑÑÐ°Ð·Ñ
local function stat( p )
	local c = EntityGetFirstComponentIncludingDisabled( p, "ControlsComponent" )
	return c, ComponentGetValue2( c, "enabled" ), ComponentGetValue2( c, "mButtonDownFire" )
end
local cur, prev_cast, on, fire, downs, x0 = 0, {}, 0, 0, 0, 0
function TT_tick()
	local p = EX.player(); if not p then return end
	TT.n = TT.n + 1
	if TT.n < 100 then return end
	local k = TT.n - 100
	local _, en, fi = stat( p )
	if en then on = on + 1 end; if fi then fire = fire + 1 end; if InputIsMouseButtonJustDown( 1 ) then downs = downs + 1 end
	for _, w in ipairs( EX.carried( p ).wands ) do
		local ab = EntityGetFirstComponentIncludingDisabled( w, "AbilityComponent" )
		local f = ComponentGetValue2( ab, "mCastDelayStartFrame" )
		if prev_cast[w] and prev_cast[w] ~= f then TT.shots = TT.shots + 1 end
		prev_cast[w] = f
	end
	if k % 200 == 0 then
		if cur > 0 then log( string.format( "ФАЗА %s: нажатий %d, выстрелов %d, кадров с управлением %d, с огнём %d, сдвиг %.0f, отрисовка %.2f мс", PH[cur][1], downs, TT.shots, on, fire, EntityGetTransform( p ) - x0, spent / frames * 1000 ) ) end
		cur = cur + 1
		TT.shots, on, fire, downs, spent, frames = 0, 0, 0, 0, 0, 0
		x0 = EntityGetTransform( p )
		if not PH[cur] then if not TT.done then TT.done = true; log( "DONE" ) end; cur = 0; TT.n = -1e9; return end
		EX.S( "PANEL", PH[cur][2] )
		if cur == 1 then log( "READY" ) end
	end
end

-- K: настоящие клавиши и удержание мыши при закрытии окна
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
if SEG == "K" then
	local prev, shots = nil, 0
	function TT_tick()
		local p = EX.player(); if not p then return end
		TT.n = TT.n + 1
		if TT.n == 100 then log( "READY" ) end
		if TT.n < 100 then return end
		local w = EX.carried( p ).wands[1]
		local ab = EntityGetFirstComponentIncludingDisabled( w, "AbilityComponent" )
		local f = ComponentGetValue2( ab, "mCastDelayStartFrame" )
		if prev and prev.f ~= f then shots = shots + 1 end
		local _, en = stat( p )
		local s = string.format( "окно=%s управление=%s мышь=%s E=%s выстрелов=%d", EX.G( "PANEL" ), tostring( en ), tostring( InputIsMouseButtonDown( 1 ) ), tostring( InputIsKeyDown( 8 ) ), shots )
		if not prev or prev.s ~= s then log( s ) end
		prev = { f = f, s = s }
		if TT.n == 700 then log( "DONE" ) end
	end
end
