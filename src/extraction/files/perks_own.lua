local I, O = "mods/extraction/files/ui/", EX.OWN
EX.OWN_PERKS = {
	EX_COMPASS = { ui_name = "Intuition", ui_icon = I .. "p_compass.png", ui_description = "Arrows and distances to every target: the vault, your grave, events, caches not yet found. Without it only the exits are visible from the start, and the rest appears when you get close." },
	EX_ESCAPE = { ui_name = "Emergency exit", ui_icon = I .. "p_escape.png", ui_description = "When your health drops below a fifth, the portal takes you back to base with all your items. The gold from this raid is lost and the perk is spent. It won't save you from a hit that kills outright." },
	EX_LUCK = { ui_name = "Nose for spells", ui_icon = I .. "p_luck.png", ui_description = "Enemies drop spells twice as often, and every cache holds one more spell." },
	EX_REGEN = { ui_name = "Vitality", ui_icon = I .. "p_regen.png", ui_description = "Health slowly regenerates during a raid: 12 HP per minute." },
	EX_GUARD = { ui_name = "Weak spot", ui_icon = I .. "p_guard.png", ui_description = "Vault guards and the boss have a third less health." },
	EX_QUICK = { ui_name = "Quick portal", ui_icon = I .. "p_quick.png", ui_description = "" },
	EX_QUIET = { ui_name = "Quiet step", ui_icon = I .. "p_quiet.png", ui_description = "The alarm starts one and a half times later, and so does the hunter." },
	EX_PICK = { ui_name = "Lockpick", ui_icon = I .. "p_pick.png", ui_description = "Opens a locked cache without a key once per raid." },
}
for id, d in pairs( EX.OWN_PERKS ) do d.id = id end
local function numbers() EX.OWN_PERKS.EX_QUICK.ui_description = TF( "Extraction takes {1} seconds instead of {2}.", O.quick_time, EX.RAID.extract_time ) end
EX.on_lang[#EX.on_lang+1] = numbers
numbers()

function EX.has_perk( id )
	for _, a in ipairs( EX.profile().perks ) do if a.id == id then return true end end
	return false
end

function EX.tick_own_perks( player, t )
	local dm = EntityGetFirstComponentIncludingDisabled( player, "DamageModelComponent" )
	if not dm then return end
	if EX.has_perk( "EX_REGEN" ) and t % O.regen_every == 0 then
		local hp = ComponentGetValue2( dm, "hp" )
		if hp > 0 then ComponentSetValue2( dm, "hp", math.min( ComponentGetValue2( dm, "max_hp" ), hp + O.regen_hp ) ) end
	end
end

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
	GamePrintImportant( "Emergency exit", "The portal pulled you out at the last moment" )
	return true
end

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
