-- Верстак: улучшение посоха, который у игрока при себе
local function ability( e ) return EntityGetFirstComponentIncludingDisabled( e, "AbilityComponent" ) end

-- где лежит каждая характеристика: объект внутри AbilityComponent (или сам компонент) и поле
local FIELD = {
	slots = { "gun_config", "deck_capacity" }, mana = { nil, "mana_max" }, charge = { nil, "mana_charge_speed" },
	delay = { "gunaction_config", "fire_rate_wait" }, reload = { "gun_config", "reload_time" },
	order = { "gun_config", "shuffle_deck_when_empty" },
}
local function get( ab, id )
	local f = FIELD[id]
	if f[1] then return ComponentObjectGetValue2( ab, f[1], f[2] ) end
	return ComponentGetValue2( ab, f[2] )
end
local function set( ab, id, v )
	local f = FIELD[id]
	if f[1] then ComponentObjectSetValue2( ab, f[1], f[2], v ) else ComponentSetValue2( ab, f[2], v ) end
end

local function show( id, v )
	if id == "delay" or id == "reload" then return TF( "{1} с", string.format( "%.2f", v / 60 ) ) end
	return tostring( math.floor( v ) )
end

-- цена (nil = улучшать дальше нельзя), новое значение и подписи: сейчас, станет
function EX.bench_offer( e, u )
	local v = get( ability( e ), u.id )
	if u.id == "order" then
		if v then return u.price, false, "вперемешку", "по порядку" end
		return nil, nil, "по порядку"
	end
	local nv = v + u.add
	if u.add > 0 then nv = math.min( nv, u.max ) else nv = math.max( nv, u.max ) end
	if ( u.add > 0 and v >= u.max ) or ( u.add < 0 and v <= u.max ) then return nil, nil, show( u.id, v ) end
	local price = math.max( u.min_price or 0, u.a + u.b * v )
	return math.floor( price / 10 + 0.5 ) * 10, nv, show( u.id, v ), show( u.id, nv )
end

function EX.bench_upgrade( player, e, u )
	local price, nv = EX.bench_offer( e, u )
	if not price then return false, "Это уже предел" end
	local ok, err = EX.pay( player, price )
	if not ok then return false, err end
	local ab = ability( e )
	if u.id == "order" then set( ab, "order", false ) else set( ab, u.id, nv ) end
	if u.id == "mana" then ComponentSetValue2( ab, "mana", nv ) end
	EX.refresh( player )
	EX.event( "bench" )
	EX.save()
	return true
end
