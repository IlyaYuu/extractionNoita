-- Общая часть тестов на любое число игроков. TT_ROLES ("H C D") и TT_PFX подставляет run.sh. Роль R - игрок TT_R, запущенный второй раз (журнал общий).
TT = TT or { step = 1, wait = 0 }
local fh = io.open( "seg.txt" ); ROLE = string.match( fh:read( "*a" ), "%a+" ); fh:close()
local DIR = ROLE == "R" and TT_R or ROLE
MATES = {}
for r in string.gmatch( TT_ROLES, "%a" ) do if r ~= DIR then MATES[#MATES+1] = r end end
function log_of( r ) local h = io.open( "../t" .. TT_PFX .. r .. "/ex_test.log" ); if not h then return "" end; local s = h:read( "*a" ); h:close(); return s end
function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra ~= nil and " | " .. tostring( extra ) or "" ) ) end
local steps = {}
function add( w, f ) steps[#steps+1] = { w = w, f = f } end
function on( rs, w, f ) add( w, function( p ) if string.find( rs, ROLE, 1, true ) then return f( p ) end end ) end
function sync( name, limit ) steps[#steps+1] = { sync = name, limit = limit or 1800 } end
-- ждать условия не дольше limit кадров
function until_( name, limit, f ) steps[#steps+1] = { cond = f, limit = limit, name = name } end
function say( k, v ) log( "SAY " .. k .. "=" .. tostring( v ) ) end
function heard( k, r ) local v; for x in string.gmatch( log_of( r or MATES[1] ), "SAY " .. k .. "=([^\n]*)" ) do v = x end; return v end
function shot( n ) log( "SHOT " .. n ) end
function finish() sync( "end", 3600 ); add( 60, function() log( "DONE" ) end ) end
function peers() return EntityGetWithTag( "ew_client" ) or {} end
function pos( e ) local x, y = EntityGetTransform( e ); return x and string.format( "%d,%d", x, y ) or "nil" end
function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
function sites_key() local r = {}; for _, s in ipairs( EX.sites() ) do if s.t ~= "grave" then r[#r+1] = s.t .. s.x .. "," .. s.y end end; return table.concat( r, " " ) end
function cards( x, y, r ) local n = 0; for _, e in ipairs( EntityGetInRadiusWithTag( x, y, r or 160, "card_action" ) or {} ) do if EntityGetRootEntity( e ) == e then n = n + 1 end end; return n end
function money( p ) local q = EX.profile(); return "кошелёк " .. ( p and EX.get_gold( p ) or "?" ) .. ", база " .. q.gold .. ", в вылазке " .. tostring( q.in_raid ) end
function setup( gold, unlocked ) add( 400, function( p ) log( "START " .. ROLE .. " " .. EX.state() ); local q = EX.profile(); q.unlocked = unlocked or 3; q.stash = {}; q.depth, q.depth_max = 0, 0; EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, gold or 1000 ); q.conds = {}; for i = 1, #EX.ZONES do q.conds[i] = "" end end ); sync( "loaded", 3600 ) end
function TT_tick()
	local p = EX.player(); if TT.god and p then local d = EntityGetFirstComponentIncludingDisabled( p, "DamageModelComponent" ); if d then ComponentSetValue2( d, "hp", ComponentGetValue2( d, "max_hp" ) ) end end
	if TT.pos and p then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	if TT.each then TT.each( p ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]; if not s then return end
	local function nxt() TT.wait = 0; TT.step = TT.step + 1 end
	if s.sync then
		if TT.wait == 1 then log( "AT " .. s.sync ) end
		if TT.wait % 5 ~= 0 then return end
		local miss
		for _, r in ipairs( MATES ) do if not string.find( log_of( r ), "AT " .. s.sync .. "\n", 1, true ) then miss = r end end
		if not miss then nxt() elseif TT.wait > s.limit then log( "FAIL " .. miss .. " не дошёл до " .. s.sync ); nxt() end
	elseif s.cond then
		local ok = s.cond( p )
		if ok then log( "дождались за " .. TT.wait .. " кадров: " .. s.name ); nxt() elseif TT.wait > s.limit then log( "FAIL не дождались: " .. s.name ); nxt() end
	elseif TT.wait >= s.w then nxt(); local ok, err = pcall( s.f, p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
-- рельеф: лучи вокруг точки; роем комнату у себя и сверяем с напарником
function terrain( cx, cy ) local r = {}; for i = 0, 23 do local a = i * math.pi / 12; local h, x, y = RaytraceSurfaces( cx, cy, cx + math.cos( a ) * 240, cy + math.sin( a ) * 240 ); r[#r+1] = h and math.floor( EX.dist( cx, cy, x, y ) ) or 240 end; return table.concat( r, "." ) end
function same_terrain( a, b ) local n, k = 0, 0; local B = {}; for v in string.gmatch( b or "", "%d+" ) do B[#B+1] = tonumber( v ) end; for v in string.gmatch( a or "", "%d+" ) do k = k + 1; if B[k] and math.abs( B[k] - tonumber( v ) ) <= 6 then n = n + 1 end end; return n, k end
-- who роет комнату в dy от старта, потом все сверяют; soft - только запомнить лучший результат в TT.dug: сеть передаёт такую яму не всегда
function dig_test( who, dy, tag, soft )
	sync( "dig" .. tag )
	add( 5, function() TT.sp = EX.net.plan.start; TT.pos = { TT.sp.x + ( ROLE == who and 0 or 30 ), TT.sp.y + dy - 14 } end )
	add( 300, function() TT.dig0 = terrain( TT.sp.x, TT.sp.y + dy - 40 ); say( "pre" .. tag, TT.dig0 ) end )
	sync( "pre" .. tag )
	add( 5, function() local n, k = same_terrain( heard( "pre" .. tag ), TT.dig0 ); check( "рельеф до копки один " .. tag, n >= k * 0.8, n .. "/" .. k ); shot( "pre" .. tag ) end )
	on( who, 30, function() LoadPixelScene( "mods/extraction/files/room.png", "", TT.sp.x - 260, TT.sp.y + dy - 80, "", true, false, {}, 50, true ) end )
	add( 300, function() local t = terrain( TT.sp.x, TT.sp.y + dy - 40 ); TT.dig1 = t; say( "dig" .. tag, t ); shot( "dig" .. tag ) end )
	sync( "dug" .. tag )
	add( 5, function() local n, k = same_terrain( heard( "dig" .. tag ), TT.dig1 ); TT.dug = math.max( TT.dug or 0, n / k ); ( soft and function( s, _, extra ) log( s .. " | " .. extra ) end or check )( "вырытое видно обоим " .. tag, n >= k * 0.8, n .. "/" .. k .. ( ROLE == who and ", своё до и после " .. same_terrain( TT.dig0, TT.dig1 ) or "" ) ) end )
end
