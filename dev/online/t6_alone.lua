TT_ALONE = true
-- Сколько врагов и вещей на одном и том же зерне мира. Сравнить: SOLO=1 ROLES=H ADD="" (один Extraction) и обычный запуск вдвоём
TT.god = true
local sws = SetWorldSeed; SetWorldSeed = function() sws( 777333 ) end
SetRandomSeed_ = SetRandomSeed
local function hist( tag ) local r, n = {}, 0; local x, y = TT.pos[1], TT.pos[2]
	for _, e in ipairs( EntityGetInRadiusWithTag( x, y, 600, tag ) or {} ) do if EntityGetRootEntity( e ) == e then local f = string.match( EntityGetFilename( e ), "([%w_]+)%.xml" ) or "?"; r[f] = ( r[f] or 0 ) + 1; n = n + 1 end end
	local l = {}; for f, k in pairs( r ) do l[#l+1] = f .. "=" .. k end; table.sort( l ); return n .. ": " .. table.concat( l, " " ) end
add( 400, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 5000 ); local q = EX.profile(); q.conds = { "", "", "", "", "", "" }; q.unlocked = 5 end )
if EX.net and not TT_ALONE then sync( "loaded", 3600 ) end
on( "H", 90, function( p ) EX.launch( p, 1 ) end )
add( 60, function() if ROLE == "C" then EX.net_answer( true ) end end )
add( 400, function() log( EX.state() .. " seed " .. StatsGetValue( "world_seed" ) ); TT.pos = { -13800, 2900 } end )
for i = 1, 4 do add( 150, function() log( "враги " .. hist( "enemy" ) ); log( "заклинания " .. hist( "card_action" ) ); if i == 1 then shot( "at" ) end end ) end
if EX.net and not TT_ALONE then finish() else add( 30, function() log( "DONE" ) end ) end
