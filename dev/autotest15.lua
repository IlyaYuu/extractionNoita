-- где выход: размещение выходов, подсказки, стрелка у игрока. N - новая игра, M - сейв и моды игрока
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra ~= nil and " | " .. tostring( extra ) or "" ) ) end
local function P() return EX.profile() end
if not TT.hook then TT.hook = true; TT.imp, TT.said = GamePrintImportant, {}
	GamePrintImportant = function( a, b, ... ) TT.said[#TT.said+1] = tostring( a ) .. ": " .. tostring( b ); return TT.imp( a, b, ... ) end
	TT.pr = GamePrint; GamePrint = function( a ) TT.said[#TT.said+1] = tostring( a ); return TT.pr( a ) end
end
local function said( s ) for _, l in ipairs( TT.said ) do if string.find( l, s, 1, true ) then return l end end end
local function exits() local r = {}; for _, s in ipairs( EX.sites() ) do if s.t == "exit" then r[#r+1] = s end end; return r end

add( 120, function( p )
	log( "START " .. EX.state() ); P().report = nil
	for i, z in ipairs( EX.ZONES ) do if not z.arena then
		local x0, y0, x1, y1 = EX.zone_rect( z ); local mid = ( y0 + 160 + y1 - 120 ) / 2
		local bad, near, far, sum, close, high = 0, 1e9, 0, 0, 0, 0
		for k = 1, 300 do
			SetRandomSeed( k * 77 + i, k )
			local st, s = EX.plan_sites( z, EX.RAID, {} )
			if #s ~= 6 or s[1].t ~= "exit" or s[2].t ~= "exit" or s[1].y < y1 - 571 or s[2].y > mid + 1 then bad = bad + 1 end
			for _, q in ipairs( s ) do if q.x < x0 + 329 or q.x > x1 - 329 or q.y < y0 + 159 or q.y > y1 - 119 then bad = bad + 1 end end
			local d = EX.dist( st.x, st.y, s[1].x, s[1].y ); near, far, sum = math.min( near, d ), math.max( far, d ), sum + d
			if EX.dist( s[1].x, s[1].y, s[2].x, s[2].y ) < 700 then close = close + 1 end
			if EX.dist( st.x, st.y, s[2].x, s[2].y ) < 900 then high = high + 1 end
		end
		check( "выходы на местах, зона " .. i, bad == 0 and close == 0 and high == 0, string.format( "плохих %d, слиплись %d, верхний у старта %d; до нижнего %d-%d, в среднем %d", bad, close, high, near, far, sum / 300 ) )
	end end
	local _, s = EX.plan_sites( EX.ZONES[1], setmetatable( { exits = 1, caches = 5 }, { __index = EX.RAID } ), {} ); local n = 0; for _, q in ipairs( s ) do if q.t == "exit" then n = n + 1 end end
	check( "обвал: один выход, внизу", n == 1 and s[1].y > select( 4, EX.zone_rect( EX.ZONES[1] ) ) - 571 )
end )
local function launch( cond ) add( 5, function( p ) P().perks = {}; EX.sync_perks( p ); P().hide = {}; P().conds = { cond }; TT.said = {}; EX.set_gold( p, 500 ); log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end ) end
launch( "" )
add( 270, function( p )
	check( "в вылазке", EX.state() == "raid" ); check( "подсказка на старте", said( "Ближайший выход " ), said( "Ближайший выход " ) )
	local x, y = EntityGetTransform( p ); for _, s in ipairs( exits() ) do log( string.format( "выход dx=%d dy=%d", s.x - x, s.y - y ) ) end
	log( "SHOT start" )
end )
add( 90, function() EX.S( "TIME", 60 ) end ); add( 90, function() log( "SHOT dim" ) end )
add( 90, function( p ) TT.said = {}; EX.S( "TIME", 238 ); local x, y = EntityGetTransform( p ); local s = exits(); TT.keep = {}; for i, q in ipairs( s ) do TT.keep[i] = { q.x, q.y }; q.x, q.y = x - 1000 * i, y + 100 end end )
add( 150, function() check( "предупреждение за минуту", said( "Тревога через 60 секунд: Ближайший выход" ), TT.said[1] ); log( "SHOT warn" ) end )
add( 110, function() log( "SHOT after banner" ) end )
add( 60, function() for i, q in ipairs( exits() ) do q.x, q.y = TT.keep[i][1], TT.keep[i][2] end end )
add( 90, function() TT.said = {}; EX.S( "TIME", 298 ) end )
add( 150, function() check( "тревога с направлением", said( "Тебя заметили" ) and said( "м" ), said( "Тебя заметили" ) ); log( "SHOT alarm" ) end )
-- восемь сторон: сдвигаем выход вокруг игрока и смотрим подсказку
add( 5, function( p )
	local x, y = EntityGetTransform( p ); local l, save = exits(), {}
	for i, s in ipairs( l ) do save[i] = { s.x, s.y }; s.x, s.y = x + 1e5, y end
	local out, ok = {}, true
	for i, w in ipairs( { "справа,", "справа внизу,", "внизу,", "слева внизу,", "слева,", "слева вверху,", "вверху,", "справа вверху," } ) do
		local a = ( i - 1 ) * math.pi / 4; l[1].x, l[1].y = x + math.cos( a ) * 1000, y + math.sin( a ) * 1000
		local t = EX.exit_hint( x, y ); if not string.find( t, "выход " .. w, 1, true ) or not ( string.find( t, "100 м" ) or string.find( t, "99 м" ) ) then ok = false; out[#out+1] = t end
	end
	for i, s in ipairs( l ) do s.x, s.y = save[i][1], save[i][2] end
	check( "все восемь сторон", ok, table.concat( out, "; " ) )
end )
add( 5, function( p ) local s = exits()[1]; TT.pos = { s.x - 60, s.y - 14 } end )
add( 240, function( p ) TT.pos = nil; check( "портал на месте", EX.inside_exit( EntityGetTransform( p ) ) ~= nil ); log( "SHOT portal" ) end )
add( 5, function( p ) EX.extract( p ) end )
add( 270, function() check( "дома", EX.state() == "base" ); EX.clear_report(); EX.S( "PANEL", "" ) end )
launch( "rich" )
add( 270, function( p ) check( "с условием подсказка отдельной строкой", said( "Ближайший выход" ) and EX.cond().name, said( "Ближайший выход" ) ); P().hide = { lv = { lookout = 2 } }; log( "SHOT cond, разведпост " .. EX.hide_level( "lookout" ) ) end )
add( 100, function() log( "SHOT lookout2" ) end )
add( 90, function() log( "DONE" ) end )
function TT_tick()
	local p = EX.player(); if not p then return end
	local d = EntityGetFirstComponentIncludingDisabled( p, "DamageModelComponent" ); if d then ComponentSetValue2( d, "hp", ComponentGetValue2( d, "max_hp" ) ) end
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then TT.wait = 0; TT.step = TT.step + 1; local ok, err = pcall( s[2], p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
