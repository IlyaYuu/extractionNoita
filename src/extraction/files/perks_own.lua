-- Собственные перки режима. Сами эффекты - там, где они работают: loot.lua, raid.lua, events.lua, ui.lua.
local I, O = "mods/extraction/files/ui/", EX.OWN
EX.OWN_PERKS = {
	EX_COMPASS = { ui_name = "Чутьё", ui_icon = I .. "p_compass.png", ui_description = "Стрелки и расстояние до всех целей: хранилище, могила, события, ещё не найденные тайники. Без него с самого начала видны только выходы, а остальное - когда подойдёшь близко." },
	EX_ESCAPE = { ui_name = "Аварийный выход", ui_icon = I .. "p_escape.png", ui_description = "Когда здоровья остаётся меньше пятой части, портал сам забирает тебя на базу со всеми вещами. Золото из этой вылазки пропадает, перк тратится. От удара, который убивает сразу, не спасёт." },
	EX_LUCK = { ui_name = "Нюх на заклинания", ui_icon = I .. "p_luck.png", ui_description = "Враги роняют заклинания вдвое чаще, а в каждом тайнике на одно заклинание больше." },
	EX_REGEN = { ui_name = "Живучесть", ui_icon = I .. "p_regen.png", ui_description = "В вылазке здоровье понемногу восстанавливается: 12 HP в минуту." },
	EX_GUARD = { ui_name = "Слабое место", ui_icon = I .. "p_guard.png", ui_description = "У стражей хранилищ и у босса на треть меньше здоровья." },
	EX_QUICK = { ui_name = "Быстрый портал", ui_icon = I .. "p_quick.png", ui_description = "" },
	EX_QUIET = { ui_name = "Тихий шаг", ui_icon = I .. "p_quiet.png", ui_description = "Тревога начинается в полтора раза позже, охотник тоже." },
	EX_PICK = { ui_name = "Отмычка", ui_icon = I .. "p_pick.png", ui_description = "Раз за вылазку открывает запертый тайник без ключа." },
}
for id, d in pairs( EX.OWN_PERKS ) do d.id = id end
local function numbers() EX.OWN_PERKS.EX_QUICK.ui_description = TF( "Эвакуация занимает {1} секунд вместо {2}.", O.quick_time, EX.RAID.extract_time ) end
EX.on_lang[#EX.on_lang+1] = numbers
numbers()

function EX.has_perk( id )
	for _, a in ipairs( EX.profile().perks ) do if a.id == id then return true end end
	return false
end

-- раз в секунду в вылазке; true - вылазка закончилась
function EX.tick_own_perks( player, t )
	local dm = EntityGetFirstComponentIncludingDisabled( player, "DamageModelComponent" )
	if not dm then return end
	if EX.has_perk( "EX_REGEN" ) and t % O.regen_every == 0 then
		local hp = ComponentGetValue2( dm, "hp" )
		if hp > 0 then ComponentSetValue2( dm, "hp", math.min( ComponentGetValue2( dm, "max_hp" ), hp + O.regen_hp ) ) end
	end
end

-- каждый кадр: удар может пройти в любой момент
function EX.tick_escape( player )
	if not EX.has_perk( "EX_ESCAPE" ) then return false end
	local dm = EntityGetFirstComponentIncludingDisabled( player, "DamageModelComponent" )
	local hp, max = dm and ComponentGetValue2( dm, "hp" ) or 1, dm and ComponentGetValue2( dm, "max_hp" ) or 1
	if hp <= 0 or hp >= max * O.escape_at then return false end
	local p = EX.profile()
	for i, a in ipairs( p.perks ) do if a.id == "EX_ESCAPE" then table.remove( p.perks, i ); break end end
	EX.set_gold( player, 0 )
	EX.S( "ESCAPED", 1 )
	EX.extract( player )
	GamePrintImportant( "Аварийный выход", "Портал вытащил тебя в последний момент" )
	return true
end

-- чужие моды могут разрешить правку посохов где угодно; в этом режиме она только на базе
function EX.forbid_wand_edit( player )
	if not EX.NO_WAND_EDIT then return end
	for _, e in ipairs( EntityGetAllChildren( player ) or {} ) do
		for _, c in ipairs( EntityGetComponentIncludingDisabled( e, "GameEffectComponent" ) or {} ) do
			if ComponentGetValue2( c, "effect" ) == "EDIT_WANDS_EVERYWHERE" then ComponentSetValue2( c, "frames", 1 ); EntityKill( e ) end
		end
		local ui = EntityGetFirstComponentIncludingDisabled( e, "UIIconComponent" )
		if ui and string.find( ComponentGetValue2( ui, "icon_sprite_file" ), "edit_wands_everywhere", 1, true ) then EntityKill( e ) end
	end
end
