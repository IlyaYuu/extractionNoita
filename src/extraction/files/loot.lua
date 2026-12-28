-- Лут вылазки. Посохи создаёт сама игра (алтари, сундуки, враги), поэтому не правим её списки,
-- а перехватываем готовый посох, лежащий в мире: он рассыпается на заклинания.
local SEEN = "ex_seen" -- посох уже проверен или был у игрока

-- условие текущей вылазки (пустая таблица, если его нет)
function EX.cond() return EX.CONDS[GlobalsGetValue( "EX_COND", "" )] or {} end
-- настройки вылазки с учётом условия
-- действует ли перк; читается из Globals, поэтому годится и скриптам врагов
function EX.perk_on( id ) return string.find( "," .. GlobalsGetValue( "EX_PERKS_ON", "" ) .. ",", "," .. id .. ",", 1, true ) ~= nil end

function EX.raid_cfg() return setmetatable( {}, { __index = function( _, k )
	local r = EX.cond().raid
	local v = r and r[k] or EX.RAID[k]
	if k == "extract_time" then
		if EX.perk_on( "EX_QUICK" ) then v = math.min( v, EX.OWN.quick_time ) end
		return math.max( 6, v - EX.ANCHOR * EX.hide_level( "anchor" ) )
	end
	if k == "danger_after" or k == "hunter_after" then
		if EX.perk_on( "EX_QUIET" ) then v = math.floor( v * EX.OWN.quiet_mul ) end
		return EX.sooner( v )
	end
	return v
end } ) end

-- глубина текущей вылазки: 0 - обычная сложность
function EX.depth() return tonumber( GlobalsGetValue( "EX_DEPTH", "0" ) ) or 0 end

-- случайное открытое заклинание уровня lo..hi; skip - таблица id, которые не нужны
function EX.random_spell( lo, hi, skip )
	for _ = 1, 30 do
		local id = GetRandomAction( Random( 1, 1000000 ), Random( 1, 1000000 ), Random( lo, hi ), 0 )
		local a = EX.action( id )
		if a and EX.unlocked( a ) and not ( skip and skip[id] ) then return id, a end
	end
end

-- n обычных заклинаний зоны
function EX.drop_spells( z, x, y, n )
	local c = EX.cond()
	local add = c.lvl_add or 0
	n = n * ( c.loot_mul or 1 )
	for i = 1, n do
		local id = EX.random_spell( math.min( 6, z.spells[1] + add ), math.min( 6, z.spells[2] + add ) )
		if id then CreateItemActionEntity( id, x + ( i - ( n + 1 ) / 2 ) * 14, y ) end
	end
end

-- уровень сильного заклинания с учётом условия и глубины
function EX.strong_lvl( l ) return math.min( 10, l + ( EX.cond().lvl_add or 0 ) + EX.depth() * EX.DEPTH.lvl ) end
function EX.drop_strong( l, x, y )
	local id = EX.spell_of_level( EX.strong_lvl( l ) )
	if id then CreateItemActionEntity( id, x, y ) end
end

function EX.drop_wand( z, x, y )
	local kind = Random( 1, 100 ) <= 50 and "wand_unshuffle_0" or "wand_level_0"
	local e = EntityLoad( "data/entities/items/" .. kind .. z.wand_level .. ".xml", x, y )
	EntityAddTag( e, SEEN )
	return e
end

function EX.drop_key( x, y ) EntityLoad( "mods/extraction/files/entities/key.xml", x, y ) end

function EX.drop_cache( z, x, y )
	local L = EX.LOOT
	EX.drop_spells( z, x - 25, y, L.cache_spells + ( EX.perk_on( "EX_LUCK" ) and EX.OWN.luck_cache or 0 ) + ( EX.boon( "keen" ) and 1 or 0 ) )
	EX.drop_strong( z.cache_lvl, x, y - 14 )
	EntityLoad( "data/entities/items/pickup/chest_random.xml", x + 25, y )
	if Random( 1, 100 ) <= L.cache_wand_chance then EX.drop_wand( z, x + 50, y ) end
end

-- страж хранилища или босс: здоровье из настроек, прибавка за глубину, скрипт смерти
local function set_hp( e, hp )
	local dm = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" )
	if not dm then return end
	ComponentSetValue2( dm, "max_hp", hp )
	ComponentSetValue2( dm, "hp", hp )
end
local function hp_mul() return 1 + EX.depth() * EX.DEPTH.enemy_hp end
local function guard_mul() return EX.perk_on( "EX_GUARD" ) and EX.OWN.guard_hp or 1 end

function EX.spawn_guard( z, x, y )
	local e = EntityLoad( z.guard.file, x, y - 25 )
	set_hp( e, z.guard.hp * hp_mul() * guard_mul() )
	if z.guard.blood then
		local dm = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" )
		ComponentSetValue2( dm, "blood_material", z.guard.blood )
		local ex = EntityGetFirstComponentIncludingDisabled( e, "ExplodeOnDamageComponent" )
		if ex then EntityRemoveComponent( e, ex ) end
	end
	local ai = z.guard.ai and EntityGetFirstComponentIncludingDisabled( e, "AnimalAIComponent" )
	if ai then
		for k, v in pairs( z.guard.ai ) do ComponentSetValue2( ai, k, v ) end
		ComponentSetValue2( ai, "attack_ranged_frames_between", z.guard.shot_every )
	end
	EntityAddTag( e, "ex_guard" )
	EntityAddComponent2( e, "HealthBarComponent", {} )
	EntityAddComponent2( e, "LightComponent", { radius = 120, r = 255, g = 60, b = 60 } )
	EntityAddComponent2( e, "LuaComponent", { script_death = "mods/extraction/files/vault_death.lua", execute_every_n_frame = -1 } )
	return e
end

function EX.spawn_boss( z, x, y )
	local e = EntityLoad( "data/entities/animals/boss_limbs/ex_boss.xml", x, y ) -- копия без записи в прогресс игры (init.lua)
	set_hp( e, z.boss.hp * hp_mul() * guard_mul() )
	EntityAddTag( e, "ex_guard" )
	return e
end

function EX.open_vault( z, x, y )
	local L, n = EX.LOOT, EX.cond().vault_mul or 1
	for i = 1, n do EX.drop_strong( z.vault_lvl, x + ( i - ( n + 1 ) / 2 ) * 20, y - 20 ) end
	EX.drop_spells( z, x, y, L.vault_spells * n )
	if Random( 1, 100 ) <= L.vault_wand_chance * n then EX.drop_wand( z, x + 60, y ) end
	if Random( 1, 100 ) <= EX.KEYS.guard_chance then EX.drop_key( x - 60, y - 6 ) end
end

local function mark_enemies( x, y )
	for _, e in ipairs( EntityGetInRadiusWithTag( x, y, 500, "enemy" ) ) do
		if not EntityHasTag( e, SEEN ) then
			EntityAddTag( e, SEEN )
			if EX.depth() > 0 and not EntityHasTag( e, "ex_guard" ) then
				local dm = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" )
				if dm then set_hp( e, ComponentGetValue2( dm, "max_hp" ) * hp_mul() ) end
			end
			EntityAddComponent2( e, "LuaComponent", { script_death = "mods/extraction/files/enemy_death.lua", execute_every_n_frame = -1 } )
		end
	end
end

function EX.tick_loot( player )
	local f = GameGetFrameNum()
	if f % 10 ~= 0 then return end
	local L, z = EX.LOOT, EX.zone()
	for _, e in ipairs( EX.carried( player ).wands ) do
		if not EntityHasTag( e, SEEN ) then EntityAddTag( e, SEEN ) end
	end
	for _, e in ipairs( EntityGetWithTag( "wand" ) ) do
		if not EntityHasTag( e, SEEN ) and EntityGetRootEntity( e ) == e
			and EntityGetFirstComponentIncludingDisabled( e, "AbilityComponent" )
			and EntityGetFirstComponentIncludingDisabled( e, "ItemComponent" )
			and not EntityGetFirstComponentIncludingDisabled( e, "ItemCostComponent" ) then
			local x, y = EntityGetTransform( e )
			SetRandomSeed( x + f, y + e )
			EntityKill( e )
			if Random( 1, 100 ) <= L.wand_chance then
				EX.drop_wand( z, x, y )
			else
				EX.drop_spells( z, x, y, Random( L.spells_min, L.spells_max ) )
			end
		end
	end
	if f % 30 == 0 then
		local x, y = EntityGetTransform( player )
		mark_enemies( x, y )
	end
end
