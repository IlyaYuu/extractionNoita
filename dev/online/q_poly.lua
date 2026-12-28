-- QA: смерть в превращённом виде: сначала клиент, потом хост; затем обычный конец превращения
TT.god = true
setup( 1000 )
local function poly( frames ) return function( p ) TT.god = false; EX.S( "QA", EX.profile().deaths ); local e = LoadGameEffectEntityTo( p, "data/entities/misc/effect_polymorph.xml" ); local c = EntityGetFirstComponentIncludingDisabled( e, "GameEffectComponent" ); ComponentSetValue2( c, "frames", frames ) end end
local function body() for _, e in ipairs( EntityGetWithTag( "polymorphed_player" ) or {} ) do return e end end
local function raid( who, tag )
	add( 30, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.S( "KIT", 0 ); EX.give( p, EX.new_card( "BOMB" ) ); EX.give( p, EX.new_card( "LIGHT_BULLET" ) ) end )
	sync( "go" .. tag )
	on( who, 30, function( p ) local ok, e = EX.launch( p, 1 ); if not ok then log( "FAIL зову " .. tostring( e ) ) end end )
	add( 60, function() if ROLE ~= who then EX.net_answer( true ) end end )
	until_( "в вылазке " .. tag, 900, function() return EX.state() == "raid" end )
	add( 150, function() end )
	sync( "in" .. tag )
end
local function dies( who, tag )
	on( who, 5, poly( 900 ) )
	add( 90, function( p ) if ROLE == who then log( "превращён: player " .. tostring( p ) .. " тело " .. tostring( body() ) .. " " .. tostring( body() and EntityGetFilename( body() ) ) ); shot( "poly" .. tag ); local b = body(); if b then EntityInflictDamage( b, 1000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, GameGetWorldStateEntity() ) end end end )
	add( 400, function( p )
		if ROLE == who then
			check( "жив и на базе " .. tag, p ~= nil and EX.state() == "base", EX.state() .. " " .. tostring( p ) ); check( "смерть одна " .. tag, EX.profile().deaths - EX.N( "QA" ) == 1, EX.profile().deaths - EX.N( "QA" ) )
			check( "не призрак " .. tag, not GameHasFlagRun( "ew_flag_notplayer_active" ) and p and EntityGetName( p ) == "DEBUG_NAME:player", p and EntityGetName( p ) ); check( "превращений не осталось " .. tag, body() == nil )
			local c = p and EX.carried( p ); check( "стартовый набор " .. tag, c and #c.wands == 2 and #c.items == 1 and #c.cards == 0, c and #c.wands .. "/" .. #c.items .. "/" .. #c.cards ); local g = EX.profile().grave; check( "могила с двумя заклинаниями " .. tag, g and #g.items >= 2, g and #g.items ); check( "игроков один " .. tag, #EntityGetWithTag( "player_unit" ) == 1, #EntityGetWithTag( "player_unit" ) )
			TT.god = true
		else check( "живой в вылазке " .. tag, EX.state() == "raid", EX.state() ); local n = 0; for id, q in pairs( EX.net.peers ) do n = n + 1; if id ~= EX.net.me then log( "напарник " .. pos( q.e ) .. " " .. tostring( EntityGetFilename( q.e ) ) ) end end; check( "игроков двое " .. tag, n == 2, n ) end shot( "dead" .. tag ) end )
	sync( "dead" .. tag )
	add( 5, function( p ) if ROLE ~= who then EX.extract( p ) end end )
	until_( "оба дома " .. tag, 600, function() return EX.state() == "base" end )
	add( 60, function() end )
end
raid( "C", "1" ); dies( "C", "1" )
raid( "C", "2" ); dies( "H", "2" )
finish()
