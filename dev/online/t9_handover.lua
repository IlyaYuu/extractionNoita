-- Как быстро страж переходит к напарнику, когда ведущий уходит далеко
TT.god = true
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local function guard() return ( EntityGetWithTag( "ex_guard" ) or {} )[1] end
local function hp( e ) local d = e and EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ); return d and ComponentGetValue2( d, "max_hp" ) or -1 end
local function gid( e ) for _, v in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do if ComponentGetValue2( v, "name" ) == "ew_gid_lid" then return ComponentGetValue2( v, "value_string" ) end end end
local function foes() local r = {}; for _, e in ipairs( EntityGetWithTag( "enemy" ) or {} ) do local g = gid( e ); if g and not EntityHasTag( e, "ex_guard" ) then r[g] = { e = e, hp = hp( e ), f = EntityGetFilename( e ), own = EX.net_own( e ) } end end; return r end
add( 400, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 5000 ); local q = EX.profile(); q.unlocked = #EX.ZONES; q.depth, q.depth_max = 3, 3; q.conds = {}; for i = 1, #EX.ZONES do q.conds[i] = "" end end )
sync( "loaded", 3600 )
on( "H", 90, function( p ) EX.launch( p, 1 ) end )
add( 60, function() if ROLE == "C" then EX.net_answer( true ) end end )
add( 420, function() check( "глубина 3 у обоих", EX.state() == "raid" and EX.depth() == 3, EX.depth() ) end )
sync( "in" )
-- хост у стража один, потом приходит клиент, а хост уходит далеко: страж переходит к клиенту
on( "H", 5, function() local s = site( "vault" ); TT.pos = { s.x - 60, s.y - 14 } end )
add( 330, function() if ROLE == "H" then local g = guard(); check( "страж есть", g ~= nil ); say( "ghp", hp( g ) ); say( "mult", 1 + EX.depth() * EX.DEPTH.enemy_hp ); local n, bad = 0, {}; for id, t in pairs( foes() ) do n = n + 1 end; log( "врагов " .. n ); local l = {}; for id, t in pairs( foes() ) do l[#l+1] = id .. "=" .. string.format( "%.3f", t.hp ) end; say( "foes", table.concat( l, ";" ) ) end end )
sync( "guard" )
on( "C", 5, function() local s = site( "vault" ); TT.pos = { s.x - 60, s.y - 14 } end )
add( 240, function() if ROLE == "C" then local g = guard(); check( "страж виден клиенту", g ~= nil and not EX.net_own( g ), tostring( g ) ) end end )
local function state() local r = {}; for _, e in ipairs( EntityGetWithTag( "ex_guard" ) or {} ) do r[#r+1] = e .. ( EX.net_own( e ) and " мой " or " чужой " ) .. tostring( gid( e ) ):sub( 1, 5 ) .. " @" .. pos( e ) end; return #r == 0 and "нет" or table.concat( r, " | " ) end
on( "H", 5, function() local v = site( "vault" ); local far; for _, s in ipairs( EX.sites() ) do if not far or EX.dist( s.x, s.y, v.x, v.y ) > EX.dist( far.x, far.y, v.x, v.y ) then far = s end end; log( "ухожу на " .. math.floor( EX.dist( far.x, far.y, v.x, v.y ) ) ); TT.pos = { far.x, far.y - 14 } end )
for i = 1, 16 do add( 60, function( p ) log( i .. " с: " .. state() .. " я " .. pos( p ) ) end ) end
finish()
