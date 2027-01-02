TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra ~= nil and " | " .. tostring( extra ) or "" ) ) end
local function P() return EX.profile() end
local function comp( e, c ) return EntityGetFirstComponentIncludingDisabled( e, c ) end
local HELD = ( { A = -1, B = 12, C = 150 } )[SEG] or -1

if not TT.hook then
	TT.hook = true
	local hit, down = UI.hit, InputIsMouseButtonDown
	UI.hit = function( key, ... ) local l, r, hov = hit( key, ... ); if TT.click == key then TT.click = nil; TT.held = GameGetFrameNum() + HELD; return true, false, true end return l, r, hov end
	InputIsMouseButtonDown = function( b ) return b == 1 and TT.held ~= nil and GameGetFrameNum() <= TT.held or down( b ) end
end
local function st( p )
	local c, d = comp( p, "ControlsComponent" ), comp( p, "DamageModelComponent" )
	local al = EntityGetComponentIncludingDisabled( p, "AudioListenerComponent" ) or {}
	local cx, cy = GameGetCameraPos(); local x, y = EntityGetTransform( p )
	return string.format( "%s e=%d n=%d ctl=%s lock=%s water=%s air=%.1f hp=%.1f al=%d cam=%d,%d pos=%d,%d", EX.state(), p, #EntityGetWithTag( "player_unit" ), tostring( ComponentGetValue2( c, "enabled" ) ), EX.G( "LOCK" ), tostring( ComponentGetValue2( d, "mAirAreWeInWater" ) ), ComponentGetValue2( d, "air_in_lungs" ), ComponentGetValue2( d, "hp" ), #al, cx, cy, x, y )
end
local function works( p ) return ComponentGetValue2( comp( p, "ControlsComponent" ), "enabled" ) end

add( 120, function( p ) log( "START " .. st( p ) ); P().report = nil; P().unlocked, P().conds = 5, { "" }; EX.EVENT_CHANCE, EX.KEYS.site_chance, EX.COND_CHANCE = 0, 0, 0; EX.set_gold( p, 5000 ); P().hp = 3; EX.sync_perks( p ); TT.watch = #SEG == 1 and SEG ~= "X" end )
if not TT.loads then
	TT.loads = {}
	local load = EntityLoad
	EntityLoad = function( f, x, y, ... ) local e = load( f, x, y, ... ); TT.loads[#TT.loads+1] = { f = f, x = x, y = y, e = e }; return e end
end
local function foes( from ) local r, z = {}, EX.zone(); for i = from + 1, #TT.loads do for _, f in ipairs( z.enemies ) do if f == TT.loads[i].f then r[#r+1] = TT.loads[i]; break end end end return r end
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local function hazards( x, y, r ) local n = 0; for _, e in ipairs( EntityGetInRadius( x, y, r ) ) do if EntityGetRootEntity( e ) == e and ( EntityHasTag( e, "enemy" ) or comp( e, "ExplodeOnDamageComponent" ) ) then n = n + 1 end end return n end

if string.sub( SEG, 1, 1 ) == "S" then
	local zone, N = tonumber( string.sub( SEG, 2 ) ), 9
	TT.sum = TT.sum or { hurt = 0, near = 0, worst = 0 }
	for i = 1, N do
		add( 5, function( p ) EX.launch( p, zone ); EX.S( "PANEL", "" ); TT.seen = nil; TT.at = nil end )
		add( 20, function( p ) if EX.state() ~= "raid" then TT.step = TT.step - 1; TT.wait = 19; return end TT.hurt = 0; TT.at = GameGetFrameNum() end )
		add( 15, function( p ) TT.near = hazards( EX.N( "TX" ), EX.N( "TY" ), 250 ) end )
		add( 270, function( p ) local s = TT.sum; if TT.hurt > 0 then s.hurt = s.hurt + 1 end; s.near = s.near + TT.near; s.worst = math.max( s.worst, TT.hurt ); log( string.format( "start %d: dangers near %d, damage in 5 s %.0f", i, TT.near, TT.hurt * 25 ) ); TT.at = nil end )
	end
	add( 1, function() check( "nothing dangerous at the landing point, zone " .. zone, TT.sum.near <= 2, TT.sum.near .. " in " .. N .. " landings" ); check( "no damage in the first 5 seconds", TT.sum.hurt == 0, TT.sum.hurt .. " of " .. N .. ", worst " .. math.floor( TT.sum.worst * 25 ) ); log( "DONE" ) end )
elseif string.sub( SEG, 1, 1 ) == "W" then
	local zone = tonumber( string.sub( SEG, 2 ) )
	add( 5, function( p ) EX.launch( p, zone ); EX.S( "PANEL", "" ) end )
	add( 200, function( p ) TT.list = EX.sites(); TT.i, TT.asked, TT.got, TT.min = 0, 0, 0, 1e9 end )
	add( 1, function( p ) TT.i = TT.i + 1; local s = TT.list[TT.i]; TT.pos = s and { s.x, s.y - 14 }; if not s then TT.step = TT.step + 2 end end )
	add( 120, function() local s = TT.list[TT.i]; for _, e in ipairs( EntityGetInRadiusWithTag( s.x, s.y, 700, "enemy" ) ) do EntityKill( e ) end end )
	add( 3, function( p ) local x, y = EntityGetTransform( p ); SetRandomSeed( x, y ); for _ = 1, 3 do local n = #TT.loads; TT.asked = TT.asked + 4; TT.got = TT.got + EX.spawn_wave( EX.zone(), x, y, 4 ); for _, l in ipairs( foes( n ) ) do TT.min = math.min( TT.min, EX.dist( l.x, l.y, x, y ) ) end end; TT.step = TT.step - 3 end )
	add( 1, function() check( "waves appear off screen", TT.min >= 214, math.floor( TT.min ) ); check( "waves still come", TT.got >= TT.asked * 0.7, TT.got .. " of " .. TT.asked ) end )
	add( 1, function( p ) local s = site( "exit" ); TT.pos = { s.x - 20, s.y - 14 } end )
	add( 90, function( p ) local s = site( "exit" ); for _, e in ipairs( EntityGetInRadiusWithTag( s.x, s.y, 700, "enemy" ) ) do EntityKill( e ) end; EX.S( "PROGRESS", 0 ); EX.S( "TIME", EX.raid_cfg().danger_after - 10 ); TT.n = #TT.loads end )
	add( 60 * 21, function( p ) local n, z = #foes( TT.n ), EX.zone(); check( "alarm adds nothing during extraction", EX.N( "WAVES" ) == 1 and n > 0 and n <= 4 * z.wave, n .. " enemies, alarm waves " .. EX.N( "WAVES" ) .. ", progress " .. EX.N( "PROGRESS" ) ); log( "DONE" ) end )
elseif SEG == "X" then
	add( 5, function( p ) P().unlocked = 6; EX.launch( p, 6 ); EX.S( "PANEL", "" ) end )
	add( 200, function( p ) local s = site( "boss" ); TT.pos = { s.x - 150, s.y + 180 } end )
	add( 150, function( p ) check( "boss appeared", site( "boss" ).done ); check( "alarm works while the boss lives", not EX.boss_beaten() ); for _, e in ipairs( EntityGetWithTag( "enemy" ) ) do EntityKill( e ) end; EX.S( "BOSS", "dead" ) end )
	add( 120, function( p ) check( "boss counted", EX.G( "BOSS" ) == "won", EX.G( "BOSS" ) ); local s = site( "exit" ); TT.pos = { s.x - 20, s.y - 14 }; EX.S( "TIME", EX.raid_cfg().hunter_after - 5 ); TT.n = #TT.loads; log( "SHOT calm" ) end )
	add( 60 * 22, function( p ) local h = 0; for i = TT.n + 1, #TT.loads do if TT.loads[i].f == EX.HUNTER then h = h + 1 end end; check( "no enemies after the boss", #foes( TT.n ) == 0 and h == 0, #foes( TT.n ) .. " and hunters " .. h ) end )
	add( 60 * 6, function() check( "extraction still works", EX.state() == "base", EX.state() .. " " .. EX.N( "PROGRESS" ) ); log( "DONE" ) end )
else
	add( 20, function() EX.S( "PANEL", "portal" ) end )
	add( 30, function( p ) TT.mortal = true; ComponentSetValue2( comp( p, "DamageModelComponent" ), "hp", 1 ); TT.click = "launch" end )
	add( 400, function( p ) check( "controls work after the trip", EX.state() == "raid" and works( p ), st( p ) ) end )
	add( 1, function( p ) local d = comp( p, "DamageModelComponent" ); check( "raid starts with full health", math.abs( ComponentGetValue2( d, "hp" ) - EX.max_hp() ) < 0.01 and math.abs( ComponentGetValue2( d, "max_hp" ) - EX.max_hp() ) < 0.01, ComponentGetValue2( d, "hp" ) .. " of " .. EX.max_hp() ); TT.mortal = nil end )
	add( 5, function( p ) EX.S( "PROGRESS", 20 ); EX.S( "VAULT", "open" ); check( "descent", EX.descend( p ) ) end )
	add( 400, function( p ) check( "controls work after the descent", EX.state() == "raid" and works( p ), st( p ) ) end )
	add( 5, function( p ) EX.extract( p ) end )
	add( 300, function( p ) EX.clear_report(); EX.S( "PANEL", "" ) end )
	add( 60, function( p ) check( "controls work at the base", EX.state() == "base" and works( p ), st( p ) ); log( "DONE" ) end )
end

function TT_tick()
	local p = EX.player(); if not p then return end
	local s = st( p ):gsub( " cam=.*", "" ):gsub( "air=%S+", "" )
	if TT.watch and s ~= TT.last then TT.last = s; log( "  " .. st( p ) ) end
	local d = comp( p, "DamageModelComponent" )
	if TT.at and d then
		if TT.seen then TT.hurt = TT.hurt + math.max( 0, 1000 - ComponentGetValue2( d, "hp" ) ) end
		TT.seen = true; ComponentSetValue2( d, "max_hp", 1000 ); ComponentSetValue2( d, "hp", 1000 )
	elseif d and not TT.mortal then ComponentSetValue2( d, "hp", ComponentGetValue2( d, "max_hp" ) ) end
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local q = steps[TT.step]
	if q and TT.wait >= q[1] then TT.wait = 0; TT.step = TT.step + 1; local ok, err = pcall( q[2], p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
