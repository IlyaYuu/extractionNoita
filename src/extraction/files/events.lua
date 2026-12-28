-- Содержимое вылазки помимо тайников: ключи, запертый тайник, торговец, раненый, метеорит, могила, босс
local G, S, N = function( k, d ) return EX.G( k, d ) end, function( k, v ) return EX.S( k, v ) end, function( k, d ) return EX.N( k, d ) end
local ENT = "mods/extraction/files/entities/"

local function nuggets( x, y, n, file )
	for i = 1, n do EntityLoad( "data/entities/items/pickup/" .. ( file or "goldnugget_200" ) .. ".xml", x + ( i - ( n + 1 ) / 2 ) * 12, y - 10 ) end
end

------------------------------------------------------------------ что будет в вылазке; вызывается при старте
-- возвращает список дополнительных точек { тип, от старта, от других }
-- deeper - это спуск: ключи, отмычка и раненый остаются с игроком
function EX.plan_extras( index, deeper )
	local p, r = EX.profile(), {}
	if not deeper then S( "KEYS", 0 ); S( "PICKED", 0 ); S( "ESCAPED", 0 ); S( "ALLY", 0 ) end
	S( "GOODS", "" ); S( "EVENT", "" ); S( "METEOR_AT", 0 ); S( "BOSS", "" ); S( "USE", "" ); S( "GRAVE_FOUND", 0 ); S( "LOCKED", "" )
	if p.grave and p.grave.zone == index then r[#r+1] = { "grave", 500, 500 } end
	if EX.ZONES[index].arena then return r end
	local w = EX.quest_wants() -- что нужно для заданий, встречается чаще
	if Random( 1, 100 ) <= ( w.locked and 100 or EX.KEYS.site_chance ) then r[#r+1] = { "locked", 600, 500 } end
	if Random( 1, 100 ) <= ( ( w.trader or w.wounded or w.meteor ) and math.max( 90, EX.EVENT_CHANCE ) or EX.EVENT_CHANCE ) then
		local list = {} -- второго раненого на спину не взвалить
		for _, v in ipairs( EX.EVENTS.list ) do if v ~= "wounded" or N( "ALLY" ) == 0 then for _ = 1, w[v] and 4 or 1 do list[#list+1] = v end end end
		local ev = list[Random( 1, #list )]
		S( "EVENT", ev )
		r[#r+1] = { ev, 500, 500 }
		if ev == "meteor" then S( "METEOR_AT", Random( EX.EVENTS.meteor.from, EX.EVENTS.meteor.to ) ) end
	end
	return r
end

------------------------------------------------------------------ ключи: найденные в вылазке теряются при смерти, запас на базе - нет

function EX.keys_total() return N( "KEYS" ) + ( EX.profile().keys or 0 ) end

local function can_pick() return EX.perk_on( "EX_PICK" ) and N( "PICKED" ) == 0 end
local function use_key()
	if can_pick() then S( "PICKED", 1 ); GamePrint( "Отмычка сработала. Второй раз за вылазку не получится" ); return true end
	if N( "KEYS" ) > 0 then S( "KEYS", N( "KEYS" ) - 1 ); return true end
	local p = EX.profile()
	if ( p.keys or 0 ) > 0 then p.keys = p.keys - 1; EX.save(); return true end
	return false
end

-- ключ сам летит к игроку, чтобы не потерялся в стене или пропасти
local function tick_keys( px, py )
	for _, e in ipairs( EntityGetInRadiusWithTag( px, py, 150, "ex_key" ) ) do
		local x, y = EntityGetTransform( e )
		local d = EX.dist( x, y, px, py - 6 )
		if d < 14 then
			EntityKill( e )
			S( "KEYS", N( "KEYS" ) + 1 )
			GamePrint( "Найден ключ. Он откроет запертый тайник, или вынеси его на базу" )
			GamePlaySound( "data/audio/Desktop/event_cues.bank", "event_cues/goldnugget/create", x, y )
		else
			local k = math.min( 1, 4 / d )
			EntitySetTransform( e, x + ( px - x ) * k, y + ( py - 6 - y ) * k )
		end
	end
end

local function open_locked( z, e )
	if not use_key() then return GamePrint( "Нужен ключ: он иногда падает с врагов" ) end
	local K, x, y = EX.KEYS, EntityGetTransform( e )
	EntityKill( e )
	SetRandomSeed( x + GameGetFrameNum(), y )
	for i = 1, K.strong do EX.drop_strong( z.cache_lvl + 1, x + ( i - ( K.strong + 1 ) / 2 ) * 20, y - 32 ) end
	EX.drop_spells( z, x, y - 12, K.spells )
	nuggets( x, y, K.gold )
	if Random( 1, 100 ) <= K.wand_chance then EX.drop_wand( z, x + 50, y - 12 ) end
	EX.stat( "locked", 1 )
	EX.count( "locked" )
	S( "LOCKED", "open" )
	GamePrintImportant( "Тайник открыт", "" )
end

------------------------------------------------------------------ бродячий торговец: берёт золото, найденное в вылазке

function EX.goods()
	local raw = G( "GOODS" )
	return raw ~= "" and EX.deserialize( raw ) or {}
end

local function stock_goods( z )
	local C, l = EX.EVENTS.trader, {}
	local function spell( id )
		local it = EX.new_card( id )
		l[#l+1] = { it = it, price = math.max( 20, math.floor( EX.item_value( it ) / 10 ) * 10 ) }
	end
	for _ = 1, C.spells do local id = EX.random_spell( z.spells[1], z.spells[2] ); if id then spell( id ) end end
	for _ = 1, C.strong do local id = EX.spell_of_level( EX.strong_lvl( z.cache_lvl ) ); if id then spell( id ) end end
	l[#l+1] = { t = "key", price = C.key }
	l[#l+1] = { t = "heal", price = C.heal }
	S( "GOODS", EX.serialize( l ) )
end

function EX.goods_name( g )
	if g.t == "key" then return "Ключ от тайника" elseif g.t == "heal" then return "Полное лечение" end
	return EX.item_name( g.it )
end

function EX.buy_goods( player, index )
	local l = EX.goods()
	local g = l[index]
	if not g then return false end
	local gold = EX.get_gold( player )
	if gold < g.price then return false, "Не хватает золота, найденного в вылазке" end
	if g.it then
		local ok, err = EX.give( player, g.it )
		if not ok then return false, err end
	elseif g.t == "key" then S( "KEYS", N( "KEYS" ) + 1 )
	else EX.set_health( player, true ) end
	EX.set_gold( player, gold - g.price )
	EX.count( "bought" )
	table.remove( l, index )
	S( "GOODS", EX.serialize( l ) )
	return true
end

------------------------------------------------------------------ раненый: несёшь на спине, движешься медленнее

local function lift_wounded( player, e )
	EntityKill( e )
	S( "ALLY", 1 )
	local x, y = EntityGetTransform( player )
	EntityAddChild( player, EntityLoad( ENT .. "ally.xml", x, y ) )
	local c, eff = GetGameEffectLoadTo( player, "MOVEMENT_SLOWER", true )
	if c then ComponentSetValue2( c, "frames", -1 ) end
	if eff then EntityAddTag( eff, "ex_ally" ) end
	GamePrintImportant( "Раненый с тобой", "Донеси его до портала и получишь награду" )
end

function EX.drop_ally( player )
	for _, e in ipairs( EntityGetAllChildren( player ) or {} ) do
		if EntityHasTag( e, "ex_ally" ) then
			local c = EntityGetFirstComponentIncludingDisabled( e, "GameEffectComponent" )
			if c then ComponentSetValue2( c, "frames", 1 ) end
			EntityKill( e )
		end
	end
	S( "ALLY", 0 )
end

------------------------------------------------------------------ метеорит

local function tick_meteor( player, t, px, py )
	local at, M = N( "METEOR_AT" ), EX.EVENTS.meteor
	if at == 0 or t < at then return end
	-- добрался до метеорита, пока тот был горячим (точка открывается издалека, поэтому считаем отдельно)
	for _, st in ipairs( EX.sites() ) do
		if st.t == "meteor" and st.up and not st.reached and EX.dist( px, py, st.x, st.y ) < 100 then
			st.reached = true
			EX.save_sites()
			EX.count( "meteors" )
		end
	end
	if t == at then GamePrintImportant( "Упал метеорит", "Успей к нему, пока он не остыл" ) end
	if t - at < M.rain * 2 and ( t - at ) % 2 == 0 then
		-- осколки падают в стороне от игрока
		local x = px + ( Random( 0, 1 ) * 2 - 1 ) * Random( 110, 260 )
		local e = EntityLoad( "data/entities/projectiles/deck/meteor_rain_meteor.xml", x, py - 230 )
		GameShootProjectile( 0, x, py - 230, x + Random( -40, 40 ), py + 100, e )
	end
	if t == at + M.lasts then
		for _, st in ipairs( EX.sites() ) do
			if st.t == "meteor" and not st.done then
				st.done = true
				EX.save_sites()
				GamePrint( "Метеорит остыл и рассыпался" )
			end
		end
	end
end

-- видна ли точка на экране вылазки; возвращает подпись и цвет
function EX.site_label( st )
	if st.t == "exit" then return "Выход", 0.7, 0.7, 1
	elseif st.t == "vault" then return G( "VAULT" ) ~= "" and "Хранилище открыто" or "Хранилище", 1, 0.5, 0.5
	elseif st.t == "grave" then if N( "GRAVE_FOUND" ) == 0 then return "Твоя могила", 0.7, 0.8, 1 end
	elseif st.t == "locked" then if ( EX.keys_total() > 0 or can_pick() ) and G( "LOCKED" ) ~= "open" then return "Запертый тайник", 0.8, 0.6, 1 end
	elseif st.t == "trader" then return "Бродячий торговец", 1, 0.9, 0.6
	elseif st.t == "wounded" then if N( "ALLY" ) == 0 then return "Раненый", 0.6, 1, 0.6 end
	elseif st.t == "boss" then return G( "BOSS" ) == "" and "Босс" or "Награда", 1, 0.5, 0.5
	elseif st.t == "meteor" then
		local left = N( "METEOR_AT" ) + EX.EVENTS.meteor.lasts - N( "TIME" )
		if not st.done and N( "TIME" ) >= N( "METEOR_AT" ) then return TF( "Метеорит (остынет через {1} с)", left ), 1, 0.6, 0.3 end
	end
end

------------------------------------------------------------------ появление точек рядом с игроком; false - ещё рано

function EX.open_site( z, st )
	local x, y = st.x, st.y
	if st.t == "locked" then EX.set_hint( EntityLoad( ENT .. "locked.xml", x, y ) )
	elseif st.t == "trader" then
		EX.set_hint( EntityLoad( ENT .. "merchant.xml", x, y ) )
		stock_goods( z )
	elseif st.t == "wounded" then EX.set_hint( EntityLoad( ENT .. "wounded.xml", x, y - 4 ) )
	elseif st.t == "meteor" then
		if N( "TIME" ) < N( "METEOR_AT" ) then return false end
		local M = EX.EVENTS.meteor
		EntityLoad( ENT .. "meteor.xml", x, y )
		st.up = true
		EX.drop_strong( z.vault_lvl, x, y - 30 )
		EX.drop_spells( z, x, y - 14, M.spells )
		nuggets( x, y - 10, M.gold )
	elseif st.t == "grave" then
		EX.open_grave( z, x, y )
		EX.count( "graves" )
	elseif st.t == "boss" then
		EX.spawn_boss( z, x, y )
		GamePrintImportant( "Хозяин Логова", "Бей, когда он раскрывается" )
	end
	return true
end

local function tick_boss( z )
	if G( "BOSS" ) ~= "dead" then return end
	S( "BOSS", "won" )
	EX.stat( "bosses", 1 )
	EX.count( "bosses" )
	local a = z.arena
	local x, y = a.x + a.w / 2, a.y + 348
	for i = 1, 3 do EX.drop_strong( 10, x + ( i - 2 ) * 20, y - 24 ) end
	EX.drop_spells( z, x, y, 5 )
	EX.drop_wand( z, x + 60, y )
	EX.drop_key( x - 60, y ); EX.drop_key( x - 75, y )
	nuggets( x, y - 10, 6 )
	GamePrintImportant( "Босс повержен", "Забери награду и вернись живым: откроется новая глубина" )
end

------------------------------------------------------------------ тики

-- каждый кадр
function EX.tick_events( player )
	local px, py = EntityGetTransform( player )
	tick_keys( px, py )
	local use = G( "USE" )
	if use == "" then return end
	S( "USE", "" )
	local name, e = string.match( use, "(%a+):(%d+)" )
	e = tonumber( e )
	if not e or not EntityGetIsAlive( e ) then return end
	if name == "locked" then open_locked( EX.zone(), e )
	elseif name == "merchant" then S( "PANEL", "merchant" )
	elseif name == "wounded" then lift_wounded( player, e ) end
end

-- раз в секунду
function EX.tick_events_slow( player, z, t )
	local px, py = EntityGetTransform( player )
	tick_meteor( player, t, px, py )
	if z.arena then tick_boss( z ) end
	EX.remember( player )
	EX.tick_own_perks( player, t )
end

-- при удачной эвакуации; возвращает золото за раненого
function EX.finish_events( player, z )
	local p, bonus = EX.profile(), 0
	if N( "ALLY" ) == 1 then
		bonus = math.floor( EX.EVENTS.wounded.gold * EX.at( EX.ORDERS.zone_mul, N( "ZONE", 1 ) ) )
		local id = EX.spell_of_level( EX.strong_lvl( z.cache_lvl ) )
		if id then EX.grant( player, EX.new_card( id ) ) end
		EX.stat( "saved", 1 )
		EX.count( "saved" )
		EX.drop_ally( player )
	end
	p.keys = ( p.keys or 0 ) + N( "KEYS" )
	S( "KEYS", 0 )
	local beaten = N( "GUARD_ZONE" ) -- самая дальняя зона, где убит страж, на любом уровне
	if beaten > 0 and beaten < #EX.ZONES and beaten >= p.unlocked then
		p.unlocked = beaten + 1
		S( "NEWS", TF( "Открыта зона: {1}", EX.ZONES[p.unlocked].name ) )
	end
	if G( "BOSS" ) == "won" and EX.depth() >= p.depth_max and p.depth_max < EX.DEPTH.max then
		p.depth_max = p.depth_max + 1
		S( "NEWS", TF( "Открыта глубина {1}", p.depth_max ) )
	end
	return bonus
end
