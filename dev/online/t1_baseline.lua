TT.god = true
local function base_info( t ) local n = {}; for _, e in ipairs( EntityGetWithTag( "ex_base" ) or {} ) do local f = string.match( EntityGetFilename( e ), "([%w_]+)%.xml" ) or "?"; n[f] = ( n[f] or 0 ) + 1 end
	local r = {}; for k, v in pairs( n ) do if v > 1 then r[#r+1] = k .. "x" .. v end end; log( t .. " prop duplicates: " .. ( #r > 0 and table.concat( r, " " ) or "no" ) ) end
add( 400, function( p ) log( "START " .. ROLE .. " " .. EX.state() .. " I " .. pos( p ) .. " seed " .. StatsGetValue( "world_seed" ) ) end )
sync( "loaded", 3600 )
add( 200, function( p ) EX.profile().report = nil; EX.S( "PANEL", "" ); check( "I see partner at base", #peers() == 1, #peers() ); if peers()[1] then log( "partner " .. pos( peers()[1] ) ) end; base_info( "base" ); shot( "base" ) end )
sync( "go" )
on( "H", 30, function( p ) EX.set_gold( p, 500 ); log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end )
add( 400, function( p ) log( "after host start: " .. EX.state() .. " I " .. pos( p ) .. " partner " .. ( peers()[1] and pos( peers()[1] ) or "no" ) ); base_info( "after start" ); shot( "host raid" )
	if ROLE == "H" then say( "sites", EX.G( "SITES" ) ) end end )
sync( "c launch" )
on( "C", 30, function( p ) EX.set_gold( p, 500 ); log( "launch " .. tostring( EX.launch( p, 1 ) ) ) end )
add( 400, function( p ) log( "after client start: " .. EX.state() .. " I " .. pos( p ) .. " partner " .. ( peers()[1] and pos( peers()[1] ) or "no" ) ); shot( "both raid" )
	if ROLE == "C" then check( "identical raid points", EX.G( "SITES" ) == heard( "sites" ) ) end
	if ROLE == "H" then say( "xy", string.format( "%d,%d", EntityGetTransform( p ) ) ) end end )
sync( "meet" )
on( "C", 60, function( p ) local x, y = string.match( heard( "xy" ) or "", "(-?%d+),(-?%d+)" ); if x then EntityApplyTransform( p, tonumber( x ) + 40, tonumber( y ) - 10 ) end end )
add( 300, function( p ) local x, y = string.match( ( ROLE == "H" and string.format( "%d,%d", EntityGetTransform( p ) ) or heard( "xy" ) ) or "0,0", "(-?%d+),(-?%d+)" ); TT.t = terrain( tonumber( x ), tonumber( y ) - 10 ); say( "terrain", TT.t ); log( "enemies nearby " .. #( EntityGetInRadiusWithTag( tonumber( x ), tonumber( y ), 400, "enemy" ) or {} ) ); shot( "together" ) end )
sync( "cmp" )
add( 5, function() local n, k = same_terrain( TT.t, heard( "terrain" ) ); check( "terrain around matches", n >= k * 0.8, n .. "/" .. k ) end )
on( "C", 60, function( p ) TT.god = false; log( "client dies" ); EntityInflictDamage( p, 1000, "DAMAGE_CURSE", "test", "NONE", 0, 0, GameGetWorldStateEntity() ) end )
add( 400, function( p ) log( "after client death: " .. EX.state() .. " I " .. ( p and pos( p ) or "no player" ) .. " hp " .. tostring( p and EX.max_hp() ) .. " in raid " .. tostring( EX.profile().in_raid ) .. " of wands " .. ( p and #EX.carried( p ).wands or "-" ) ); shot( "client dead" ) end )
finish()
