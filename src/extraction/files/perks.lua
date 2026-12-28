-- Временные перки. Источник правды - профиль: p.perks = { { id, left }, ... }.
-- На игроке они помечены тегом ex_perk, поэтому чужие перки (из других модов) не трогаем.
dofile_once( "data/scripts/perks/perk.lua" )

local TAG = "ex_perk"
local cfg_by_id = {}
for _, c in ipairs( EX.PERKS.list ) do cfg_by_id[c.id] = c end
do -- перки других модов: берём те, что умеют сниматься; значки у них лежат в папке мода
	local skip = {}
	for _, id in ipairs( EX.PERKS.skip ) do skip[id] = true end
	for _, d in ipairs( perk_list ) do
		local clean = d.func_remove or not d.func
		if not cfg_by_id[d.id] and not skip[d.id] and clean and not d.one_off_effect and string.sub( d.ui_icon or "", 1, 5 ) == "mods/" then
			local c = { id = d.id, price = EX.PERKS.other_price }
			cfg_by_id[d.id] = c
			table.insert( EX.PERKS.list, c )
		end
	end
end

function EX.perk_data( id )
	if EX.OWN_PERKS[id] then return EX.OWN_PERKS[id] end
	for _, d in ipairs( perk_list ) do if d.id == id then return d end end
end

function EX.active_perk( id )
	for i, a in ipairs( EX.profile().perks ) do if a.id == id then return a, i end end
end

-- множитель здоровья от перков (их собственные функции max_hp мы перезаписываем)
function EX.perk_hp( hp )
	local fix
	for _, a in ipairs( EX.profile().perks ) do
		local c = cfg_by_id[a.id]
		if c and c.hp_mul then hp = hp * c.hp_mul end
		if c and c.hp_fix then fix = c.hp_fix end
	end
	return fix or hp
end

local function set( list )
	local r = {}
	for _, v in ipairs( list or {} ) do r[v] = true end
	return r
end

local function pickup_flag( id ) return get_perk_picked_flag_name( id ) end

local function apply( player, id )
	local kids, comps = set( EntityGetAllChildren( player ) ), set( EntityGetAllComponents( player ) )
	local d = EX.perk_data( id )
	if EX.OWN_PERKS[id] then
		local ui = EntityCreateNew( "" )
		EntityAddComponent2( ui, "UIIconComponent", { name = d.ui_name, description = d.ui_description, icon_sprite_file = d.ui_icon } )
		EntityAddChild( player, ui )
		EntityAddTag( ui, TAG )
		return
	end
	-- Повторяет perk_pickup из игры. Её саму не зовём: её подменяют моды (gkbrkn_noita),
	-- и она открывает перк в прогрессе игры, а купленный на базе открывать не должен.
	for _, name in ipairs( { d.game_effect or "", d.game_effect2 or "" } ) do
		if name ~= "" then
			local c = GetGameEffectLoadTo( player, name, true )
			if c then ComponentSetValue2( c, "frames", -1 ) end
		end
	end
	if d.particle_effect then
		EntityAddChild( player, EntityLoad( "data/entities/particles/perks/" .. d.particle_effect .. ".xml" ) )
	end
	GameAddFlagRun( pickup_flag( id ) )
	GlobalsSetValue( pickup_flag( id ) .. "_PICKUP_COUNT", "1" )
	if d.func then d.func( 0, player, id, 1 ) end
	local ui = EntityCreateNew( "" )
	EntityAddComponent2( ui, "UIIconComponent", { name = d.ui_name, description = d.ui_description, icon_sprite_file = d.ui_icon } )
	EntityAddChild( player, ui )
	for _, e in ipairs( EntityGetAllChildren( player ) or {} ) do if not kids[e] then EntityAddTag( e, TAG ) end end
	for _, c in ipairs( EntityGetAllComponents( player ) ) do if not comps[c] then ComponentAddTag( c, TAG ) end end
end

local function strip( player, ids )
	-- сначала собственная отмена перка: ей нужны компоненты, которые мы уберём ниже
	for _, id in ipairs( ids ) do
		local d = not EX.OWN_PERKS[id] and EX.perk_data( id )
		if d and d.func_remove then d.func_remove( player ) end
	end
	for _, e in ipairs( EntityGetAllChildren( player ) or {} ) do
		if EntityHasTag( e, TAG ) then
			local ge = EntityGetFirstComponentIncludingDisabled( e, "GameEffectComponent" )
			if ge then ComponentSetValue2( ge, "frames", 1 ) end
			EntityKill( e )
		end
	end
	for _, c in ipairs( EntityGetAllComponents( player ) ) do
		if ComponentHasTag( c, TAG ) then EntityRemoveComponent( player, c ) end
	end
	for _, id in ipairs( ids ) do
		GameRemoveFlagRun( pickup_flag( id ) )
		GlobalsSetValue( pickup_flag( id ) .. "_PICKUP_COUNT", "0" )
	end
end

-- приводит игрока в соответствие с профилем; EX_PERKS_ON - что наложено сейчас в этом забеге
function EX.sync_perks( player )
	local want = {}
	for _, a in ipairs( EX.profile().perks ) do
		if EX.perk_data( a.id ) and cfg_by_id[a.id] then want[#want+1] = a.id end
	end
	local on = EX.G( "PERKS_ON" )
	local key = table.concat( want, "," )
	if key == on then return end
	local old = {}
	for id in string.gmatch( on, "[^,]+" ) do old[#old+1] = id end
	local halo = GlobalsGetValue( "PLAYER_HALO_LEVEL", "0" )
	strip( player, old )
	for _, id in ipairs( want ) do apply( player, id ) end
	GlobalsSetValue( "PLAYER_HALO_LEVEL", halo )
	EX.S( "PERKS_ON", key )
	EX.set_health( player, true )
end

-- можно ли купить; причина отказа вторым значением
function EX.perk_slots() return EX.PERKS.max_active + ( EX.boon( "perk_slot" ) and 1 or 0 ) end
function EX.perk_offer( id )
	local a = EX.active_perk( id )
	if a then
		if a.left >= EX.PERKS.raids then return false, "Уже действует" end
		return true
	end
	if GameHasFlagRun( pickup_flag( id ) ) then return false, "Уже есть от другого мода" end
	if #EX.profile().perks >= EX.perk_slots() then return false, TF( "Больше {1} перков сразу нельзя", EX.perk_slots() ) end
	return true
end

function EX.buy_perk( player, id )
	local ok, err = EX.perk_offer( id )
	if not ok then return false, err end
	ok, err = EX.pay( player, cfg_by_id[id].price )
	if not ok then return false, err end
	local p, a = EX.profile(), EX.active_perk( id )
	if a then a.left = EX.PERKS.raids else p.perks[#p.perks+1] = { id = id, left = EX.PERKS.raids } end
	EX.save()
	EX.sync_perks( player )
	return true
end

-- после удачной вылазки: минус одна, закончившиеся убираем. Возвращает имена закончившихся.
function EX.spend_perks()
	local p, keep, gone = EX.profile(), {}, {}
	for _, a in ipairs( p.perks ) do
		a.left = a.left - 1
		if a.left > 0 then keep[#keep+1] = a
		else local d = EX.perk_data( a.id ); gone[#gone+1] = d and GameTextGetTranslatedOrNot( d.ui_name ) or a.id end
	end
	p.perks = keep
	return gone
end
