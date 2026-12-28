-- Совместная вылазка от приглашения до возвращения
TT.god = true
local function site( t, i ) local n = 0; for _, s in ipairs( EX.sites() ) do if s.t == t then n = n + 1; if n == ( i or 1 ) then return s end end end end
local function go( x, y ) TT.pos = { x, y } end
local function cards( x, y, r ) local n = 0; for _, e in ipairs( EntityGetInRadiusWithTag( x, y, r or 160, "card_action" ) or {} ) do if EntityGetRootEntity( e ) == e then n = n + 1 end end; return n end
local function strip_grave( s ) return s end
local function sites_key() local r = {}; for _, s in ipairs( EX.sites() ) do r[#r+1] = s.t .. s.x .. "," .. s.y end; return table.concat( r, " " ) end
local function both( name, v ) say( name, v ); sync( name ) end
add( 400, function( p ) log( "START " .. ROLE .. " " .. EX.state() ); EX.profile().unlocked = 3; EX.profile().report = nil; EX.S( "PANEL", "" ); EX.set_gold( p, 1000 ); EX.profile().stash = {} end )
sync( "loaded", 3600 )
add( 120, function() check( "связь есть", EX.net.on and EX.net.mode == "local_health", tostring( EX.net.mode ) ); check( "напарник виден", next( EX.net.beat ) ~= nil ) end )
local function raid( who, tag )
	sync( "ask" .. tag )
	on( who, 30, function( p ) EX.profile().conds = { "", "", "" }; local ok, e = EX.launch( p, 1 ); log( "зову: " .. tostring( ok ) .. " " .. tostring( e ) ) end )
	add( 90, function() check( "приглашение видно " .. tag, EX.net.call ~= nil ); shot( "call" .. tag ) end )
	add( 60, function() if ROLE ~= who then EX.net_answer( true ) end end )
	add( 420, function( p ) check( "в вылазке " .. tag, EX.state() == "raid", EX.state() .. " " .. pos( p ) .. " мир " .. EX.net.world ); say( "sites" .. tag, sites_key() ); say( "seed" .. tag, StatsGetValue( "world_seed" ) ) end )
	sync( "in" .. tag )
	add( 30, function( p ) check( "точки одни " .. tag, heard( "sites" .. tag ) == sites_key(), #EX.sites() ); check( "зерно одно " .. tag, heard( "seed" .. tag ) == StatsGetValue( "world_seed" ) )
		TT.start = EX.net.plan.start; say( "ter" .. tag, terrain( TT.start.x, TT.start.y - 14 ) ); say( "foes" .. tag, #( EntityGetInRadiusWithTag( TT.start.x, TT.start.y, 400, "enemy" ) or {} ) ); shot( "raid" .. tag ) end )
	sync( "ter" .. tag )
	add( 5, function() local n, k = same_terrain( heard( "ter" .. tag ), terrain( TT.start.x, TT.start.y - 14 ) ); check( "рельеф совпадает " .. tag, n >= k * 0.8, n .. "/" .. k ); log( "врагов: у меня " .. #( EntityGetInRadiusWithTag( TT.start.x, TT.start.y, 400, "enemy" ) or {} ) .. ", у напарника " .. tostring( heard( "foes" .. tag ) ) ) end )
end
raid( "C", "1" )
-- тайник: приходят оба сразу
add( 5, function() local s = site( "cache" ); go( s.x, s.y - 14 ); TT.cache = s end )
add( 300, function() TT.n = cards( TT.cache.x, TT.cache.y ); say( "cards", TT.n ); shot( "cache" ) end )
sync( "cache" )
add( 5, function() local L = EX.LOOT.cache_spells + 1; check( "тайник один на двоих", tonumber( heard( "cards" ) ) == TT.n and TT.n >= L and TT.n < L * 2, TT.n .. " и " .. tostring( heard( "cards" ) ) .. ", в тайнике " .. L ) end )
-- страж
add( 5, function() local s = site( "vault" ); go( s.x - 60, s.y - 14 ); TT.v = s end )
add( 300, function() local g = EntityGetWithTag( "ex_guard" ) or {}; check( "страж один", #g == 1, #g ); shot( "guard" ) end )
sync( "guard" )
add( 1, function() TT.gave = 0; local old = EX.drop_strong; EX.drop_strong = function( l, x, y ) if l == EX.zone().vault_lvl and EX.dist( x, y, TT.v.x, TT.v.y ) < 120 then TT.gave = TT.gave + 1 end; return old( l, x, y ) end end )
on( "H", 30, function( p ) local e = ( EntityGetWithTag( "ex_guard" ) or {} )[1]; local mine = EX.net_own( e ); log( "страж мой: " .. tostring( mine ) ); EntityInflictDamage( e, 5000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ) end )
on( "C", 30, function( p ) local e = ( EntityGetWithTag( "ex_guard" ) or {} )[1]; if e then EntityInflictDamage( e, 5000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ) end end )
add( 300, function() check( "хранилище открыто у обоих", EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ); check( "страж засчитан", EX.counted( "guards" ) == 1, EX.counted( "guards" ) ); TT.n = cards( TT.v.x, TT.v.y ); say( "vcards", TT.gave ); shot( "vault" ); log( "убийств " .. EX.N( "KILLS" ) ) end )
sync( "vault" )
add( 5, function() check( "награда стража выдана один раз на двоих", TT.gave + tonumber( heard( "vcards" ) or 9 ) == 1, TT.gave .. " и " .. tostring( heard( "vcards" ) ) .. ", карт вокруг " .. TT.n ) end )
-- смерть клиента
add( 5, function() TT.pos = nil end )
on( "C", 60, function( p ) TT.god = false; EntityInflictDamage( p, 1000, "DAMAGE_CURSE", "test", "NONE", 0, 0, GameGetWorldStateEntity() ) end )
add( 400, function( p )
	if ROLE == "C" then check( "погибший на базе", EX.state() == "base", EX.state() .. " " .. pos( p ) ); check( "вылазка закрыта, могила есть", not EX.profile().in_raid ); log( "могила " .. tostring( EX.profile().grave and #EX.profile().grave.items ) .. ", отчёт " .. tostring( EX.profile().report ~= nil ) )
		local c = EX.carried( p ); check( "стартовый набор", #c.wands == 2 and #c.items == 1, #c.wands .. "/" .. #c.items ); check( "не призрак", not GameHasFlagRun( "ew_flag_notplayer_active" ) and EntityGetName( p ) == "DEBUG_NAME:player", EntityGetName( p ) ); TT.god = true
	else check( "живой остался в вылазке", EX.state() == "raid" ) end; shot( "death" ) end )
on( "C", 30, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); local ok, e = EX.launch( p, 1 ); check( "второй раз в ту же вылазку нельзя", ok == false, e ) end )
sync( "dead" )
on( "H", 60, function( p ) EX.extract( p ) end )
add( 300, function( p ) check( "оба на базе", EX.state() == "base", EX.state() ); if ROLE == "H" then log( "вынесено, хранилище зачтено: открыто зон " .. EX.profile().unlocked .. " отчёт " .. tostring( EX.profile().report and EX.profile().report.ok ) ) end; EX.clear_report(); EX.S( "PANEL", "" ); shot( "home" ) end )
add( 5, function() TT.old = { TT.cache.x, TT.cache.y } end )
raid( "H", "2" )
add( 5, function() check( "мир новый", heard( "seed1" ) ~= heard( "seed2" ) ); go( TT.old[1], TT.old[2] - 14 ) end )
add( 240, function() log( "старые вещи на прежнем месте: " .. cards( TT.old[1], TT.old[2], 200 ) ); shot( "oldplace" ) end )
-- спуск
sync( "exit" )
add( 5, function() local s = site( "exit" ); go( s.x, s.y - 14 ) end )
add( 260, function() EX.S( "PROGRESS", 9 ); shot( "exit" ) end )
on( "H", 20, function( p ) EX.descend( p ); check( "зовут глубже", EX.net.call and EX.net.call.kind == "down" ) end )
add( 150, function() if ROLE == "C" then check( "зовут глубже", EX.net.call and EX.net.call.kind == "down" ) end; EX.S( "PROGRESS", 9 ); shot( "down" ) end )
on( "C", 10, function() EX.net_answer( true ) end )
add( 30, function() TT.pos = nil end )
add( 420, function( p ) check( "спустились", EX.state() == "raid" and EX.descents() == 1 and EX.N( "ZONE" ) == 2, EX.state() .. " зона " .. EX.N( "ZONE" ) .. " спусков " .. EX.descents() ); say( "sites3", sites_key() ); shot( "deep" ) end )
sync( "deep" )
add( 5, function() check( "точки одни на глубине", heard( "sites3" ) == sites_key() ) end )
on( "C", 30, function( p ) EX.extract( p ) end )
add( 300, function( p ) if ROLE == "C" then check( "клиент дома", EX.state() == "base" ); EX.clear_report(); EX.S( "PANEL", "" ); local ok, e = EX.launch( p, 1 ); check( "ждём напарника", ok == false, e ) else check( "хост ещё там", EX.state() == "raid" ) end end )
sync( "last" )
on( "H", 30, function( p ) EX.extract( p ) end )
add( 300, function() check( "конец: на базе", EX.state() == "base" ) end )
finish()
