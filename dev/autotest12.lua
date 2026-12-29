TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra and " | " .. tostring( extra ) or "" ) ) end
local B = EX.BASE
local WANT = { stash = B.stash_x, upgrade = B.upgrade_x, bench = B.bench_x, merge = B.merge_x, perks = B.perks_x, shop = B.trader_x, orders = B.orders_x, portal = B.portal_x }
local function props( tag )
	local n, seen, bad = 0, {}, {}
	for _, e in ipairs( EntityGetInRadiusWithTag( B.x, B.y, 400, "ex_base" ) ) do
		if EntityGetRootEntity( e ) == e then
			n = n + 1
			local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" )
			local name = c and ComponentGetValue2( c, "name" ) or EntityHasTag( e, "ex_base_decor" ) and "decor" or "workshop"
			local x, y = EntityGetTransform( e )
			if seen[name] then bad[#bad+1] = "duplicate " .. name end
			seen[name] = true
			if WANT[name] and ( math.abs( x - WANT[name] ) > 1 or math.abs( y - ( B.floor_y - ( name == "portal" and 26 or 0 ) ) ) > 1 ) then bad[#bad+1] = name .. " out of place " .. x .. "," .. y end
			if WANT[name] and not EntityHasTag( e, "ex_base_v2" ) then bad[#bad+1] = "old " .. name end
		end
	end
	for k in pairs( WANT ) do if not seen[k] then bad[#bad+1] = "no " .. k end end
	check( tag .. ": stations", #bad == 0 and n == 10 and seen.decor and seen.workshop, n .. " " .. table.concat( bad, ", " ) )
end
local function room( tag )
	local holes, blocks = 0, 0
	for x = 66, 446, 4 do
		if not RaytracePlatforms( x, B.floor_y - 8, x, B.floor_y + 4 ) then holes = holes + 1 end
		if RaytracePlatforms( x, B.floor_y - 100, x, B.floor_y - 4 ) then blocks = blocks + 1 end
	end
	check( tag .. ": floor and passage", holes == 0 and blocks == 0, "holes " .. holes .. ", obstacles " .. blocks )
	local out = 0
	for a = 0, 350, 10 do if a < 160 or a > 180 then local r = math.rad( a ); if not RaytracePlatforms( 256, 3330, 256 + math.cos( r ) * 330, 3330 + math.sin( r ) * 330 ) then out = out + 1 end end end
	check( tag .. ": walls without holes", out == 0, out )
end
local function shot( n, x ) add( 5, function() TT.x = x end ); add( 110, function() log( "SHOT " .. n ) end ); add( 100, function() end ) end

add( 120, function( p ) log( "START " .. SEG ) end )
if SEG == "O" then
	add( 5, function()
		LoadPixelScene( "mods/extraction/files/old/base.png", "", B.x0, B.y0, "mods/extraction/files/old/base_bg.png", true, false, {}, 50, true )
		for _, e in ipairs( EntityGetInRadiusWithTag( B.x, B.y, 400, "ex_base" ) ) do EntityKill( e ) end
		for _, t in ipairs( { { "bench", 78, 12 }, { "stash", 124, 0 }, { "merge", 170, 0 }, { "upgrade", 214, 12 }, { "perks", 258, 12 }, { "trader", 304, 0 }, { "orders", 350, 0 }, { "portal", 402, 18 } } ) do EntityLoad( "mods/extraction/files/old/" .. t[1] .. ".xml", t[2], B.floor_y - t[3] ) end
		EX.S( "LOOK", "" )
	end )
	add( 200, function() props( "transition" ); room( "transition" ); check( "kind mark", EX.G( "LOOK" ) == "3" ) end )
	shot( "center", 256 )
elseif SEG == "R" then
	add( 5, function( p ) EX.PROFILE_TEST = true; EX.set_gold( p, 500 ); log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end )
	add( 260, function( p ) check( "raiding", EX.state() == "raid" ); check( "no stations nearby", #EntityGetWithTag( "ex_base" ) == 0, #EntityGetWithTag( "ex_base" ) ); EX.extract( p ) end )
	add( 260, function() EX.clear_report(); EX.S( "PANEL", "" ); check( "at base", EX.state() == "base" ) end )
	add( 120, function() props( "after the raid" ); room( "after the raid" ) end )
	shot( "back", 256 )
else
	add( 60, function( p ) props( "new game" ); room( "new game" ); EX.make_item( EX.new_card( "DAMAGE" ), B.x + 30, B.y - 5 ); TT.n = #EX.profile().stash end )
	add( 120, function() EX.sweep_floor(); check( "floor cleanup", #EX.profile().stash == TT.n + 1, #EX.profile().stash - TT.n ); props( "after cleanup" ) end )
	local list = {}
	for k, x in pairs( WANT ) do list[#list+1] = { k, x } end
	table.sort( list, function( a, b ) return a[2] < b[2] end )
	for _, t in ipairs( list ) do shot( t[1], t[2] ) end
end
add( 60, function() log( "DONE" ) end )

function TT_tick()
	local p = EX.player(); if not p then return end
	if TT.x and EX.state() == "base" then local _, y = EntityGetTransform( p ); EntitySetTransform( p, TT.x, y ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]; if not s or TT.wait < s[1] then return end
	TT.wait = 0; TT.step = TT.step + 1
	s[2]( p )
end
