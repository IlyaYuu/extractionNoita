EX.BOONS = {
	perk_slot = { name = "Extra slot", desc = "you can hold one more perk" },
	haggle = { name = "Special price", desc = "the trader's goods are 15% cheaper, and he pays more" },
	insure = { name = "Insurer's trust", desc = "wand insurance costs half as much" },
	gravekeeper = { name = "Gravekeeper", desc = "a new death doesn't erase the grave: items pile up in it" },
	keen = { name = "Keen eye", desc = "one more spell in every cache" },
	breath = { name = "Second wind", desc = "descending deeper heals 60% of health instead of 30%" },
}

EX.QUEST_WANDS = {
	last = {
		kind = "wand",
		ab = { ui_name = "Last Argument", sprite_file = "data/items_gfx/wands/custom/good_02.xml", mana = 600, mana_max = 600, mana_charge_speed = 220 },
		gun = { actions_per_round = 1, reload_time = 15, deck_capacity = 11, shuffle_deck_when_empty = false },
		ga = { fire_rate_wait = 6, spread_degrees = 0, speed_multiplier = 1 },
		item = { item_name = "Last Argument", always_use_item_name_in_ui = true, is_frozen = false, uses_remaining = -1, ui_sprite = "" },
		cards = { { kind = "card", id = "CRITICAL_HIT", uses = -1, perm = true, frozen = false, sx = 0, sy = 0 } },
		sprite = "data/items_gfx/wands/custom/good_02.xml", ox = 0, oy = 0, tx = 15, ty = -0.5,
	},
}

local function gold( n ) return { t = "gold", n = n } end
local function keys( n ) return { t = "keys", n = n } end
local function spell( l ) return { t = "spell", lvl = l } end
local function perk( id ) return { t = "perk", id = id } end
local function boon( id ) return { t = "boon", id = id } end

EX.QUESTS = {
	{
		id = "trader", name = "Dealer", icon = "q_trader",
		done = "We're even, you and I, and not badly at that. From now on every trader has a special price for you.",
		steps = {
			{ goal = { t = "gold", n = 500 }, reward = { gold( 300 ) },
				text = "I need people who carry gold, not lose it. Bring some coins out of the mines as a trial, and we'll talk business." },
			{ goal = { t = "bought", n = 1 }, reward = { keys( 2 ), gold( 200 ) },
				text = "My nephew wanders the dungeons with a tray. Buy anything from him, so the family won't starve." },
			{ goal = { t = "sell", n = 8 }, reward = { perk( "EX_LUCK" ) },
				text = "The shop is getting empty. Bring me spells, any spells, as long as they fetch coins. The nose for them will come by itself." },
			{ goal = { t = "order", n = 3 }, reward = { spell( 8 ) },
				text = "The order board doesn't like to stand idle. Close a few jobs from it, and I'll pull something rare from under the counter." },
			{ goal = { t = "gold", n = 1000, one = true }, reward = { boon( "haggle" ), gold( 800 ) },
				text = "Now for real: a thousand gold in a single run. Do it, and we'll be partners, not customers." },
		},
	},
	{
		id = "alchemist", name = "Alchemist", icon = "q_alchemist",
		done = "The lab is in order, the reagents don't explode. Almost. Drop by for advice, I don't sleep anyway.",
		steps = {
			{ goal = { t = "build", id = "alchemy", n = 1 }, reward = { gold( 200 ), spell( 4 ) },
				text = "Without a flask I'm not an alchemist, just someone in glasses. Set up alchemy in the hideout, and we'll get to work." },
			{ goal = { t = "brew", n = 2 }, reward = { gold( 400 ), keys( 1 ) },
				text = "Theory is worth nothing without vials. Brew me a couple of potions, and try not to breathe over the cauldron." },
			{ goal = { t = "bring", cat = "fire", n = 2 }, reward = { perk( "EX_REGEN" ), gold( 200 ) },
				text = "I'm short of heat. Bring fire spells: I'll draw the flame out of them and give you some vitality." },
			{ goal = { t = "merge", n = 4 }, reward = { spell( 8 ), gold( 400 ) },
				text = "Three weak spells turn into one strong spell. Repeat it a few times, I need the notes." },
			{ goal = { t = "build", id = "alchemy", n = 3 }, reward = { boon( "keen" ), spell( 9 ) },
				text = "My dream: alchemy of the highest level. See it through, and I'll teach you to see what the caches hide." },
		},
	},
	{
		id = "hunter", name = "Old hunter", icon = "q_hunter",
		done = "The Master of the Lair is dead, and you still breathe. I have nothing left to teach you. Take the wand and don't shame it.",
		steps = {
			{ goal = { t = "kills", zone = 1, n = 40 }, reward = { gold( 300 ) },
				text = "Let's start small. Shoot some slimes and miners in the upper mines, and I'll see if you're worth the trouble." },
			{ goal = { t = "guards", n = 2 }, reward = { perk( "EX_GUARD" ), gold( 200 ) },
				text = "Anyone can hunt small fry. Now for big game: the vault guards. Find their weak spot." },
			{ goal = { t = "cond", n = 2 }, reward = { spell( 7 ), keys( 1 ) },
				text = "Darkness and the horde show who is a real hunter. Return from a raid with a bad condition, and more than once." },
			{ goal = { t = "kills", min = 4, n = 60 }, reward = { boon( "perk_slot" ) },
				text = "The laboratory and the temple don't forgive mistakes. Show me who is the hunter there and who is the prey." },
			{ goal = { t = "bosses", n = 1 }, reward = { { t = "wand", id = "last" }, gold( 1000 ) },
				text = "In the Lair sits the one who keeps me from leaving the camp. Kill it and return. Then I'll give you my wand." },
		},
	},
	{
		id = "mapper", name = "Cartographer", icon = "q_mapper",
		done = "The map is finished to the very bottom. No blank spots left, and that even makes me a little sad.",
		steps = {
			{ goal = { t = "extract", z = 1, n = 2 }, reward = { keys( 2 ), gold( 200 ) },
				text = "I need eyes down there. Go and come back, twice. Tell me where there was a floor and where there was a hole." },
			{ goal = { t = "locked", n = 1 }, reward = { boon( "gravekeeper" ) },
				text = "A locked cache is marked on the map with a cross. Open at least one, I've already given you the keys." },
			{ goal = { t = "descents", n = 1 }, reward = { boon( "breath" ) },
				text = "The map ends where the first level ends. Don't leave through the portal, descend deeper and come back." },
			{ goal = { t = "events", n = 1 }, reward = { spell( 8 ), keys( 2 ) },
				text = "Sometimes someone screams down there, or a rock falls from the sky. Save the wounded or reach the meteorite." },
			{ goal = { t = "depth", n = 1 }, reward = { boon( "insure" ), spell( 10 ) },
				text = "There are places deeper than all my maps. Descend until the zones run out, come back, and I'll write your name in the corner of the map." },
		},
	},
}
