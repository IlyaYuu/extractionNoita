-- Доска заказов и условия вылазок. Заказ: { t, n, cat, gold | spell, done }

local function tier() return math.max( 1, math.min( EX.profile().best, #EX.ZONES ) ) end

local function new_order( skip )
	local O, list = EX.ORDERS, {}
	for _, d in ipairs( O.list ) do if not skip[d.t] then list[#list+1] = d end end
	local d = list[Random( 1, #list )]
	local o = { t = d.t, n = d.n and EX.at( d.n, tier() ) or 1, done = false }
	local gold = d.gold
	if d.t == "bring" then
		o.cat = O.cat_list[Random( 1, #O.cat_list )]
		o.n = O.cats[o.cat].n
		gold = gold * o.n
	end
	if Random( 1, 100 ) <= O.spell_chance then o.spell = EX.spell_of_level( O.spell_lvl + tier() ) end
	if not o.spell then o.gold = math.floor( gold * EX.at( O.zone_mul, tier() ) / 10 ) * 10 end
	return o
end

local function fill()
	local p, skip = EX.profile(), {}
	for _, o in ipairs( p.orders ) do skip[o.t] = true end
	while #p.orders < EX.ORDERS.slots do
		local o = new_order( skip )
		skip[o.t] = true
		p.orders[#p.orders+1] = o
	end
end

-- после каждой вылазки: новые условия зон и недостающие заказы
function EX.refresh_board()
	local p = EX.profile()
	SetRandomSeed( ( GameGetFrameNum() + p.raids * 7919 ) % 100003, p.raids + 53 )
	p.conds = {}
	for i = 1, #EX.ZONES do
		p.conds[i] = not EX.ZONES[i].arena and Random( 1, 100 ) <= EX.COND_CHANCE and EX.COND_LIST[Random( 1, #EX.COND_LIST )] or ""
	end
	fill()
	EX.save()
end

local function plural_time( t ) return string.format( "%d:%02d", math.floor( t / 60 ), t % 60 ) end

function EX.order_text( o )
	if o.t == "bring" then return TF( "Принеси {1}: {2}", EX.ORDERS.cats[o.cat].name, o.n )
	elseif o.t == "fast" then return TF( "Эвакуируйся быстрее чем за {1}", plural_time( o.n ) )
	elseif o.t == "kills" then return TF( "Убей врагов за одну вылазку: {1}", o.n )
	elseif o.t == "loot" then return TF( "Вынеси золота за раз: {1}", o.n )
	elseif o.t == "vault" then return "Убей стража хранилища и вернись"
	elseif o.t == "cond" then return "Вернись из вылазки с условием" end
	return o.t
end

function EX.order_reward( o )
	if o.spell then
		local a = EX.action( o.spell )
		return a and TF( "{1} (ур. {2})", GameTextGetTranslatedOrNot( a.name ), EX.spell_level( o.spell ) ) or "заклинание"
	end
	return TF( "{1} золота", o.gold )
end

local function fits( cat, id )
	if cat.type then return EX.action( id ).type == _G[cat.type] end
	for _, s in ipairs( cat.ids ) do if string.find( id, s, 1, true ) then return true end end
	return false
end

-- какие заклинания заберёт заказ: самые дешёвые из подходящих
function EX.order_items( player, o )
	local r = {}
	for _, s in ipairs( EX.spell_pool( player ) ) do
		if fits( EX.ORDERS.cats[o.cat], s.it.id ) then r[#r+1] = s; s.v = EX.item_value( s.it ) end
	end
	table.sort( r, function( a, b ) return a.v < b.v end )
	for i = #r, o.n + 1, -1 do r[i] = nil end
	return r
end

function EX.order_ready( player, o )
	if o.t == "bring" then return #EX.order_items( player, o ) >= o.n end
	return o.done
end

function EX.claim_order( player, index )
	local p = EX.profile()
	local o = p.orders[index]
	if not o or not EX.order_ready( player, o ) then return false, "Заказ ещё не выполнен" end
	local reward
	if o.spell and EX.action( o.spell ) then reward = EX.new_card( o.spell ) end
	if o.t == "bring" then for _, s in ipairs( EX.order_items( player, o ) ) do EX.pool_remove( player, s ) end end
	table.remove( p.orders, index )
	EX.event( "order" )
	local text = TF( "Награда: {1}", EX.order_reward( o ) )
	if reward then EX.grant( player, reward )
	else
		p.gold = EX.get_gold( player ) + ( o.gold or 200 )
		EX.set_gold( player, p.gold )
	end
	EX.save()
	return true, text
end

function EX.replace_order( player, index )
	local ok, err = EX.pay( player, EX.ORDERS.replace_price )
	if not ok then return false, err end
	local p, skip = EX.profile(), {}
	for _, o in ipairs( p.orders ) do skip[o.t] = true end
	SetRandomSeed( GameGetFrameNum() % 100003, p.raids + index )
	p.orders[index] = new_order( skip )
	EX.save()
	return true
end

-- вызывается при удачной эвакуации; возвращает число только что выполненных
function EX.check_orders( r )
	local n = 0
	for _, o in ipairs( EX.profile().orders ) do
		local ok = ( o.t == "fast" and r.time <= o.n ) or ( o.t == "kills" and r.kills >= o.n ) or ( o.t == "loot" and r.loot >= o.n )
			or ( o.t == "vault" and r.vault ) or ( o.t == "cond" and r.cond )
		if ok and not o.done then o.done = true; n = n + 1 end
	end
	return n
end
