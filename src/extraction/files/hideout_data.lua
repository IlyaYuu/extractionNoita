EX.HIDE = {
	floor_y = 3388,
	min_time = 90,
	bottle_price = 30,
	reroll_price = 60,
	flask = 1000,
	kinds = 12,
	tank = { 1000, 2000, 4000 },
	spells = { { n = 2, lvl = 2 }, { n = 3, lvl = 4 }, { n = 3, lvl = 6 } },
	forge = { shifts = { 3, 2, 1 }, cap = { 1, 2, 3 } },
	scribe = { lvl = { 2, 4, 6 }, cap = { 1, 2, 2 } },
	mine = { gold = { 40, 90, 160 }, cap = 3 },
	alchemy = { add = { 200, 300, 400 }, list = { "water", "blood", "slime", "oil", "alcohol" } },
	order = { "alchemy", "forge", "scribe", "lookout", "mine", "anchor" },
}

EX.HIDE.mods = {
	alchemy = {
		name = "Alchemy laboratory", short = "Alchemy", x = -92, color = { 110, 235, 120 }, price = { 400, 1000, 1900 },
		about = "Pour flasks into the tank and brew potions from them. After raids, simple liquids drip into the tank.",
		effect = {
			"Tank: 1000 of each liquid, 4 recipes, +200 liquid per shift",
			"Tank: 2000 each, 5 more recipes, +300 per shift",
			"Tank: 4000 each, healing potion and ambrosia, +400 per shift",
		},
	},
	forge = {
		name = "Key forge", short = "Forge", x = -157, color = { 255, 140, 60 }, price = { 350, 900, 1800 },
		about = "Forges keys for locked caches while you are out raiding.",
		effect = { "1 key per 3 shifts, shelf holds 1", "1 key per 2 shifts, shelf holds 2", "1 key per shift, shelf holds 3" },
	},
	scribe = {
		name = "Scriptorium", short = "Scriptorium", x = -222, color = { 180, 130, 255 }, price = { 400, 1000, 2000 },
		about = "Copies scrolls: prepares a random spell every shift.",
		effect = { "Level 2 spell per shift, holds 1", "Level 4 spell per shift, holds 2", "Level 6 spell per shift, holds 2" },
	},
	lookout = {
		name = "Scout post", short = "Scout post", x = -290, color = { 100, 180, 255 }, price = { 300, 800, 1600 },
		about = "Scouts watch the zones and show you the way.",
		effect = { "You can change the condition of an open zone for 60 gold", "Also: the nearest cache is always visible", "Also: the vault is always visible" },
	},
	mine = {
		name = "Mine", short = "Mine", x = -355, color = { 255, 210, 90 }, price = { 450, 1100, 2100 },
		about = "Digs gold while you are out raiding. The further the zone, the more gold.",
		effect = { "40 gold per shift (stores 3 shifts)", "90 gold per shift (stores 3 shifts)", "160 gold per shift (stores 3 shifts)" },
	},
	anchor = {
		name = "Portal anchor", short = "Anchor", x = -420, color = { 110, 240, 255 }, price = { 300, 850, 1700 },
		about = "Strengthens the link to the base: the portal takes you home faster.",
		effect = { "Extraction is 2 s faster", "Extraction is 4 s faster", "Extraction is 6 s faster" },
	},
}

EX.HIDE.recipes = {
	{ id = "speed", level = 1, name = "Potion of speed", out = "magic_liquid_movement_faster", need = { water = 1000, oil = 500 }, gold = 40,
		desc = "Drink: you run noticeably faster." },
	{ id = "levity", level = 1, name = "Potion of levitation", out = "magic_liquid_faster_levitation", need = { water = 500, alcohol = 1000 }, gold = 40,
		desc = "Drink: you levitate faster." },
	{ id = "berserk", level = 1, name = "Berserker potion", out = "magic_liquid_berserk", need = { blood = 1000, alcohol = 500 }, gold = 60,
		desc = "Drink: your projectiles hit much harder, and so do explosions. Careful." },
	{ id = "blink", level = 1, name = "Unstable teleport", out = "magic_liquid_unstable_teleportation", need = { radioactive_liquid = 1000, water = 500 }, gold = 40,
		desc = "Drink: a few short random jumps. Handy when you are cornered." },
	{ id = "mana", level = 2, name = "Mana potion", out = "magic_liquid_mana_regeneration", need = { water = 1500, radioactive_liquid = 1000, alcohol = 500 }, gold = 150,
		desc = "Drink: wand mana recharges much faster." },
	{ id = "invis", level = 2, name = "Potion of invisibility", out = "magic_liquid_invisibility", need = { oil = 1500, blood = 1000 }, gold = 160,
		desc = "Drink: enemies don't see you until you shoot." },
	{ id = "charm", level = 2, name = "Charm potion", out = "magic_liquid_charm", need = { blood = 1500, oil = 500 }, gold = 120,
		desc = "Splash an enemy: it will take your side." },
	{ id = "swift", level = 2, name = "Potion of flight", out = "magic_liquid_faster_levitation_and_movement", need = { alcohol = 1000, oil = 1000, water = 1000 }, gold = 200,
		desc = "Drink or douse yourself: both running and levitation get faster." },
	{ id = "acid", level = 2, name = "Acid", out = "acid", need = { radioactive_liquid = 1500, alcohol = 500 }, gold = 100,
		desc = "Eats through rock and enemies. Don't drink it or spill it on yourself." },
	{ id = "ambrosia", level = 3, name = "Ambrosia", out = "magic_liquid_protection_all", need = { blood = 1500, lava = 1000, oil = 1500 }, gold = 400,
		desc = "Drink or douse yourself: almost invulnerable for a while." },
	{ id = "heal", level = 3, name = "Healing potion", out = "magic_liquid_hp_regeneration", need = { blood = 2000, acid = 1000, alcohol = 1000 }, gold = 600, amount = 300,
		desc = "Drink: restores health. The flask isn't full, this potion is rare." },
}

EX.HIDE.where = {
	water = "water: found in every zone",
	blood = "blood: from enemies, especially miners and soldiers",
	oil = "oil: The Mines and Snowy Depths",
	alcohol = "whiskey: in The Mines",
	radioactive_liquid = "toxic sludge: The Mines and the Jungle",
	acid = "acid: The Laboratory, or brew your own",
	lava = "lava: Temple of the Art",
	slime = "slime: from flasks you find and after raids",
}

EX.HIDE.names = {
	water = "water", blood = "blood", slime = "slime", oil = "oil", alcohol = "whiskey", radioactive_liquid = "toxic sludge", acid = "acid", lava = "lava",
	urine = "urine", honey = "honey", blood_fungi = "fungus blood", blood_worm = "worm blood", blood_cold = "freezing blood",
	magic_liquid_hp_regeneration = "healing potion", magic_liquid_protection_all = "ambrosia", magic_liquid_mana_regeneration = "mana potion",
	magic_liquid_berserk = "berserker potion", magic_liquid_invisibility = "potion of invisibility", magic_liquid_movement_faster = "potion of speed",
	magic_liquid_faster_levitation = "potion of levitation", magic_liquid_faster_levitation_and_movement = "potion of flight",
	magic_liquid_teleportation = "liquid teleport", magic_liquid_unstable_teleportation = "unstable teleport", magic_liquid_charm = "charm potion",
	magic_liquid_polymorph = "polymorph potion", magic_liquid_worm_attractor = "worm bait",
}

EX.HIDE.colors = {
	water = { 0.35, 0.55, 0.85 }, blood = { 0.72, 0.08, 0.08 }, slime = { 0.85, 0.45, 0.65 }, oil = { 0.42, 0.34, 0.24 }, alcohol = { 0.80, 0.95, 0.85 },
	radioactive_liquid = { 0.35, 1, 0.20 }, acid = { 0.75, 1, 0.10 }, lava = { 1, 0.45, 0 }, urine = { 0.95, 0.85, 0.15 }, honey = { 0.95, 0.70, 0.20 },
	blood_fungi = { 0.95, 0.40, 0.65 }, blood_worm = { 0.80, 0.72, 0.05 }, blood_cold = { 0.30, 0.45, 0.80 },
	magic_liquid_hp_regeneration = { 0.55, 1, 0.45 }, magic_liquid_protection_all = { 0.95, 0.62, 0.20 }, magic_liquid_mana_regeneration = { 0.10, 1, 0.90 },
	magic_liquid_berserk = { 1, 0.42, 0.42 }, magic_liquid_invisibility = { 0.30, 0.45, 0.80 }, magic_liquid_movement_faster = { 0.76, 0.86, 0.64 },
	magic_liquid_faster_levitation = { 0.85, 1, 0.92 }, magic_liquid_faster_levitation_and_movement = { 0.78, 0.97, 0.40 },
	magic_liquid_teleportation = { 0.50, 1, 0.92 }, magic_liquid_unstable_teleportation = { 0.05, 0.75, 0.90 }, magic_liquid_charm = { 0.76, 0.20, 0.34 },
	magic_liquid_polymorph = { 0.95, 0.55, 0.92 }, magic_liquid_worm_attractor = { 0.55, 0.62, 0.65 },
}
