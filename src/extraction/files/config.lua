EX = EX or {}

EX.BASE = {
	x = 256, y = 3380,
	spawn_x = 236,
	x0 = 0, y0 = 3172, x1 = 512, y1 = 3454,
	bench_x = 78, stash_x = 124, merge_x = 170, upgrade_x = 214,
	perks_x = 258, trader_x = 304, orders_x = 350, portal_x = 402, floor_y = 3388,
}

EX.RAID = {
	extract_time   = 25,
	extract_radius = 90,
	extract_wave_every = 6,
	exits  = 2,
	caches = 3,
	vaults = 1,
	danger_after = 300,
	danger_every = 50,
	danger_warn = 60,
	hunter_after = 600,
	hunter_every = 180,
	max_enemies_near = 14,
	wave_near = 220, wave_far = 320,
	safe_start = 320,
}

EX.ANCHOR = 2

EX.STASH = { slots = 40, slots_per_level = 10, max_level = 5, price = 250 }
EX.HEALTH = { base = 4, per_level = 0.4, max_level = 10, price = 200 }
EX.SELL_FACTOR = 0.25
EX.HAGGLE = { buy = 0.85, sell = 1.2 }
EX.SHOP = {
	wands = 1, spells = 6,
	markup = 1.5,
	wand_markup = 1.5,
	reroll_price = 100,
	buyback = 8,
	unshuffle_chance = 35,
	tiers = { { lo = 1, hi = 2 }, { lo = 2, hi = 3 }, { lo = 3, hi = 5 }, { lo = 4, hi = 6 }, { lo = 5, hi = 6 } },
}

EX.LOOT = {
	wand_chance = 2,
	cache_wand_chance = 6,
	spells_min = 1, spells_max = 2,
	cache_spells = 3,
	enemy_chance = 6,
	vault_spells = 3,
	vault_wand_chance = 10,
}

EX.BENCH = {
	{ id = "slots", name = "Spell slots", icon = "icon_gun_capacity", add = 1, max = 16, a = 0, b = 40 },
	{ id = "mana", name = "Max mana", icon = "icon_mana_max", add = 50, max = 1000, a = 40, b = 0.6 },
	{ id = "charge", name = "Mana recharge per second", icon = "icon_mana_charge_speed", add = 20, max = 500, a = 60, b = 0.8 },
	{ id = "delay", name = "Delay between shots", icon = "icon_fire_rate_wait", add = -2, max = 0, a = 400, b = -20, min_price = 100 },
	{ id = "reload", name = "Recharge time", icon = "icon_gun_reload_time", add = -4, max = 4, a = 400, b = -7, min_price = 100 },
	{ id = "order", name = "Spell order", icon = "icon_gun_shuffle", price = 500 },
}

EX.PERKS = {
	raids = 3, max_active = 4,
	other_price = 300,
	list = {
		{ id = "EX_ESCAPE", price = 800, own = true },
		{ id = "EX_COMPASS", price = 500, own = true },
		{ id = "EX_LUCK", price = 450, own = true },
		{ id = "EX_REGEN", price = 400, own = true },
		{ id = "EX_GUARD", price = 350, own = true },
		{ id = "EX_QUICK", price = 300, own = true },
		{ id = "EX_QUIET", price = 300, own = true },
		{ id = "EX_PICK", price = 200, own = true },
		{ id = "SAVING_GRACE", price = 700 },
		{ id = "SHIELD", price = 600 },
		{ id = "EXTRA_HP", price = 500, hp_mul = 1.5 },
		{ id = "PROJECTILE_REPULSION", price = 500 },
		{ id = "PROTECTION_EXPLOSION", price = 450 },
		{ id = "VAMPIRISM", price = 400, hp_mul = 0.75 },
		{ id = "INVISIBILITY", price = 400 },
		{ id = "PROTECTION_FIRE", price = 350 },
		{ id = "STAINLESS_ARMOUR", price = 300 },
		{ id = "PROTECTION_MELEE", price = 250 },
		{ id = "PROTECTION_RADIOACTIVITY", price = 200 },
		{ id = "TELEPORTITIS_DODGE", price = 200 },
		{ id = "PROTECTION_ELECTRICITY", price = 150 },
		{ id = "REPELLING_CAPE", price = 80 },
		{ id = "BREATH_UNDERWATER", price = 60 },
		{ id = "PROJECTILE_HOMING", price = 500 },
		{ id = "GLASS_CANNON", price = 400, hp_fix = 2 },
		{ id = "CRITICAL_HIT", price = 350 },
		{ id = "PERSONAL_LASER", price = 300 },
		{ id = "MANA_FROM_KILLS", price = 300 },
		{ id = "LOW_HP_DAMAGE_BOOST", price = 250 },
		{ id = "FAST_PROJECTILES", price = 150 },
		{ id = "BOUNCE", price = 120 },
		{ id = "LASER_AIM", price = 100 },
		{ id = "LOWER_SPREAD", price = 100 },
		{ id = "STRONG_KICK", price = 80 },
		{ id = "EXTRA_MONEY", price = 450 },
		{ id = "REMOVE_FOG_OF_WAR", price = 400 },
		{ id = "HOVER_BOOST", price = 300 },
		{ id = "MOVEMENT_FASTER", price = 250 },
		{ id = "FASTER_LEVITATION", price = 250 },
		{ id = "RADAR_ENEMY", price = 150 },
		{ id = "ITEM_RADAR", price = 150 },
		{ id = "ATTRACT_ITEMS", price = 120 },
		{ id = "TELEKINESIS", price = 100 },
		{ id = "WAND_RADAR", price = 60 },
		{ id = "GKBRKN_EXTRA_PROJECTILE", price = 600 },
		{ id = "GKBRKN_RAPID_FIRE", price = 550 },
		{ id = "GKBRKN_MANA_RECOVERY", price = 500 },
		{ id = "GKBRKN_FRAGILE_EGO", price = 450 },
		{ id = "GKBRKN_INVINCIBILITY_FRAMES", price = 450 },
		{ id = "GKBRKN_SPELL_EFFICIENCY", price = 400 },
		{ id = "GKBRKN_INTANGIBILITY_FRAMES", price = 400 },
		{ id = "GKBRKN_RESILIENCE", price = 400 },
		{ id = "GKBRKN_MULTICAST", price = 350 },
		{ id = "GKBRKN_PROTAGONIST", price = 350 },
		{ id = "GKBRKN_MANA_EFFICIENCY", price = 300 },
		{ id = "GKBRKN_BARRAGE", price = 300 },
		{ id = "GKBRKN_MEGACAST", price = 300 },
		{ id = "GKBRKN_MAGIC_FOCUS", price = 250 },
		{ id = "GKBRKN_DEMOLITIONIST", price = 250 },
		{ id = "GKBRKN_HYPER_CASTING", price = 200 },
		{ id = "GKBRKN_QUEUE_CASTING", price = 200 },
		{ id = "GKBRKN_SHORT_TEMPER", price = 150 },
		{ id = "GKBRKN_KNOCKBACK_IMMUNITY", price = 150 },
		{ id = "GKBRKN_SWAPPER", price = 100 },
		{ id = "GKBRKN_MAGIC_LIGHT", price = 100 },
		{ id = "GKBRKN_LEAD_BOOTS", price = 60 },
		{ id = "GKBRKN_DISINTEGRATE_CORPSES", price = 40 },
	},
	skip = { "EDIT_WANDS_EVERYWHERE", "GKBRKN_DIPLOMATIC_IMMUNITY", "GKBRKN_THRIFTY_SHOPPER", "GKBRKN_WANDSMITH", "GKBRKN_MANA_MASTERY", "GKBRKN_HEALTHIER_HEART", "GKBRKN_LIVING_WAND", "GKBRKN_BLOOD_MAGIC", "GKBRKN_GOLDEN_BLOOD", "GKBRKN_POLY_TO_ACID" },
}
EX.OWN = {
	quick_time = 12,
	quiet_mul = 1.5,
	luck_mul = 2, luck_cache = 1,
	regen_every = 5, regen_hp = 0.04,
	guard_hp = 0.65,
	escape_at = 0.2,
	hear = 500,
}
EX.NO_WAND_EDIT = true

EX.COND_CHANCE = 60
EX.CONDS = {
	dark = { name = "Darkness", desc = "you can barely see, but there are twice as many spells", dark = true, loot_mul = 2 },
	horde = { name = "Horde", desc = "the alarm starts after a minute, but enemies drop spells three times as often", enemy_mul = 3, raid = { danger_after = 60, danger_every = 35 } },
	hunt = { name = "Hunter nearby", desc = "the hunter comes after 90 seconds, but the vault holds a double reward", vault_mul = 2, raid = { hunter_after = 90 } },
	fragile = { name = "Fragility", desc = "half the health, but spells are one level higher", hp_mul = 0.5, lvl_add = 1 },
	rich = { name = "Gold vein", desc = "gold you carry out is doubled, but the alarm starts after 2.5 minutes", gold_mul = 2, raid = { danger_after = 150 } },
	collapse = { name = "Cave-in", desc = "only one exit, but five caches", raid = { exits = 1, caches = 5 } },
}
EX.COND_LIST = { "dark", "horde", "hunt", "fragile", "rich", "collapse" }

EX.MERGE = { count = 3 }

EX.ORDERS = {
	slots = 3, replace_price = 50, spell_chance = 40, spell_lvl = 4,
	zone_mul = { 1, 1.5, 2, 2.5, 3, 3.5 },
	list = {
		{ t = "bring", gold = 100 },
		{ t = "fast", gold = 200, n = { 240 } },
		{ t = "kills", gold = 200, n = { 20, 25, 30, 35 } },
		{ t = "loot", gold = 200, n = { 200, 350, 500, 700, 900 } },
		{ t = "vault", gold = 350 },
		{ t = "cond", gold = 250 },
	},
	cats = {
		fire = { name = "fire spells", n = 2, ids = { "FIRE", "LAVA", "BURN", "TORCH", "FLAME" } },
		electric = { name = "electric spells", n = 1, ids = { "ELECTR", "LIGHTNING", "THUNDER" } },
		blast = { name = "explosive spells", n = 2, ids = { "EXPLOS", "BOMB", "DYNAMITE", "GRENADE", "ROCKET" } },
		poison = { name = "poison or acid spells", n = 1, ids = { "POISON", "ACID", "TOXIC" } },
		modifier = { name = "modifier spells", n = 4, type = "ACTION_TYPE_MODIFIER" },
		static = { name = "static spells", n = 3, type = "ACTION_TYPE_STATIC_PROJECTILE" },
	},
	cat_list = { "fire", "electric", "blast", "poison", "modifier", "static" },
}

EX.DEPTH = { max = 5, enemy_hp = 0.4, enemy_loot = 0.25, gold = 0.2, lvl = 1 }

EX.INSURE = { part = 0.15, min = 50 }
EX.BLUEPRINTS = { max = 6 }

EX.KEYS = {
	enemy_chance = 2, guard_chance = 50,
	site_chance = 75,
	strong = 2, spells = 3, wand_chance = 12, gold = 2,
}

EX.EVENT_CHANCE = 65
EX.EVENTS = {
	list = { "trader", "wounded", "meteor" },
	trader = { spells = 3, key = 150, heal = 80, strong = 1 },
	wounded = { gold = 200 },
	meteor = { from = 60, to = 150, lasts = 120, rain = 8, spells = 3, gold = 2 },
}

EX.COLLECTION = {
	{ n = 15, gold = 200 }, { n = 30, spell = 5 }, { n = 50, keys = 2 }, { n = 75, gold = 600 },
	{ n = 100, spell = 7 }, { n = 130, keys = 3 }, { n = 165, spell = 9 }, { n = 200, gold = 2000 }, { n = 250, spell = 10 },
}

local A = "data/entities/animals/"

EX.ZONES = {
	{
		id = "mines", name = "The Mines", fee = 0, color = 0xFFD57917,
		cx0 = 5, cy0 = 18, cx1 = 10, cy1 = 21, wand_level = 2, spells = { 0, 2 }, cache_lvl = 4, vault_lvl = 5,
		guard = { file = A.."giantshooter.xml", hp = 8, blood = "slime_green",
			ai = {
				attack_ranged_enabled = true, attack_ranged_entity_file = "data/entities/projectiles/radioactive_blob.xml",
				attack_ranged_entity_count_min = 1, attack_ranged_entity_count_max = 2, attack_ranged_min_distance = 0, attack_ranged_max_distance = 260, attack_ranged_offset_y = -8, attack_ranged_predict = true,
				attack_dash_enabled = true, attack_dash_distance = 90, attack_dash_damage = 0.4, attack_dash_frames_between = 150,
				attack_melee_enabled = true, attack_melee_damage_min = 0.25, attack_melee_damage_max = 0.4, attack_melee_frames_between = 60,
				creature_detection_range_x = 400, creature_detection_range_y = 400, aggressiveness_min = 100, sense_creatures = true, needs_food = false,
			}, shot_every = 60 },
		enemies = { A.."zombie_weak.xml", A.."miner_weak.xml", A.."shotgunner_weak.xml", A.."slimeshooter_weak.xml" },
		wave = 2,
	},
	{
		id = "snow", name = "Snowy Depths", fee = 200, color = 0xFF1775D5,
		cx0 = 18, cy0 = 18, cx1 = 23, cy1 = 21, wand_level = 3, spells = { 1, 4 }, cache_lvl = 5, vault_lvl = 7,
		guard = { file = A.."spearbot.xml", hp = 12 },
		enemies = { A.."miner.xml", A.."shotgunner.xml", A.."scavenger_smg.xml", A.."scavenger_grenade.xml", A.."sniper.xml" },
		wave = 3,
	},
	{
		id = "jungle", name = "Underground Jungle", fee = 600, color = 0xFF808000,
		cx0 = 47, cy0 = 18, cx1 = 52, cy1 = 21, wand_level = 5, spells = { 3, 6 }, cache_lvl = 6, vault_lvl = 9,
		guard = { file = A.."necrobot.xml", hp = 20 },
		enemies = { A.."rainforest/scavenger_smg.xml", A.."rainforest/scavenger_poison.xml", A.."rainforest/scavenger_grenade.xml", A.."rainforest/flamer.xml", A.."rainforest/coward.xml" },
		wave = 3,
	},
	{
		id = "lab", name = "The Laboratory", fee = 900, color = 0xFF008000,
		cx0 = 57, cy0 = 18, cx1 = 62, cy1 = 21, wand_level = 5, spells = { 4, 6 }, cache_lvl = 7, vault_lvl = 9,
		guard = { file = A.."thundermage_big.xml", hp = 28 },
		enemies = { A.."vault/scavenger_smg.xml", A.."vault/scavenger_grenade.xml", A.."vault/sniper.xml", A.."vault/flamer.xml", A.."vault/lasershooter.xml" },
		wave = 4,
	},
	{
		id = "temple", name = "Temple of the Art", fee = 1300, color = 0xFF786C42,
		cx0 = 26, cy0 = 18, cx1 = 31, cy1 = 21, wand_level = 6, spells = { 5, 6 }, cache_lvl = 8, vault_lvl = 10,
		guard = { file = A.."enlightened_alchemist.xml", hp = 36 },
		enemies = { A.."crypt/skullrat.xml", A.."crypt/skullfly.xml", A.."crypt/wizard_dark.xml", A.."crypt/tentacler_small.xml", A.."crypt/barfer.xml" },
		wave = 4,
	},
	{
		id = "arena", name = "The Lair", fee = 1500, arena = { x = 512, y = 8192, w = 1024, h = 420 },
		wand_level = 6, spells = { 5, 6 }, cache_lvl = 9, vault_lvl = 10,
		boss = { hp = 40 },
		enemies = { A.."crypt/skullrat.xml", A.."crypt/skullfly.xml" },
		wave = 2,
	},
}
EX.HUNTER = A .. "necromancer_shop.xml"

function EX.at( list, i ) return list[math.max( 1, math.min( i, #list ) )] end

function EX.zone_rect( z )
	if z.arena then local a = z.arena; return a.x, a.y, a.x + a.w, a.y + a.h end
	return ( z.cx0 - 35 ) * 512, ( z.cy0 - 14 ) * 512, ( z.cx1 - 34 ) * 512, ( z.cy1 - 13 ) * 512
end
