-- Торговец: ассортимент меняется после каждой вылазки, проданное можно выкупить до следующей.

function EX.pay( player, price )
	local gold = EX.get_gold( player )
	if gold < price then return false, "Не хватает золота" end
	EX.set_gold( player, gold - price )
	EX.profile().gold = gold - price
	return true
end

local function earn( player, it, price )
	local p = EX.profile()
	EX.set_gold( player, EX.get_gold( player ) + price )
	p.gold = EX.get_gold( player )
	if price > 0 then
		table.insert( p.buyback, 1, { it = it, price = price } )
		p.buyback[EX.SHOP.buyback + 1] = nil
		EX.event( "sell", 1, { it = it, value = price } )
	end
	EX.save()
end

-- продажа из сундука
function EX.sell( player, index )
	local it = table.remove( EX.profile().stash, index )
	if not it then return false end
	earn( player, it, EX.item_price( it ) )
	return true
end

-- продажа того, что при себе
function EX.sell_carried( player, e )
	local it = EX.read_item( e )
	if not it then return false, "Этот предмет нельзя продать" end
	EX.remove_carried( player, e )
	earn( player, it, EX.item_price( it ) )
	return true
end

-- купленное кладём в руки, а если нет места - в сундук
local function deliver( player, it )
	if EX.give( player, it ) then return true end
	local p = EX.profile()
	if #p.stash >= EX.stash_size() then return false, "Нет места ни при себе, ни в сундуке" end
	p.stash[#p.stash+1] = it
	return true, "Куплено, лежит в сундуке"
end

-- награда и результат слияния: если места нет нигде, всё равно кладём в сундук, чтобы вещь не пропала
function EX.grant( player, it )
	if not deliver( player, it ) then table.insert( EX.profile().stash, it ) end
end

-- цена лота для игрока: скидка действует только на товар, выкуп своего идёт по цене продажи
function EX.lot_price( list, lot )
	return list == EX.profile().shop and EX.boon( "haggle" ) and math.floor( lot.price * EX.HAGGLE.buy / 10 + 0.5 ) * 10 or lot.price
end

-- list = p.shop или p.buyback
function EX.buy( player, list, index )
	local lot = list[index]
	if not lot then return false end
	local price = EX.lot_price( list, lot )
	if EX.get_gold( player ) < price then return false, "Не хватает золота" end
	local ok, note = deliver( player, lot.it )
	if not ok then return false, note end
	EX.pay( player, price )
	table.remove( list, index )
	if list == EX.profile().shop then EX.event( "buy" ) else EX.event( "buy", 1, { it = lot.it, buyback = true } ) end
	EX.save()
	return true, note
end

function EX.stock_shop()
	local S, B, p = EX.SHOP, EX.BASE, EX.profile()
	local tier = S.tiers[math.max( 1, math.min( p.best, #S.tiers ) )]
	local _, _, d, h, mi, s = GameGetDateAndTimeUTC()
	local seed = ( ( d * 24 + h ) * 60 + mi ) * 60 + s + p.raids * 7919 + GameGetFrameNum()
	SetRandomSeed( seed % 100003, p.raids + 17 )
	local rolls = {}
	for i = 1, S.wands do rolls[i] = { Random( tier.lo, tier.hi ), Random( 1, 1000000 ), 0, Random( 1, 100 ) } end
	local ids, seen = {}, {}
	for _ = 1, S.spells do
		local id = EX.random_spell( tier.lo, tier.hi, seen )
		if id then ids[#ids+1] = id; seen[id] = true end
	end

	local shop = {}
	for i = 1, S.wands do
		-- посох создаём высоко в скале над базой, читаем и сразу убираем
		local r = rolls[i]
		local file = r[4] <= S.unshuffle_chance and "wand_unshuffle_0" or "wand_level_0"
		local e = EntityLoad( "data/entities/items/" .. file .. r[1] .. ".xml", B.x + r[2] % 97, B.y - 170 - i )
		local it = e and EX.read_item( e )
		if it then shop[#shop+1] = { it = it, price = math.floor( EX.item_value( it ) * S.wand_markup / 10 ) * 10 } end
		if e then EntityKill( e ) end
	end
	for _, id in ipairs( ids ) do
		local it = { kind = "card", id = id, uses = EX.action( id ).max_uses or -1, perm = false, frozen = false, sx = 0, sy = 0 }
		shop[#shop+1] = { it = it, price = math.max( 10, math.floor( EX.item_value( it ) * S.markup / 10 ) * 10 ) }
	end
	p.shop, p.restock = shop, false
	EX.save()
end

function EX.reroll_shop( player )
	local ok, err = EX.pay( player, EX.SHOP.reroll_price )
	if not ok then return false, err end
	EX.stock_shop()
	return true
end
