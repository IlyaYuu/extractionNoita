-- Глубина и «ведущий»: надбавка здоровья врагов ставится один раз и переживает смену ведущего; страж после смены ведущего засчитывается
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
add( 1, function() TT.gave = 0; local old = EX.drop_strong; EX.drop_strong = function( l, x, y ) local v = site( "vault" ); if l == EX.zone().vault_lvl and EX.dist( x, y, v.x, v.y ) < 120 then TT.gave = TT.gave + 1 end; return old( l, x, y ) end end )
on( "C", 5, function() local s = site( "vault" ); TT.pos = { s.x - 60, s.y - 14 } end )
add( 240, function() if ROLE == "C" then local g = guard(); check( "страж виден клиенту", g ~= nil and not EX.net_own( g ), tostring( g ) ) end end )
on( "H", 5, function() local v = site( "vault" ); local far; for _, s in ipairs( EX.sites() ) do if not far or EX.dist( s.x, s.y, v.x, v.y ) > EX.dist( far.x, far.y, v.x, v.y ) then far = s end end; log( "ухожу на " .. math.floor( EX.dist( far.x, far.y, v.x, v.y ) ) ); TT.pos = { far.x, far.y - 14 } end )
add( 420, function() if ROLE == "C" then local g = guard(); check( "страж перешёл к клиенту", g ~= nil and EX.net_own( g ) ); check( "здоровье стража прежнее", math.abs( hp( g ) - tonumber( heard( "ghp" ) ) ) < 0.1, hp( g ) .. " и " .. heard( "ghp" ) )
	local n, bad = 0, 0; for id, v in string.gmatch( heard( "foes" ) or "", "(%d+)=([%d%.]+)" ) do local t = foes()[id]; if t then n = n + 1; if math.abs( t.hp - tonumber( v ) ) > 0.05 then bad = bad + 1; log( "  " .. t.f .. " было " .. v .. " стало " .. t.hp .. " мой " .. tostring( t.own ) ) end end end
	check( "надбавка врагов не удвоилась", bad == 0, "сверено " .. n .. ", не сошлось " .. bad ); shot( "guard" ) end end )
on( "C", 30, function( p ) local g = guard(); if g then EntityInflictDamage( g, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ) end end )
add( 300, function() if ROLE == "C" then check( "хранилище открылось", EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ) else check( "хосту издалека засчитан страж", EX.G( "VAULT" ) == "dead" or EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ) end end )
on( "H", 5, function() local s = site( "vault" ); TT.pos = { s.x - 60, s.y - 14 } end )
add( 300, function() if ROLE == "H" then check( "и открылось у хоста без второй награды", EX.G( "VAULT" ) == "open" ) end
	local n, s = 0, site( "vault" ); for _, e in ipairs( EntityGetInRadiusWithTag( s.x, s.y, 200, "card_action" ) or {} ) do if EntityGetRootEntity( e ) == e then n = n + 1 end end; say( "vc", TT.gave ); log( "заклинаний вокруг " .. n ); shot( "vault" ) end )
sync( "vc" )
add( 5, function() check( "награда выдана ровно один раз на двоих", TT.gave + tonumber( heard( "vc" ) or 9 ) == 1, TT.gave .. " и " .. tostring( heard( "vc" ) ) ) end )
finish()
