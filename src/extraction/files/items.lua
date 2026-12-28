-- Превращает предметы игрока в таблицы и обратно.
dofile_once( "mods/extraction/files/action_index.lua" )

local action_by_id = setmetatable( {}, { __index = function( _, id ) return EX.action( id ) end } )

local function T( s ) return GameTextGetTranslatedOrNot( s or "" ) end
local function first( e, name, tag )
	if tag then return EntityGetFirstComponentIncludingDisabled( e, name, tag ) end
	return EntityGetFirstComponentIncludingDisabled( e, name )
end

local GUN = { "actions_per_round", "reload_time", "deck_capacity", "shuffle_deck_when_empty" }
local GUNACTION = { "fire_rate_wait", "spread_degrees", "speed_multiplier" }
local ABILITY = { "ui_name", "sprite_file", "mana", "mana_max", "mana_charge_speed" }
local ITEM = { "item_name", "always_use_item_name_in_ui", "is_frozen", "uses_remaining", "ui_sprite" }

-- заклинания стартового набора ничего не стоят, иначе золото можно добывать новыми играми
function EX.mark_free( e )
	EntityAddComponent2( e, "VariableStorageComponent", { name = "ex_free" } )
end
local function find_mark( e, name )
	for _, c in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do
		if ComponentGetValue2( c, "name" ) == name then return c end
	end
end
local function is_free( e ) return find_mark( e, "ex_free" ) and true or nil end

-- страховка посоха - тоже отметка на нём, поэтому переживает сундук и сохранение
function EX.is_insured( e ) return find_mark( e, "ex_ins" ) and true or nil end
function EX.set_insured( e, on )
	local c = find_mark( e, "ex_ins" )
	if on and not c then EntityAddComponent2( e, "VariableStorageComponent", { name = "ex_ins" } )
	elseif c and not on then EntityRemoveComponent( e, c ) end
end

local function read_card( e )
	local ac, ic = first( e, "ItemActionComponent" ), first( e, "ItemComponent" )
	if not ac or not ic then return nil end
	local sx, sy = ComponentGetValue2( ic, "inventory_slot" )
	return {
		kind = "card", id = ComponentGetValue2( ac, "action_id" ),
		uses = ComponentGetValue2( ic, "uses_remaining" ),
		perm = ComponentGetValue2( ic, "permanently_attached" ),
		frozen = ComponentGetValue2( ic, "is_frozen" ), sx = sx, sy = sy,
		free = is_free( e ),
	}
end

local function read_wand( e )
	local ab, ic = first( e, "AbilityComponent" ), first( e, "ItemComponent" )
	if not ab or not ic then return nil end
	local w = { kind = "wand", ab = {}, gun = {}, ga = {}, item = {}, cards = {}, ins = EX.is_insured( e ) }
	for _, k in ipairs( ABILITY ) do w.ab[k] = ComponentGetValue2( ab, k ) end
	for _, k in ipairs( GUN ) do w.gun[k] = ComponentObjectGetValue2( ab, "gun_config", k ) end
	for _, k in ipairs( GUNACTION ) do w.ga[k] = ComponentObjectGetValue2( ab, "gunaction_config", k ) end
	for _, k in ipairs( ITEM ) do w.item[k] = ComponentGetValue2( ic, k ) end
	local sp = first( e, "SpriteComponent", "item" )
	if sp then
		w.sprite = ComponentGetValue2( sp, "image_file" )
		w.ox, w.oy = ComponentGetValue2( sp, "offset_x" ), ComponentGetValue2( sp, "offset_y" )
	end
	local hs = first( e, "HotspotComponent", "shoot_pos" )
	if hs then w.tx, w.ty = ComponentGetValue2( hs, "offset" ) end
	for _, c in ipairs( EntityGetAllChildren( e ) or {} ) do
		local card = read_card( c )
		if card then w.cards[#w.cards+1] = card end
	end
	return w
end

local function read_container( e )
	local inv = first( e, "MaterialInventoryComponent" )
	if not inv then return nil end
	local p = { kind = EntityHasTag( e, "powder_stash" ) and "pouch" or "potion", mats = {}, barrel = 1000 }
	-- индекс в count_per_material_type = id материала; в Lua массив начинается с 1
	for i, n in ipairs( ComponentGetValue2( inv, "count_per_material_type" ) or {} ) do
		if n > 0 then p.mats[CellFactory_GetName( i - 1 )] = n end
	end
	local sucker = first( e, "MaterialSuckerComponent" )
	if sucker then p.barrel = ComponentGetValue2( sucker, "barrel_size" ) end
	local ic = first( e, "ItemComponent" )
	if ic then p.ui_sprite = ComponentGetValue2( ic, "ui_sprite" ) end
	return p
end

-- nil = предмет сохранить нельзя
function EX.read_item( e )
	if EntityHasTag( e, "wand" ) then return read_wand( e ) end
	if first( e, "ItemActionComponent" ) then return read_card( e ) end
	if EntityHasTag( e, "potion" ) or EntityHasTag( e, "powder_stash" ) then return read_container( e ) end
	local ic = first( e, "ItemComponent" )
	local file = EntityGetFilename( e ) or ""
	if ic and string.sub( file, 1, 5 ) == "data/" and ModDoesFileExist( file ) then
		return { kind = "item", file = file, name = ComponentGetValue2( ic, "item_name" ), ui_sprite = ComponentGetValue2( ic, "ui_sprite" ) }
	end
	return nil
end

local function make_card( c, x, y )
	if not action_by_id[c.id] then return nil end -- заклинание из отключённого мода
	local e = CreateItemActionEntity( c.id, x, y )
	if not e or e == 0 then return nil end
	local ic = first( e, "ItemComponent" )
	if ic then
		ComponentSetValue2( ic, "uses_remaining", c.uses or -1 )
		ComponentSetValue2( ic, "permanently_attached", c.perm or false )
		ComponentSetValue2( ic, "is_frozen", c.frozen or false )
	end
	if c.free then EX.mark_free( e ) end
	return e
end

-- кладёт карты в посох
function EX.fill_wand( e, cards, x, y )
	for _, c in ipairs( cards ) do
		local card = make_card( c, x, y )
		if card then
			EntityAddChild( e, card )
			EntitySetComponentsWithTagEnabled( card, "enabled_in_world", false )
			local cic = first( card, "ItemComponent" )
			if cic then ComponentSetValue2( cic, "inventory_slot", c.sx or 0, c.sy or 0 ) end
		end
	end
end

local function make_wand( w, x, y )
	local e = EntityLoad( "mods/extraction/files/entities/wand.xml", x, y )
	local ab, ic = first( e, "AbilityComponent" ), first( e, "ItemComponent" )
	for k, v in pairs( w.ab ) do ComponentSetValue2( ab, k, v ) end
	for k, v in pairs( w.gun ) do ComponentObjectSetValue2( ab, "gun_config", k, v ) end
	for k, v in pairs( w.ga ) do ComponentObjectSetValue2( ab, "gunaction_config", k, v ) end
	for k, v in pairs( w.item ) do ComponentSetValue2( ic, k, v ) end
	local sp = first( e, "SpriteComponent", "item" )
	if sp and w.sprite then
		ComponentSetValue2( sp, "image_file", w.sprite )
		ComponentSetValue2( sp, "offset_x", w.ox or 0 )
		ComponentSetValue2( sp, "offset_y", w.oy or 0 )
		EntityRefreshSprite( e, sp )
	end
	local hs = first( e, "HotspotComponent", "shoot_pos" )
	if hs and w.tx then ComponentSetValue2( hs, "offset", w.tx, w.ty ) end
	EX.fill_wand( e, w.cards, x, y )
	if w.ins then EX.set_insured( e, true ) end
	return e
end

local function make_container( p, x, y )
	local file = p.kind == "pouch" and "data/entities/items/pickup/powder_stash.xml" or "data/entities/items/pickup/potion_empty.xml"
	local e = EntityLoad( file, x, y )
	local sucker = first( e, "MaterialSuckerComponent" )
	if sucker then ComponentSetValue2( sucker, "barrel_size", p.barrel or 1000 ) end
	RemoveMaterialInventoryMaterial( e )
	for m, n in pairs( p.mats ) do AddMaterialInventoryMaterial( e, m, n ) end
	return e
end

-- всё ли, из чего состоит предмет, есть в этой игре: мод с заклинанием или жидкостью могли выключить
function EX.can_make( it )
	if it.kind == "card" then return EX.action( it.id ) ~= nil end
	for _, c in ipairs( it.cards or {} ) do if not EX.action( c.id ) then return false end end
	for m in pairs( it.mats or {} ) do if CellFactory_GetType( m ) < 0 then return false end end
	return true
end

-- nil = создать нельзя; тогда предмет надо оставить там, где он лежит, иначе он пропадёт
function EX.make_item( it, x, y )
	if not EX.can_make( it ) then return nil end
	if it.kind == "wand" then return make_wand( it, x, y ) end
	if it.kind == "card" then return make_card( it, x, y ) end
	if it.kind == "potion" or it.kind == "pouch" then return make_container( it, x, y ) end
	if it.kind == "item" and ModDoesFileExist( it.file ) then return EntityLoad( it.file, x, y ) end
	return nil
end

-------------------------------------------------------------- описание для интерфейса

local function main_material( it )
	local best, n = nil, -1
	for m, c in pairs( it.mats ) do if c > n then best, n = m, c end end
	return best
end

function EX.item_name( it )
	if it.kind == "wand" then
		if it.item.item_name == "Последний довод" then return TR( it.item.item_name ) end
		return TF( "Посох {1} сл. / {2} закл.", it.gun.deck_capacity, #it.cards )
	elseif it.kind == "card" then
		local a = action_by_id[it.id]
		local s = a and T( a.name ) or it.id
		if it.uses and it.uses >= 0 then s = s .. " (" .. it.uses .. ")" end
		return s
	elseif it.kind == "potion" or it.kind == "pouch" then
		local m = main_material( it )
		local label = it.kind == "pouch" and "Мешочек: " or "Зелье: "
		return TR( label ) .. ( m and T( CellFactory_GetUIName( CellFactory_GetType( m ) ) ) or TR( "пусто" ) )
	end
	return T( it.name )
end

function EX.item_desc( it )
	if it.kind == "wand" then
		local names = {}
		for _, c in ipairs( it.cards ) do
			local a = action_by_id[c.id]
			names[#names+1] = ( c.perm and "*" or "" ) .. ( a and T( a.name ) or c.id )
		end
		return string.format( TR( "Мана %d (+%d/с), задержка %.2f с, перезарядка %.2f с, %s\n%s" ),
			it.ab.mana_max, it.ab.mana_charge_speed, it.ga.fire_rate_wait / 60, it.gun.reload_time / 60,
			it.gun.shuffle_deck_when_empty and TR( "вперемешку" ) or TR( "по порядку" ), table.concat( names, ", " ) ) .. ( it.ins and "\n" .. TR( "Застрахован на одну вылазку" ) or "" )
	elseif it.kind == "card" then
		local a = action_by_id[it.id]
		return a and TF( "Уровень {1}\n{2}", EX.spell_level( it.id ), T( a.description ) ) or ""
	elseif it.kind == "potion" or it.kind == "pouch" then
		local parts = {}
		for m, n in pairs( it.mats ) do parts[#parts+1] = T( CellFactory_GetUIName( CellFactory_GetType( m ) ) ) .. " " .. math.floor( n / 10 ) .. "%" end
		return table.concat( parts, ", " )
	end
	return ""
end

function EX.item_icon( it )
	if it.kind == "wand" then return it.ab.sprite_file end
	if it.kind == "card" then local a = action_by_id[it.id]; return a and a.sprite end
	if it.kind == "pouch" then return "data/items_gfx/material_pouch.png" end
	if it.kind == "potion" then return "data/items_gfx/potion.png" end
	return it.ui_sprite
end

-- Полная стоимость предмета. Покупка и продажа считаются от неё (config.lua).
local function card_value( c )
	if c.free then return 0 end
	local a = action_by_id[c.id]
	local v = a and tonumber( a.price ) or 50
	local max = a and tonumber( a.max_uses ) or 0
	if max > 0 and c.uses and c.uses >= 0 then v = v * math.min( 1, c.uses / max ) end -- потраченные заряды дешевле
	if c.perm then v = v * 1.5 end -- "всегда колдует"
	return v
end

local function clamp( v, a, b ) return math.max( a, math.min( b, v ) ) end

function EX.item_value( it )
	if it.kind == "card" then return card_value( it ) end
	if it.kind == "wand" then
		local v, name = 0, it.item.item_name
		if name ~= "default_gun" and name ~= "bomb_wand" then -- сам стартовый посох бесплатный
			v = it.gun.deck_capacity * 25 + it.ab.mana_max * 0.35 + it.ab.mana_charge_speed * 0.5
				+ clamp( 30 - it.ga.fire_rate_wait, 0, 40 ) * 3 + clamp( 60 - it.gun.reload_time, 0, 70 ) * 1.5
			if not it.gun.shuffle_deck_when_empty then v = v * 1.5 end
		end
		for _, c in ipairs( it.cards ) do v = v + card_value( c ) end
		return v
	end
	if it.kind == "potion" and it.mats.water then return 0 end
	if it.kind == "potion" and not next( it.mats ) then return 4 end -- пустая фляга: 1 золото, иначе её выгодно наливать и продавать
	return 70
end

function EX.item_price( it ) return math.floor( EX.item_value( it ) * EX.SELL_FACTOR * ( EX.boon( "haggle" ) and EX.HAGGLE.sell or 1 ) ) end
