-- События вылазки вдвоём: запертый тайник, раненый, метеорит, отказ идти, вход в идущую вылазку, босс
TT.god = true
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local function go( s, dx ) TT.pos = { s.x + ( dx or 0 ), s.y - 14 } end
local function cards( x, y, r ) local n = 0; for _, e in ipairs( EntityGetInRadiusWithTag( x, y, r or 160, "card_action" ) or {} ) do if EntityGetRootEntity( e ) == e then n = n + 1 end end; return n end
local function prop( name ) for _, e in ipairs( EntityGetWithTag( "ex_raid_prop" ) or {} ) do local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" ); if c and ComponentGetValue2( c, "name" ) == name then return e end end end
add( 400, function( p ) EX.profile().unlocked = 5; EX.profile().report = nil; EX.S( "PANEL", "" ); EX.set_gold( p, 5000 )
	local pl = EX.plan_extras; EX.plan_extras = function( i, d ) local r = pl( i, d ); if TT.force and not EX.ZONES[i].arena then r = {}; for _, t in ipairs( TT.force ) do r[#r+1] = { t, 500, 500 }; if t == "meteor" then EX.S( "METEOR_AT", 25 ) end end end; return r end end )
sync( "loaded", 3600 )
-- отказ, потом вход вдогонку
on( "H", 60, function( p ) TT.force = { "locked", "wounded", "meteor" }; EX.profile().conds = { "", "", "", "", "" }; EX.launch( p, 1 ) end )
add( 60, function() if ROLE == "C" then EX.net_answer( false ) end end )
add( 420, function() if ROLE == "H" then check( "хост ушёл один", EX.state() == "raid" ) else check( "отказавшийся на базе", EX.state() == "base", EX.state() ); check( "мир у него тот же", EX.net.world == 1 ) end; shot( "alone" ) end )
on( "C", 30, function( p ) check( "можно догнать", EX.net_can_join() == true ); local ok, e = EX.launch( p, 1 ); log( "догоняю " .. tostring( ok ) .. " " .. tostring( e ) ) end )
add( 300, function() check( "оба в вылазке", EX.state() == "raid", EX.state() .. " время " .. EX.N( "TIME" ) ); EX.S( "KEYS", 1 ) end )
sync( "in" )
add( 5, function() go( site( "locked" ) ) end )
add( 240, function() check( "запертый тайник стоит", prop( "locked" ) ~= nil ); shot( "locked" ) end )
sync( "lock" )
-- считаем сами выдачи сильных заклинаний тайника, а не карты вокруг: рядом может упасть заклинание с врага
add( 1, function() TT.gave = 0; local old = EX.drop_strong; EX.drop_strong = function( l, x, y ) if l == EX.zone().cache_lvl + 1 and not EX.net_mute then TT.gave = TT.gave + 1 end; return old( l, x, y ) end end )
add( 5, function() local e = prop( "locked" ); if e then EX.S( "USE", "locked:" .. e ) end end ) -- нажали одновременно
add( 120, function() local s = site( "locked" ); TT.n = cards( s.x, s.y ); say( "lk", TT.gave ); log( "карт вокруг " .. TT.n ); say( "keys", EX.N( "KEYS" ) ); check( "тайник убран", prop( "locked" ) == nil ); shot( "opened" ) end )
sync( "lk" )
add( 5, function() check( "содержимое выдано один раз на двоих", TT.gave + tonumber( heard( "lk" ) or 99 ) == EX.KEYS.strong, TT.gave .. " и " .. tostring( heard( "lk" ) ) .. ", нужно " .. EX.KEYS.strong ); check( "потрачен один ключ на двоих", EX.N( "KEYS" ) + tonumber( heard( "keys" ) or 9 ) == 1, EX.N( "KEYS" ) .. " и " .. tostring( heard( "keys" ) ) ) end )
add( 5, function() go( site( "wounded" ) ) end )
add( 240, function() TT.w = prop( "wounded" ); check( "раненый есть", TT.w ~= nil ) end )
sync( "wnd" )
add( 5, function() if TT.w and EntityGetIsAlive( TT.w ) then EX.S( "USE", "wounded:" .. TT.w ) end end )
add( 90, function() say( "ally", EX.N( "ALLY" ) ); check( "раненого больше нет", prop( "wounded" ) == nil ); shot( "wounded" ) end )
sync( "al" )
add( 5, function() check( "раненый у одного", EX.N( "ALLY" ) + tonumber( heard( "ally" ) or 9 ) == 1, EX.N( "ALLY" ) .. " и " .. tostring( heard( "ally" ) ) ) end )
add( 5, function() go( site( "meteor" ) ) end )
add( 300, function() local s = site( "meteor" ); TT.n = cards( s.x, s.y, 220 ); say( "mt", TT.n ); log( "время " .. EX.N( "TIME" ) ); shot( "meteor" ) end )
sync( "mt" )
add( 5, function() check( "добыча метеорита одна", tonumber( heard( "mt" ) ) == TT.n and TT.n > 0, TT.n .. " и " .. tostring( heard( "mt" ) ) ) end )
-- охотник и волны: на двоих один набор
add( 5, function( p ) TT.pos = nil; for _, e in ipairs( EntityGetInRadiusWithTag( TT.x or 0, 0, 1, "enemy" ) or {} ) do EntityKill( e ) end; say( "quiet", tostring( EX.net_quiet() ) ) end )
sync( "q" )
add( 5, function() check( "врагов зовёт один", tostring( EX.net_quiet() ) ~= heard( "quiet" ), tostring( EX.net_quiet() ) .. " и " .. tostring( heard( "quiet" ) ) ) end )
add( 5, function( p ) EX.extract( p ) end )
add( 300, function( p ) check( "дома", EX.state() == "base" ) end )
finish()
