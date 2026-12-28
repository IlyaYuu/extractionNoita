-- QA: шесть вылазок подряд. Нечётную зовёт клиент, чётную - хост сразу по возвращении, пока клиент ещё в пути.
-- Страж помечен у обоих, его бьёт тот, чей он, после смерти хранилище открывается у обоих.
TT.god = true
setup( 1000 )
local function prep() EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( EX.player(), 1000 ); for k = 1, #EX.ZONES do EX.profile().conds[k] = "" end end
local function GID( e ) for _, v in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do if ComponentGetValue2( v, "name" ) == "ew_gid_lid" then return ComponentGetValue2( v, "value_string" ) end end end
local function diag( tag ) local r = {}; local p = EX.player(); local px, py = EntityGetTransform( p ); for _, e in ipairs( EntityGetInRadiusWithTag( TT.s.x, TT.s.y, 700, "enemy" ) ) do local d = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ); local x, y = EntityGetTransform( e ); r[#r+1] = ( EntityGetName( e ) or "" ) .. "[" .. EntityGetFilename( e ):match( "[^/]*$" ) .. " gid " .. tostring( GID( e ) ) .. " " .. ( EX.net_own( e ) and "мой" or "чужой" ) .. ( d and string.format( " max %.0f", ComponentGetValue2( d, "max_hp" ) ) or "" ) .. ( EntityHasTag( e, "ex_guard" ) and " GUARD" or "" ) .. " d" .. math.floor( EX.dist( px, py, x, y ) ) .. "]" end
	log( tag .. " net.guard=" .. tostring( EX.net.guard ) .. " net.fresh=" .. tostring( EX.net.fresh ) .. " я " .. EX.net.me .. " раздача " .. EX.serialize( EX.net.own ) .. " враги: " .. table.concat( r, " " ) ) end
for i = 1, 6 do
	local who = i % 2 == 1 and "C" or "H"
	sync( "go" .. i )
	until_( "позвал " .. i, 900, function( p )
		if ROLE ~= who then return true end
		if EX.state() ~= "base" or TT.wait % 20 ~= 1 then return false end
		prep(); local ok, e = EX.launch( p, 1 ); if not ok then log( "отказ: " .. tostring( e ) ) end; return ok
	end )
	until_( "ответил " .. i, 900, function()
		if ROLE == who then return true end
		local c = EX.net.call
		if c and c.by ~= EX.net.me and c.votes[EX.net.me] == nil and EX.state() == "base" and EX.player() then prep(); EX.net_answer( true ) end
		return c ~= nil and c.votes[EX.net.me] ~= nil or EX.state() == "raid"
	end )
	until_( "в вылазке " .. i, 1500, function() return EX.state() == "raid" end )
	add( 1, function() check( "оба в вылазке " .. i, EX.state() == "raid", EX.state() ) end )
	sync( "in" .. i )
	add( 5, function() local s = site( "vault" ); TT.s = s; TT.pos = { s.x + ( ROLE == "H" and 0 or -30 ), s.y - 14 } end )
	add( 1, function() TT.each = function() local w = EntityGetWithTag( "ex_guard" )[1]; local k = tostring( w ) .. " gid " .. tostring( w and GID( w ) ) .. " " .. ( w and ( EX.net_own( w ) and "мой" or "чужой" ) or "" ) .. " net.guard " .. tostring( EX.net.guard ) .. " fresh " .. tostring( EX.net.fresh ) .. " fresh_gid " .. tostring( EX.net.fresh and EntityGetIsAlive( EX.net.fresh ) and GID( EX.net.fresh ) ) .. " свой номер заявки " .. tostring( EX.net.own.guard ); if k ~= TT.last then TT.last = k; log( "  G " .. k ) end end end )
	add( 300, function() local g = EntityGetWithTag( "ex_guard" ); local all = {}
		if #g ~= 1 then for _, e in ipairs( EntityGetInRadiusWithTag( TT.s.x, TT.s.y, 300, "enemy" ) ) do all[#all+1] = EntityGetFilename( e ):match( "[^/]*$" ) .. ( EX.net_own( e ) and "+" or "-" ) end end
		check( "страж помечен, вылазка " .. i, #g == 1, "зона " .. EX.N( "ZONE" ) .. " стражей " .. #g .. " " .. ( g[1] and ( EX.net_own( g[1] ) and "мой" or "чужой" ) or "" ) .. " VAULT=" .. EX.G( "VAULT" ) .. " | " .. table.concat( all, " " ) ); if #g ~= 1 then diag( "ДИАГ" ) end; shot( "g" .. i ) end )
	add( 180, function() if #EntityGetWithTag( "ex_guard" ) ~= 1 then diag( "ДИАГ+3с" ) end end )
	sync( "kill" .. i )
	add( 1, function() TT.each = nil end )
	add( 10, function( p ) for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do if EX.net_own( e ) then EntityInflictDamage( e, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); EntityInflictDamage( e, 50000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, p ) end end end )
	until_( "хранилище открыто " .. i, 420, function() return EX.G( "VAULT" ) == "open" end )
	sync( "out" .. i )
	-- клиент выходит на 1,5 с позже хоста: перед чётной вылазкой хост зовёт, пока клиент ещё летит домой
	if i % 2 == 1 then add( 5, function( p ) if ROLE == "H" then EX.extract( p ) end end ); add( 90, function() end ); add( 1, function( p ) if ROLE == "C" then EX.extract( p ) end end )
	else add( 5, function( p ) EX.extract( p ) end ) end
	add( 1, function() TT.pos = nil end )
	if i % 2 == 0 then until_( "дома " .. i, 900, function() return EX.state() == "base" end ) end
end
until_( "дома", 900, function() return EX.state() == "base" end )
finish()
