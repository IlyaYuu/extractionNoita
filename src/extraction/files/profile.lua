-- Постоянный профиль: переживает смерть и новый забег. Лежит в ModSettings.
local KEY = "extraction.profile"
local profile

local function fresh() return { v = 1, stash = {}, gold = 0, hp = 0, slots = 0, raids = 0, extracted = 0, deaths = 0,
	perks = {}, shop = {}, buyback = {}, restock = true, best = 0, in_raid = false, orders = {},
	unlocked = 1, depth = 0, depth_max = 0, keys = 0, blueprints = {}, stats = {}, seen = {}, prizes = 0,
	quests = {}, boons = {}, hide = {} } end -- ещё бывают pocket, grave, insured, report

local function upgrade( p )
	local r = fresh()
	for k, v in pairs( p ) do r[k] = v end
	-- профиль до появления глав: первые три зоны и так были открыты всем
	if not p.unlocked then r.unlocked = math.max( ( p.raids or 0 ) > 0 and 3 or 1, p.best or 1 ) end
	return r
end

function EX.profile()
	if profile then return profile end
	local raw = ModSettingGet( KEY )
	if type( raw ) == "string" and raw ~= "" then
		local p, err = EX.deserialize( raw )
		if type( p ) == "table" then
			profile = upgrade( p )
			return profile
		end
		-- повреждённый профиль не затираем, а откладываем
		print( "[extraction] profile not read: " .. tostring( err ) )
		ModSettingSet( KEY .. "_broken", raw )
	end
	profile = fresh()
	return profile
end

-- события базы для цепочек заданий (quests.lua загружается позже)
function EX.event( key, n, data ) if EX.quest_event then EX.quest_event( key, n or 1, data ) end end

function EX.save()
	local s = EX.serialize( EX.profile() )
	ModSettingSet( KEY, s )
	ModSettingSetNextValue( KEY, s, false )
end

function EX.stash_size() return EX.STASH.slots + EX.profile().slots * EX.STASH.slots_per_level end
function EX.max_hp() return EX.perk_hp( EX.HEALTH.base + EX.profile().hp * EX.HEALTH.per_level ) * ( EX.cond().hp_mul or 1 ) end

------------------------------------------------------------------ инвентарь игрока

function EX.player()
	local p = EntityGetWithTag( "player_unit" )
	return p and p[1]
end

local function wallet( player ) return EntityGetFirstComponentIncludingDisabled( player, "WalletComponent" ) end
function EX.get_gold( player ) local w = wallet( player ); return w and ComponentGetValue2( w, "money" ) or 0 end
function EX.set_gold( player, n ) local w = wallet( player ); if w then ComponentSetValue2( w, "money", n ) end end

-- wands, items (зелья и прочее), cards - живые сущности
function EX.carried( player )
	local r = { wands = {}, items = {}, cards = {} }
	for _, inv in ipairs( EntityGetAllChildren( player ) or {} ) do
		local n = EntityGetName( inv )
		if n == "inventory_quick" or n == "inventory_full" then
			for _, e in ipairs( EntityGetAllChildren( inv ) or {} ) do
				local list = r.items
				if EntityHasTag( e, "wand" ) then list = r.wands
				elseif EntityGetFirstComponentIncludingDisabled( e, "ItemActionComponent" ) then list = r.cards end
				list[#list+1] = e
			end
		end
	end
	return r
end

function EX.refresh( player )
	local inv = EntityGetFirstComponentIncludingDisabled( player, "Inventory2Component" )
	if inv then
		ComponentSetValue2( inv, "mForceRefresh", true )
		ComponentSetValue2( inv, "mActualActiveItem", 0 )
	end
end

function EX.remove_carried( player, e )
	GameKillInventoryItem( player, e )
	EX.refresh( player )
end

function EX.store( player, e )
	local p = EX.profile()
	if #p.stash >= EX.stash_size() then return false, "Сундук полон" end
	local it = EX.read_item( e )
	if not it then return false, "Этот предмет нельзя сохранить" end
	p.stash[#p.stash+1] = it
	EX.remove_carried( player, e )
	EX.save()
	return true
end

-- все заклинания из сумки - в сундук
function EX.store_cards( player )
	for _, e in ipairs( EX.carried( player ).cards ) do
		local ok, err = EX.store( player, e )
		if not ok then return false, err end
	end
	EX.sort_stash()
	return true
end

-- посохи, зелья и прочее, затем заклинания по имени
function EX.sort_stash()
	local rank, keys = { wand = 1, potion = 2, pouch = 2, item = 2, card = 3 }, {}
	for _, it in ipairs( EX.profile().stash ) do keys[it] = ( rank[it.kind] or 2 ) .. EX.item_name( it ) end
	table.sort( EX.profile().stash, function( a, b ) return keys[a] < keys[b] end )
end

-- создаёт предмет и кладёт игроку в инвентарь
function EX.give( player, it )
	local c = EX.carried( player )
	if it.kind == "wand" and #c.wands >= 4 then return false, "Нет места: уже 4 посоха" end
	if it.kind == "card" and #c.cards >= 16 then return false, "Нет места для заклинаний" end
	if it.kind ~= "wand" and it.kind ~= "card" and #c.items >= 4 then return false, "Нет места: уже 4 предмета" end
	local x, y = EntityGetTransform( player )
	local e = EX.make_item( it, x, y )
	if not e then return false, "Предмет из отключённого мода" end
	GamePickUpInventoryItem( player, e, false )
	EX.refresh( player )
	return true
end

function EX.take( player, index )
	local p = EX.profile()
	local it = p.stash[index]
	if not it then return false end
	local ok, err = EX.give( player, it )
	if not ok then return false, err end
	table.remove( p.stash, index )
	EX.save()
	return true
end

-- всё, что лежит на полу базы, перед вылазкой убираем в сундук: мир будет создан заново
function EX.sweep_floor( force ) -- force: не смотреть на размер сундука
	local B, p, lost = EX.BASE, EX.profile(), 0
	local list, seen = EntityGetInRadius( B.x, B.y - 50, 320 ), {}
	for _, e in ipairs( EntityGetInRadius( B.x - 512, B.y - 50, 320 ) ) do list[#list+1] = e end -- крыло с убежищем
	for _, e in ipairs( list ) do
		local again = seen[e]
		seen[e] = true
		if not again and EntityGetRootEntity( e ) == e and EntityGetIsAlive( e ) and not EntityHasTag( e, "ex_base" )
			and EntityGetFirstComponentIncludingDisabled( e, "ItemComponent" ) and not EntityHasTag( e, "gold_nugget" ) then
			local it = ( force or #p.stash < EX.stash_size() ) and EX.read_item( e )
			if it then p.stash[#p.stash+1] = it; EntityKill( e ) else lost = lost + 1 end
		end
	end
	EX.save()
	return lost
end

------------------------------------------------------------------ начать сначала
-- Прежний профиль не удаляется, а откладывается под отдельным ключом; вернуть его можно на базе.
local PREV = KEY .. "_prev"

function EX.has_previous()
	local raw = ModSettingGet( PREV )
	return type( raw ) == "string" and raw ~= ""
end

-- next_profile заменяет текущий профиль; всё, что при игроке и на полу, уходит в сундук старого
local function switch_profile( player, next_profile )
	local old = EX.profile()
	EX.sweep_floor( true )
	local c = EX.carried( player )
	for _, list in ipairs( { c.wands, c.items, c.cards } ) do
		for _, e in ipairs( list ) do
			local it = EX.read_item( e )
			if it then old.stash[#old.stash+1] = it; GameKillInventoryItem( player, e ) end
		end
	end
	old.gold = EX.get_gold( player )
	local s = EX.serialize( old )
	ModSettingSet( PREV, s )
	ModSettingSetNextValue( PREV, s, false )
	profile = next_profile
	EX.save()
	EX.refresh( player )
	EX.set_gold( player, profile.gold )
	EX.sync_perks( player )
	EX.set_health( player, true )
end

function EX.start_over( player )
	switch_profile( player, fresh() )
	EX.S( "KIT", 1 ) -- стартовый набор выдаст tick_base, когда старые вещи точно исчезнут
end

-- прежний и нынешний прогресс меняются местами, поэтому это тоже можно отменить
function EX.restore_previous( player )
	local p = EX.has_previous() and EX.deserialize( ModSettingGet( PREV ) )
	if type( p ) ~= "table" then return false, "Прежний прогресс не найден" end
	switch_profile( player, upgrade( p ) )
	return true, "Прежний прогресс вернулся, вещи лежат в сундуке"
end
