float g_balance_pause_armor_rot;
float g_balance_pause_fuel_rot;
float g_balance_pause_health_regen;
float g_balance_pause_health_rot;
float g_fullbrightitems;
float g_pickup_shells_max;
float g_pickup_nails_max;
float g_pickup_rockets_max;
float g_pickup_cells_max;
float g_pickup_fuel_max;
float g_pickup_shells;
float g_pickup_nails;
float g_pickup_rockets;
float g_pickup_cells;
float g_pickup_fuel;
float g_ghost_items;
float g_pickup_items;
float g_pickup_nodrop;
float g_pickup_weapons_max;
float g_pickup_weapons;
float g_pickup_respawntime_weapon;
float g_pickup_respawntime_ammo;
float g_pickup_respawntime_healthsmall;
float g_pickup_respawntime_healthmedium;
float g_pickup_respawntime_healthlarge;
float g_pickup_respawntime_healthmega;
float g_pickup_respawntime_armorsmall;
float g_pickup_respawntime_armormedium;
float g_pickup_respawntime_armorbig;
float g_pickup_respawntime_armorlarge;
float g_pickup_respawntime_powerup;
float g_pickup_respawntime_mushroom;
float g_pickup_respawntimejitter_weapon;
float g_pickup_respawntimejitter_ammo;
float g_pickup_respawntimejitter_healthsmall;
float g_pickup_respawntimejitter_healthmedium;
float g_pickup_respawntimejitter_healthlarge;
float g_pickup_respawntimejitter_healthmega;
float g_pickup_respawntimejitter_armorsmall;
float g_pickup_respawntimejitter_armormedium;
float g_pickup_respawntimejitter_armorbig;
float g_pickup_respawntimejitter_armorlarge;
float g_pickup_respawntimejitter_powerup;
float g_pickup_respawntimejitter_mushroom;
float g_use_ammunition;
float g_pickup_armorsmall;
float g_pickup_armorsmall_max;
float g_pickup_armormedium;
float g_pickup_armormedium_max;
float g_pickup_armorbig;
float g_pickup_armorbig_max;
float g_pickup_armorlarge;
float g_pickup_armorlarge_max;
float g_pickup_healthsmall;
float g_pickup_healthsmall_max;
float g_pickup_healthmedium;
float g_pickup_healthmedium_max;
float g_pickup_healthlarge;
float g_pickup_healthlarge_max;
float g_pickup_healthmega;
float g_pickup_healthmega_max;
float g_pickup_fuel_jetpack;
float g_pickup_use_wait;
float g_powerup_akimbo;
float g_powerup_strength;
float g_powerup_speed;
float g_powerup_invisibility;
float g_powerup_shield;
float g_powerup_addition;
float g_balance_powerup_akimbo_time;
float g_balance_powerup_strength_time;
float g_balance_powerup_invisibility_time;
float g_balance_powerup_invincible_time;
float g_balance_powerup_speed_time;
float g_pickup_weapon_ammo_limit;
float g_pickup_dropped_lifetime;
float g_pickup_ammo_negative_is_infinite;
string sv_model_powerupstrength;
string sv_model_powerupinvincible;
string sv_model_powerupinvisibility;
string sv_model_powerupspeed;
string sv_model_ammobullets;
string sv_model_ammoshells;
string sv_model_ammocells;
string sv_model_ammorockets;
string sv_model_healthsmall;
string sv_model_healthmedium;
string sv_model_healthlarge;
string sv_model_healthmega;
string sv_model_armorsmall;
string sv_model_armormedium;
string sv_model_armorbig;
string sv_model_armorlarge;
string sv_model_mushroom;
string sv_sound_mushroom;
float sv_gameplayfix_item_ignore_nodrop;
float sv_gameplayfix_item_ignore_noimpact;
float sv_gameplayfix_keys_vanish;
float sv_item_tracecull;

void(string itemmodel, string defitemmodel, string pickupsound, float defaultrespawntime, float defaultrespawntimejitter, string itemname, float itemid, float itemflags, float(entity player, entity item) pickupevalfunc, float pickupbasevalue) item_start;

float(entity player, entity item) item_generic_pickupevalfunc {
	return item.bot_pickupbasevalue;
}

#define ITEM_RESPAWN_TICKS 10

#define ITEM_RESPAWNTIME(i)         ((i).respawntime + random_2() * (i).respawntimejitter)
	// range: respawntime - respawntimejitter .. respawntime + respawntimejitter
	// range: 10 .. respawntime + respawntimejitter

floatfield(float it) item_counter_field {
	switch (it) {
	case ITEM_SHELLS:      return ammo_shells;
	case ITEM_NAILS:       return ammo_nails;
	case ITEM_ROCKETS:     return ammo_rockets;
	case ITEM_CELLS:       return ammo_cells;
	case ITEM_HEALTH:      return health;
	case ITEM_ARMOR:       return armorvalue;
	// add more things here (health, armor)
	}
	return NULL;
}

string(float it) item_counter_field_name {
	switch (it) {
	case ITEM_SHELLS:      return "shells";
	case ITEM_NAILS:       return "nails";
	case ITEM_ROCKETS:     return "rockets";
	case ITEM_CELLS:       return "cells";
	// add more things here (health, armor)
	}
	return NULL;
}

.float max_armorvalue;

void (entity e, float mode) item_show {
	e.effects &= ~(VM_EF_ADDITIVE | VM_EF_STARDUST | VM_EF_FULLBRIGHT);
	if (mode > 0) {
		// make the item look normal, and be touchable
		e.model = e.mdl;
		e.solid = VM_SOLID_TRIGGER;
		//e.colormod = '0 0 0';
		e.alpha = 0;
		e.spawnshieldtime = 1;
	} else if (mode < 0) {
		// hide the item completely
		e.model = NULL;
		e.solid = VM_SOLID_NOT;
		//e.colormod = '0 0 0';
		e.alpha = -1;
		e.spawnshieldtime = 1;
	} else if (g_ghost_items) {
		// make the item translucent green and not touchable
		e.model = e.mdl;
		e.solid = VM_SOLID_NOT;
		//e.colormod = '0.2 1 0.2';
		e.alpha = g_ghost_items;
		e.spawnshieldtime = 1;
	} else {
		// hide the item completely
		e.model = NULL;
		e.solid = VM_SOLID_NOT;
		//e.colormod = '0 0 0';
		e.alpha = 0;
		e.spawnshieldtime = 1;
	}
	if (e.strength_finished || e.invincible_finished)
		e.effects |= VM_EF_ADDITIVE | VM_EF_FULLBRIGHT;

	if (g_fullbrightitems)
		e.effects |= VM_EF_FULLBRIGHT;

	// relink entity (because solid may have changed)
	setorigin(e, e.origin);
}

void(void) item_respawn {
	item_show(self, 1);
	if (self.items == ITEM_STRENGTH)
		sound (self, CHAN_TRIGGER, "misc/strength_respawn.wav", VOL_BASE, ATTN_NORM);	// play respawn sound
	else if (self.items == ITEM_INVINCIBLE)
		sound (self, CHAN_TRIGGER, "misc/shield_respawn.wav", VOL_BASE, ATTN_NORM);	// play respawn sound
	else
		sound (self, CHAN_TRIGGER, "misc/itemrespawn.wav", VOL_BASE, ATTN_NORM);	// play respawn sound

	setorigin (self, self.origin);
	//pointparticles(particleeffectnum("item_respawn"), self.origin + self.mins_z * '0 0 1' + '0 0 48', '0 0 0', 1);
	pointparticles(particleeffectnum("item_respawn"), self.origin + 0.5 * (self.mins + self.maxs), '0 0 0', 1);
}

void(void) item_respawn_countdown {
	if (self.count >= ITEM_RESPAWN_TICKS) {
		if (self.waypointsprite_attached)
			marker_Kill(self.waypointsprite_attached);

		item_respawn();
	} else {
		self.nextthink = time + 1;
		self.count += 1;
		if (self.count == 1) {
			plugin_ItemName = NULL;
			plugin_chain_ItemRespawnCountDown();
			switch (self.items) {
			case ITEM_STRENGTH:     plugin_ItemName = "item-strength"; plugin_ItemColor = '0 0 1'; break;
			case ITEM_INVINCIBLE:   plugin_ItemName = "item-shield"; plugin_ItemColor = '1 0 1'; break;
			case ITEM_SPEED:        plugin_ItemName = "item-speed2"; plugin_ItemColor = '1 1 0'; break;
			case ITEM_INVISIBILITY: plugin_ItemName = "item-invis2"; plugin_ItemColor = '0 1 0'; break;
			case ITEM_JETPACK:      plugin_ItemName = "item-jetpack"; plugin_ItemColor = '0.5 0.5 0.5'; break;
			case ITEM_AKIMBO:       plugin_ItemName = "item-akimbo"; plugin_ItemColor = '0 1 1'; break;
			}
			if (plugin_ItemName) {
				marker_Spawn(plugin_ItemName, 0, 0, self, '0 0 64', world, 0, self, waypointsprite_attached, TRUE);
				if (self.waypointsprite_attached) {
					marker_UpdateTeamRadar(self.waypointsprite_attached, RADARICON_POWERUP, plugin_ItemColor);
					//marker_UpdateMaxHealth(self.waypointsprite_attached, ITEM_RESPAWN_TICKS + 1);
					marker_UpdateBuildFinished(self.waypointsprite_attached, time + ITEM_RESPAWN_TICKS);
				}
			}
		}
		sound (self, CHAN_TRIGGER, "misc/itemrespawncountdown.wav", VOL_BASE, ATTN_NORM);	// play respawn sound
		if (self.waypointsprite_attached) {
			marker_Ping(self.waypointsprite_attached);
			//marker_UpdateHealth(self.waypointsprite_attached, self.count);
		}
	}
}

void(entity e, float t) item_schedule_respawn_in {
	if ((e.flags & FLAG_POWERUP) && t >= ITEM_RESPAWN_TICKS) {
		e.think = item_respawn_countdown;
		e.nextthink = time + max(0, t - ITEM_RESPAWN_TICKS);
		e.count = 0;
	} else {
		e.think = item_respawn;
		e.nextthink = time + t;
	}
}

void(entity e) item_schedule_respawn {
	if (e.respawntime < 0) {
		item_show(e, -1);
		return;
	} else if (!e.respawntime) {
		item_show(e, 1);
		return;
	}
	item_show(e, 0);
	item_schedule_respawn_in(e, ITEM_RESPAWNTIME(e));
}

void(entity e) item_schedule_initial_respawn {
	item_show(e, 0);
	item_schedule_respawn_in(e, max(0, map_starttime - time) + ITEM_RESPAWNTIME(e));
}

float(entity item, entity player, .float field_finished) item_powerup_give_to {
	if (item.field_finished) {
		if (g_powerup_addition) {
			player.field_finished = max(player.field_finished, time) + item.field_finished;
			return TRUE;
		} else if (player.field_finished + 0.5 < time + item.field_finished || !player.field_finished) {
			player.field_finished = time + item.field_finished;
			return TRUE;
		}
	}
	return FALSE;
}

float(entity item, entity player) item_give_to {
	float _switchweapon;
	float pickedup;
	float it;
	entity e = NULL;
	// if nothing happens to player, just return without taking the item
	pickedup = FALSE;
	_switchweapon = FALSE;
	if (time < map_starttime)
		return FALSE;

	if (plugin_chain_item_give_to_handle(item, player)) {
		pickedup = plugin_chain_item_give_to_picked;
		plugin_chain_item_give_to_picked = FALSE;
		_switchweapon = plugin_chain_item_give_to_switch;
		plugin_chain_item_give_to_switch = FALSE;
	} else {
		if (g_weapon_stay)
		if not(item.flags & FLAG_NO_WEAPON_STAY)
		if (item.flags & FLAG_WEAPON) {
			WEAPON_INFO_FOR_EACH(e)
				if ((e.weapons & item.weapons & player.weapons) || (e.weapons_extra & item.weapons_extra & player.weapons_extra))
					if (akimbo_weapon_give(player, e.weapon, item.netname)) {
						pickedup = TRUE;
					}
			if not(pickedup) {
				if ((player.weapons & item.weapons) || (player.weapons_extra & item.weapons_extra)) {
					if (g_weapon_stay == 2 && g_use_ammunition && str_sub(item.classname, 0, 7) != "dropped")
					if (player.ammo_shells < item.ammo_shells
							|| player.ammo_nails < item.ammo_nails
							|| player.ammo_rockets < item.ammo_rockets
							|| player.ammo_cells < item.ammo_cells) {
						player.ammo_shells = max(player.ammo_shells, item.ammo_shells);
						player.ammo_nails = max(player.ammo_nails, item.ammo_nails);
						player.ammo_rockets = max(player.ammo_rockets, item.ammo_rockets);
						player.ammo_cells = max(player.ammo_cells, item.ammo_cells);
						pickedup = TRUE;
						goto skip;
					}
					if (g_weapon_stay != 1 || str_sub(item.classname, 0, 7) != "dropped") {
						goto skip;
					}
				}
			}
		}

		// in case the player has autoswitch enabled do the following:
		// if the player is using their best weapon before items are given, they
		// probably want to switch to an even better weapon after items are given
		if (player.client_flags & CLIENT_FLAG_AUTOSWITCH)
		if (player.switchweapon == weapon_best(player))
			_switchweapon = TRUE;

		e = weapon_info(player.switchweapon);
		if not((player.weapons & e.weapons) || (player.weapons_extra & e.weapons_extra))
			_switchweapon = TRUE;

		float weapons_full = FALSE;
		float akimbo_picked = FALSE;
		if (g_pickup_weapons_max) {
			if (item.flags & FLAG_WEAPON) {
				float weapons_count = 0;
				WEAPON_INFO_FOR_EACH(e) {
					if ((player.weapons & e.weapons) || (player.weapons_extra & e.weapons_extra)) {
						if ((item.weapons & e.weapons) || (item.weapons_extra & e.weapons_extra))
						if (akimbo_weapon_give(player, e.weapon, e.netname)) {
							akimbo_picked = TRUE;
							pickedup = TRUE;
						}
						if not(weapons_full) {
							weapons_count++;
							if (weapons_count >= g_pickup_weapons_max && !akimbo_picked) {
								print_to_spec(player, PRINT_CENTER, "You can carry only {1} weapons.\nDrop extra weapons to take this one.", ftos(g_pickup_weapons_max), "", "");
								weapons_full = TRUE;
							}
						}
					}
				}
				if (weapons_full)
				if not(akimbo_picked)
					goto skip;
			}
		}
		if (item.spawnshieldtime)
		if (g_use_ammunition) {
			#define PICK_AMMO(x, maxx) \
			if (item.x) \
			if (player.x < max(maxx, item.x)) { \
				float amount = plugin_chain_item_give_factor(player, 1) * item.x; \
				if (amount < 0 && !g_pickup_ammo_negative_is_infinite) amount = 0; \
				if ((item.flags & FLAG_WEAPON) && g_pickup_weapon_ammo_limit && ((player.weapons & self.weapons) || (player.weapons_extra & self.weapons_extra))) { \
					if (player.x < amount) { \
						player.x = max(0, amount); \
						pickedup = TRUE; \
					} \
				} else { \
					player.x = min(player.x + amount, max(maxx, item.x)); \
					if (player.x < 0 && g_pickup_ammo_negative_is_infinite) player.x = 999999; \
					pickedup = TRUE; \
				} \
			}
			PICK_AMMO(ammo_shells, g_pickup_shells_max)
			PICK_AMMO(ammo_nails, g_pickup_nails_max)
			PICK_AMMO(ammo_rockets, g_pickup_rockets_max)
			PICK_AMMO(ammo_cells, g_pickup_cells_max)
			if (item.ammo_fuel)
			if (player.ammo_fuel < g_pickup_fuel_max) {
				pickedup = TRUE;
				player.ammo_fuel = min(player.ammo_fuel + item.ammo_fuel, g_pickup_fuel_max);
				player.pauserotfuel_finished = max(player.pauserotfuel_finished, time + g_balance_pause_fuel_rot);
			}
		}
		if ((item.flags & FLAG_WEAPON) && !weapons_full)
			WEAPON_INFO_FOR_EACH(e) {
				if not(item.weapons & e.weapons)
				if not(item.weapons_extra & e.weapons_extra)
					continue;

				if (!(player.weapons & e.weapons) && !(player.weapons_extra & e.weapons_extra)) {
					pickedup = TRUE;
					weapon_give(player, e.weapon, item.netname);
				} else if (akimbo_weapon_give(player, e.weapon, item.netname))
					pickedup = TRUE;
			}
		if ((it = (item.items - (item.items & player.items)) & (ITEM_FUEL_REGEN | ITEM_JETPACK | ITEM_UNLIMITED_AMMO))) {
			pickedup = TRUE;
			player.items |= it;
			if (clienttype(player) == VM_CLIENTTYPE_REAL)
				print_to(player, PRINT_INFO, "You got the ^2{1}", item.netname, "", "");
		}
		if (item.spawnshieldtime) {
			if (item_powerup_give_to(item, player, strength_finished))
				pickedup = TRUE;

			if (item_powerup_give_to(item, player, akimbo_finished))
				pickedup = TRUE;

			if (item_powerup_give_to(item, player, invincible_finished))
				pickedup = TRUE;

			if (item_powerup_give_to(item, player, speed_finished))
				pickedup = TRUE;

			if (item_powerup_give_to(item, player, invisibility_finished))
				pickedup = TRUE;

			RM_ELSE({
				if (item.health || item.armorvalue) {
					float f = plugin_chain_item_give_factor(player, 1);
					rm_heal(player, item, player, item.health * f, item.armorvalue * f, item.max_health, item.max_armorvalue,
							DEATH_RM_ITEM, (item.health ? g_balance_pause_health_rot : 0), (item.armorvalue ? g_balance_pause_armor_rot : 0), '0 0 0', '0 0 0');
					pickedup = TRUE;
				}
			}, {
				if (item.health)
				if (player.health < item.max_health) {
					pickedup = TRUE;
					player.health = min(player.health + item.health * plugin_chain_item_give_factor(player, 1), item.max_health);
					player.pauserothealth_finished = max(player.pauserothealth_finished, time + g_balance_pause_health_rot);
				}
				if (item.armorvalue)
				if (player.armorvalue < item.max_armorvalue) {
					pickedup = TRUE;
					player.armorvalue = min(player.armorvalue + item.armorvalue * plugin_chain_item_give_factor(player, 1), item.max_armorvalue);
					player.pauserotarmor_finished = max(player.pauserotarmor_finished, time + g_balance_pause_armor_rot);
				}
			})
		}
	}
	if (item.spawnshieldtime)
	if ((it = (item.items & ITEM_KEYS))) {
		if ((player.items & it) == it)
			goto skip;

		if (sv_gameplayfix_keys_vanish && item.classname != "key_share") { // share keys with other players
			entity e;
			string cn = item.classname;
			string t = item.target;
			item.classname = "key_share"; // prevent recursion
			PLAYER_FOR_EACH(e) {
				if (e != player && (!team_teams || e.team == player.team)) {
					item_give_to(item, e);
				}
			}
			item.classname = cn;
			item.target = t;
		}
		if (clienttype(player) == VM_CLIENTTYPE_REAL)
			print_to(player, PRINT_INFO, "You got the ^2{1}", item.netname, "", "");

		pickedup = TRUE;
		player.items |= it;
	}
:skip
	if (!pickedup)
		return 0;

	sound (player, CHAN_AUTO, item.noise, VOL_BASE, ATTN_NORM);
	if (_switchweapon)
		if (player.switchweapon != weapon_best(player))
			weapon_switch_force(player, weapon_best(player));

	if (item.target != "") {
		entity oldself = self;
		entity oldactivator = activator;
		self = item;
		activator = player;
		trigger_use_targets();
		self = oldself;
		activator = oldactivator;
	}
	return 1;
}

float item_touch_picked;
void(void) item_touch  {
	entity e, head;
	item_touch_picked = FALSE;
	// remove the item if it's currnetly in a NODROP brush or hits a NOIMPACT surface (such as sky)
	if (trace_fraction < 1 &&
			((((trace_dpstartcontents | trace_dphitcontents) & VM_DPCONTENTS_NODROP) && !sv_gameplayfix_item_ignore_nodrop) ||
			((trace_dphitq3surfaceflags & Q3SURFACEFLAG_NOIMPACT) && !sv_gameplayfix_item_ignore_noimpact))) {
		if (self.targetname == "") {
			remove(self);
			return;
		} else {
			self.solid = VM_SOLID_NOT;
			self.touch = NULL;
		}
	}
	if (other.classname != "player")
		return;

	if (other.deadflag)
		return;

	if (self.solid != VM_SOLID_TRIGGER)
		return;

	if (self.owner == other)
		return;

	if (!item_give_to(self, other))
		return;

	item_touch_picked = TRUE;
	pointparticles(particleeffectnum("item_pickup"), self.origin, '0 0 0', 1);
	if (str_sub(self.classname, 0, 7) == "dropped")
		remove (self);
	else if not(self.spawnshieldtime)
		return;
	else if ((self.flags & FLAG_WEAPON) && !(self.flags & FLAG_NO_WEAPON_STAY) && g_weapon_stay)
		return;
	else {
		if (self.team) {
			random_selection_init();
			for (head = world; (head = findfloat(head, team, self.team)); ) {
				if (head.existsonlyfor == self.existsonlyfor)
				if (head.flags & FLAG_ITEM) {
					item_show(head, -1);
					random_selection_add(head, 0, NULL, head.cnt, 0);
				}
			}
			e = random_selection_chosen_ent;
		} else
			e = self;

		item_schedule_respawn(e);
	}
}

entity item_team_linker;
void(void) item_find_team {
	entity e, e2;
	for (e = NULL; (e = findflags(e, flags, FLAG_ITEM)); ) {
		if (e.effects & VM_EF_NODRAW)
		if (e.team) {
			random_selection_init();
			for (e2 = e; e2; e2 = findflags(e2, flags, FLAG_ITEM)) {
				if (e2.team != e.team) continue;
				if (e2.existsonlyfor != e.existsonlyfor) continue;
				random_selection_add(e2, 0, NULL, e2.cnt, 0);
				e2.effects &= ~VM_EF_NODRAW;
				item_show(e2, -1);
				e2.state = 1;
			}
			random_selection_chosen_ent.state = 0;
			item_show(random_selection_chosen_ent, 1);
			if ((random_selection_chosen_ent.flags & FLAG_POWERUP) && !entity_per_player_entities) // do not spawn powerups initially!
				item_schedule_initial_respawn(random_selection_chosen_ent);
		}
	}
	remove(item_team_linker);
	item_team_linker = NULL;
}

void(void) item_reset {
	if (self.waypointsprite_attached)
		marker_Kill(self.waypointsprite_attached);

	item_show(self, (self.team ? (self.state ? -1 : 1) : !self.state));
	if (self.movetype == VM_MOVETYPE_NONE)
		setorigin (self, self.origin);
	else
		setorigin (self, self.spawnorigin);

	self.think = stdproc_nothing;
	self.nextthink = 0;
	if ((self.flags & FLAG_POWERUP) && !entity_per_player_entities) // do not spawn powerups initially!
		item_schedule_initial_respawn(self);
}

float(entity player, entity item) weapon_pickupevalfunc {
	float c, i, j, position;
	// See if I have it already
	if ((player.weapons & item.weapons) == item.weapons) {
		// If I can pick it up
		if (g_weapon_stay || !item.spawnshieldtime)
			c = 0;

		else if (player.ammo_cells || player.ammo_shells || player.ammo_nails || player.ammo_rockets) {
			// Skilled bots will grab more
			c = bound(0, skill / 10, 1) * 0.5;
		} else
			c = 0;
	} else
		c = 1;

	// If custom weapon priorities for bots is enabled rate most wanted weapons higher
	if (bot_custom_weapon && c) {
		entity e;
		WEAPON_INFO_FOR_EACH(e) {
			// Find weapon
			if ((e.weapons & item.weapons) != item.weapons)
			if ((e.weapons_extra & item.weapons_extra) != item.weapons_extra)
				continue;

			// Find the highest position on any range
			position = -1;
			for (j = 0; j < WEAPON_COUNT_EXTRA ; ++j){
				if (
						bot_weapons_far[j] == e.weapon ||
						bot_weapons_mid[j] == e.weapon ||
						bot_weapons_close[j] == e.weapon) {
					position = j;
					break;
				}
			}
			// Rate it
			if (position >= 0 ) {
				position = WEAPON_LAST_EXTRA - position;
				// item.bot_pickupbasevalue is overwritten here
				return (BOT_PICKUP_RATING_LOW + ( (BOT_PICKUP_RATING_HIGH - BOT_PICKUP_RATING_LOW) * (position / WEAPON_LAST_EXTRA ))) * c;
			}
		}
	}
	return item.bot_pickupbasevalue * c;
}

float(entity player, entity item) commodity_pickupevalfunc {
	float c, need_shells = FALSE, need_nails = FALSE, need_rockets = FALSE, need_cells = FALSE;
	entity wi;
	c = 0;
	// Detect needed ammo
	WEAPON_INFO_FOR_EACH(wi) {
		if not(wi.weapons & player.weapons)
		if not(wi.weapons_extra & player.weapons_extra)
			continue;

		if (wi.items & ITEM_SHELLS)
			need_shells = TRUE;
		else if (wi.items & ITEM_NAILS)
			need_nails = TRUE;
		else if (wi.items & ITEM_ROCKETS)
			need_rockets = TRUE;
		else if (wi.items & ITEM_CELLS)
			need_cells = TRUE;
	}
	// TODO: figure out if the player even has the weapon this ammo is for?
	// may not affect strategy much though...
	// find out how much more ammo/armor/health the player can hold
	if (need_shells)
	if (item.ammo_shells)
	if (player.ammo_shells < g_pickup_shells_max)
		c = c + max(0, 1 - player.ammo_shells / g_pickup_shells_max);

	if (need_nails)
	if (item.ammo_nails)
	if (player.ammo_nails < g_pickup_nails_max)
		c = c + max(0, 1 - player.ammo_nails / g_pickup_nails_max);

	if (need_rockets)
	if (item.ammo_rockets)
	if (player.ammo_rockets < g_pickup_rockets_max)
		c = c + max(0, 1 - player.ammo_rockets / g_pickup_rockets_max);

	if (need_cells)
	if (item.ammo_cells)
	if (player.ammo_cells < g_pickup_cells_max)
		c = c + max(0, 1 - player.ammo_cells / g_pickup_cells_max);

	if (item.armorvalue)
	if (player.armorvalue < item.max_armorvalue)
		c = c + max(0, 1 - player.armorvalue / item.max_armorvalue);

	if (item.health)
	if (player.health < item.max_health)
		c = c + max(0, 1 - player.health / item.max_health);

	return item.bot_pickupbasevalue * c;
}

float(void) item_customize {
	if (other.client_flags & CLIENT_FLAG_SIMPLEITEMS) {
		self.modelindex = self.modelindex_lod1;
	} else {
		self.modelindex = self.modelindex_lod0;
	}
	return TRUE;
}

void(void) item_drop_to_floor {
	trace_box(self.origin, self.mins, self.maxs, self.origin - '0 0 4096', TRACE_MOVE_NOMONSTERS, self);
	setorigin(self, trace_endpos);
	if (trace_fraction < 1 && !trace_ent) { //static surface
		self.movetype = VM_MOVETYPE_NONE;
	} else {
		self.spawnorigin = self.origin;
	}
	waypoint_spawnforitem(self);
}

void (string itemmodel, string defitemmodel, string pickupsound, float defaultrespawntime, float defaultrespawntimejitter, string itemname, float itemid, float itemflags, float(entity player, entity item) pickupevalfunc, float pickupbasevalue) item_start {
	item_start_failed = FALSE;
	if (itemmodel == "")
		itemmodel = defitemmodel;

	// is it a dropped weapon?
	if (str_sub(self.classname, 0, 7) == "dropped") {
		if (g_pickup_nodrop)
			goto item_start_fail;

		self.reset = stdproc_remove;
		// it's a dropped weapon
		self.movetype = VM_MOVETYPE_TOSS;
		if (g_pickup_dropped_lifetime > 0)
			entity_fade_setup(self, time + g_pickup_dropped_lifetime, 1);

		trace_line(self.origin, self.origin, TRACE_MOVE_NORMAL, self);
		if ((trace_dpstartcontents & VM_DPCONTENTS_NODROP) && !sv_gameplayfix_item_ignore_nodrop)
			goto item_start_fail;
	} else {
		// it's a level item
		if (!g_pickup_items || plugin_chain_ItemForbidden(self.classname))
			goto item_start_fail;

		if (team_teams) {
			if (self.notteam) {
				print("removed non-teamplay ", self.classname, "\n");
				goto item_start_fail;
			}
		} else {
			if (self.notfree) {
				print("removed non-FFA ", self.classname, "\n");
				goto item_start_fail;
			}
		}
		if (self.spawnflags & 1)
			self.noalign = 1;
		if (self.noalign)
			self.movetype = VM_MOVETYPE_NONE;
		else
			self.movetype = VM_MOVETYPE_TOSS;

		// do item filtering according to game mode and other things
		if (!self.noalign) {
			// first nudge it off the floor a little bit to avoid math errors
			setorigin(self, self.origin + '0 0 1');
			// set item size before we spawn a spawnfunc_waypoint
			if ((itemflags & FLAG_POWERUP) || self.health || self.armorvalue)
				setsize (self, '-16 -16 0', '16 16 48');
			else
				setsize (self, '-16 -16 0', '16 16 32');

			entity_initialize(self, item_drop_to_floor, INITPRIO_DROPTOFLOOR);
		}
		self.reset = item_reset;
		weapon_spawned_list |= self.weapons;
		weapon_spawned_extra_list |= self.weapons_extra;
		item_precache(itemmodel, defitemmodel, pickupsound);
		precache_sound("misc/itemrespawn.wav");
		precache_sound("misc/itemrespawncountdown.wav");
		if (itemid == ITEM_STRENGTH)
			precache_sound("misc/strength_respawn.wav");

		if (itemid == ITEM_INVINCIBLE)
			precache_sound("misc/shield_respawn.wav");

		if ((itemid & (ITEM_POWERUPS | ITEM_HEALTH | ITEM_ARMOR | ITEM_KEYS)) || self.weapons || self.weapons_extra)
			self.message2 = "###item###"; // for finding the nearest item using find()
	}
	self.bot_pickup = TRUE;
	self.bot_pickupevalfunc = pickupevalfunc;
	self.bot_pickupbasevalue = pickupbasevalue;
	if not(sv_item_tracecull)
		self.culltracemode = CULLTRACEMODE_NONE;

	self.mdl = itemmodel;
	self.noise = pickupsound;
	// let mappers override respawntime
	if (g_pickup_use_wait && self.wait) self.respawntime = self.wait;
	if (!self.respawntime) { // both set
		self.respawntime = defaultrespawntime;
		self.respawntimejitter = defaultrespawntimejitter;
	}
	self.netname = itemname;
	self.items = itemid;
	self.flags = (FLAG_ITEM | itemflags);
	if (self.targetname != "" && !self.noalign)
		self.mdl = ""; //invisible
	else
		self.touch = item_touch;

	setmodel(self, defitemmodel); // precision set below
	self.modelindex_lod1 = self.modelindex;
	setmodel(self, itemmodel); // precision set below
	self.modelindex_lod0 = self.modelindex;
	if (self.modelindex_lod0 != self.modelindex_lod1)
		self.customizeentityforclient = item_customize;

	setmodel(self, self.mdl); // precision set below
	self.effects |= VM_EF_LOWPRECISION;
	if ((itemflags & FLAG_POWERUP) || self.health || self.armorvalue)
		setsize (self, '-16 -16 0', '16 16 48');
	else
		setsize (self, '-16 -16 0', '16 16 32');

	if (itemflags & FLAG_WEAPON)
		self.modelflags |= MF_ROTATE;

	if (str_sub(self.classname, 0, 7) != "dropped") // if dropped, colormap is already set up nicely
	if (itemflags & FLAG_WEAPON) {
		// neutral team color for pickup weapons
		self.colormap = 1024; // color shirt=0 pants=0 grey
	}
	item_show(self, 1);
	self.state = 0;
	if (self.team) {
		if (!self.cnt)
			self.cnt = 1; // item probability weight

		self.effects |= VM_EF_NODRAW; // marker for item team search
		if not(item_team_linker) {
			item_team_linker = spawn();
			entity_initialize(item_team_linker, item_find_team, INITPRIO_FINDTARGET);
		}
	} else if ((self.flags & FLAG_POWERUP) && self.respawntime > 0 && str_sub(self.classname, 0, 7) != "dropped" && !entity_per_player_entities) // do not spawn powerups initially!
		item_schedule_initial_respawn(self);

	return;
:item_start_fail
	item_start_failed = TRUE;
	remove(self);
	return;
}

void(void) spawnfunc_item_rockets {
	if (!g_use_ammunition || g_pickup_rockets <= 0) {
		remove(self);
		return;
	}
	self.ammo_rockets = (self.count ? self.count : g_pickup_rockets);
	item_start(sv_model_ammorockets, "models/items/a_rockets.md3", "misc/itempickup.wav", g_pickup_respawntime_ammo, g_pickup_respawntimejitter_ammo, "rockets", ITEM_ROCKETS, 0, commodity_pickupevalfunc, 3000);
}

void(void) spawnfunc_item_bullets {
	if (!g_use_ammunition || g_pickup_nails <= 0) {
		remove(self);
		return;
	}
	self.ammo_nails = (self.count ? self.count : g_pickup_nails);
	item_start(sv_model_ammobullets, "models/items/a_bullets.mdl", "misc/itempickup.wav", g_pickup_respawntime_ammo, g_pickup_respawntimejitter_ammo, "bullets", ITEM_NAILS, 0, commodity_pickupevalfunc, 2000);
}

void(void) spawnfunc_item_cells {
	if (!g_use_ammunition || g_pickup_cells <= 0) {
		remove(self);
		return;
	}
	self.ammo_cells = (self.count ? self.count : g_pickup_cells);
	item_start(sv_model_ammocells, "models/items/a_cells.md3", "misc/itempickup.wav", g_pickup_respawntime_ammo, g_pickup_respawntimejitter_ammo, "cells", ITEM_CELLS, 0, commodity_pickupevalfunc, 2000);
}

void(void) spawnfunc_item_shells {
	if (!g_use_ammunition || g_pickup_shells <= 0) {
		remove(self);
		return;
	}
	self.ammo_shells = (self.count ? self.count : g_pickup_shells);
	item_start(sv_model_ammoshells, "models/items/a_shells.md3", "misc/itempickup.wav", g_pickup_respawntime_ammo, g_pickup_respawntimejitter_ammo, "shells", ITEM_SHELLS, 0, commodity_pickupevalfunc, 500);
}

void(void) spawnfunc_item_armor_small {
	if (g_pickup_armorsmall <= 0) {
		remove(self);
		return;
	}
	self.armorvalue = g_pickup_armorsmall;
	self.max_armorvalue = g_pickup_armorsmall_max;
	item_start(sv_model_armorsmall, "models/items/g_a1.md3", "misc/armor1.wav", g_pickup_respawntime_armorsmall, g_pickup_respawntimejitter_armorsmall, "5 Armor", ITEM_ARMOR, 0, commodity_pickupevalfunc, BOT_PICKUP_RATING_LOW);
}

void(void) spawnfunc_item_armor_medium {
	if (g_pickup_armormedium <= 0) {
		remove(self);
		return;
	}
	if (g_pickup_armormedium <= g_pickup_armorsmall) {
		spawnfunc_item_armor_small();
		return;
	}
	hint_add("Collect armor to stay alive longer.");
	self.armorvalue = g_pickup_armormedium;
	self.max_armorvalue = g_pickup_armormedium_max;
	item_start(sv_model_armormedium, "models/items/g_armormedium.md3", "misc/armor10.wav", g_pickup_respawntime_armormedium, g_pickup_respawntimejitter_armormedium, "25 Armor", ITEM_ARMOR, 0, commodity_pickupevalfunc, BOT_PICKUP_RATING_MID);
}

void(void) spawnfunc_item_armor_big {
	if (g_pickup_armorbig <= 0) {
		remove(self);
		return;
	}
	if (g_pickup_armorbig <= g_pickup_armormedium) {
		spawnfunc_item_armor_medium();
		return;
	}
	hint_add("Collect armor to stay alive longer.");
	self.armorvalue = g_pickup_armorbig;
	self.max_armorvalue = g_pickup_armorbig_max;
	item_start(sv_model_armorbig, "models/items/g_a50.md3","misc/armor17_5.wav", g_pickup_respawntime_armorbig, g_pickup_respawntimejitter_armorbig, "50 Armor", ITEM_ARMOR, 0, commodity_pickupevalfunc, 20000);
}

void(void) spawnfunc_item_armor_large {
	if (g_pickup_armorlarge <= 0) {
		remove(self);
		return;
	}
	if (g_pickup_armorlarge <= g_pickup_armorbig) {
		spawnfunc_item_armor_big();
		return;
	}
	hint_add("Collect armor to stay alive longer.");
	self.armorvalue = g_pickup_armorlarge;
	self.max_armorvalue = g_pickup_armorlarge_max;
	item_start(sv_model_armorlarge, "models/items/g_a25.md3", "misc/armor25.wav", g_pickup_respawntime_armorlarge, g_pickup_respawntimejitter_armorlarge, "100 Armor", ITEM_ARMOR, 0, commodity_pickupevalfunc, BOT_PICKUP_RATING_HIGH);
}

void(void) spawnfunc_item_health_small {
	if (g_pickup_healthsmall <= 0) {
		remove(self);
		return;
	}
	self.health = g_pickup_healthsmall;
	self.max_health = g_pickup_healthsmall_max;
	item_start(sv_model_healthsmall, "models/items/g_h1.md3", "misc/minihealth.wav", g_pickup_respawntime_healthsmall, g_pickup_respawntimejitter_healthsmall, "5 Health", ITEM_HEALTH, 0, commodity_pickupevalfunc, BOT_PICKUP_RATING_LOW);
}

void(void) spawnfunc_item_health_medium {
	if (g_pickup_healthmedium <= 0) {
		remove(self);
		return;
	}
	if (g_pickup_healthlarge <= g_pickup_healthsmall) {
		spawnfunc_item_health_small();
		return;
	}
	self.max_health = g_pickup_healthmedium_max;
	self.health = g_pickup_healthmedium;
	item_start(sv_model_healthmedium, "models/items/g_h25.md3", "misc/mediumhealth.wav", g_pickup_respawntime_healthmedium, g_pickup_respawntimejitter_healthmedium, "25 Health", ITEM_HEALTH, 0, commodity_pickupevalfunc, BOT_PICKUP_RATING_MID);
}

void(void) spawnfunc_item_health_large {
	if (g_pickup_healthlarge <= 0) {
		remove(self);
		return;
	}
	if (g_pickup_healthlarge <= g_pickup_healthmedium) {
		spawnfunc_item_health_medium();
		return;
	}
	self.max_health = g_pickup_healthlarge_max;
	self.health = g_pickup_healthlarge;
	item_start(sv_model_healthlarge, "models/items/g_h50.md3", "misc/mediumhealth.wav", g_pickup_respawntime_healthlarge, g_pickup_respawntimejitter_healthlarge, "50 Health", ITEM_HEALTH, 0, commodity_pickupevalfunc, BOT_PICKUP_RATING_MID);
}

void(void) spawnfunc_item_health_mega {
	if (g_pickup_healthmega <= 0) {
		remove(self);
		return;
	}
	if (g_pickup_healthmega <= g_pickup_healthlarge) {
		spawnfunc_item_health_large();
		return;
	}
	hint_add("Collect extra health to stay alive longer.");
	self.max_health = g_pickup_healthmega_max;
	self.health = g_pickup_healthmega;
	item_start(sv_model_healthmega, "models/items/g_h100.md3", "misc/megahealth.wav", g_pickup_respawntime_healthmega, g_pickup_respawntimejitter_healthmega, "100 Health", ITEM_HEALTH, 0, commodity_pickupevalfunc, BOT_PICKUP_RATING_HIGH);
}

void(void) spawnfunc_item_strength {
	if (!g_powerup_strength) {
		remove(self);
		return;
	}
	self.strength_finished = (self.count ? self.count : g_balance_powerup_strength_time);
	item_start(sv_model_powerupstrength, "models/items/g_strength.md3", "misc/powerup.wav", g_pickup_respawntime_powerup, g_pickup_respawntimejitter_powerup, "Strength Powerup", ITEM_STRENGTH, FLAG_POWERUP, item_generic_pickupevalfunc, 100000);
	powerup_strength_init();
}

void(void) spawnfunc_item_akimbo {
	if (!g_powerup_akimbo) {
		remove(self);
		return;
	}
	self.akimbo_finished = (self.count ? self.count : g_balance_powerup_akimbo_time);
	item_start(sv_model_powerupstrength, "models/items/g_akimbo.md3", "misc/powerup.wav", g_pickup_respawntime_powerup, g_pickup_respawntimejitter_powerup, "Akimbo Powerup", ITEM_AKIMBO, FLAG_POWERUP, item_generic_pickupevalfunc, 100000);
	self.modelflags |= MF_ROTATE;
	powerup_akimbo_init();
}

void(void) spawnfunc_item_invincible {
	if (!g_powerup_shield) {
		remove(self);
		return;
	}
	self.invincible_finished = (self.count ? self.count : g_balance_powerup_invincible_time);
	item_start(sv_model_powerupinvincible, "models/items/g_invincible.md3", "misc/powerup_shield.wav", g_pickup_respawntime_powerup, g_pickup_respawntimejitter_powerup, "Shield", ITEM_INVINCIBLE, FLAG_POWERUP, item_generic_pickupevalfunc, 100000);
	powerup_invincible_init();
}

float(void) item_glow_customize {
	if (other.scorekeeper.clientversion < CLIENT_VERSION_NEXUIZ)
		self.glowmod = '0 0 0';
	else
		self.glowmod = self.colormod;

	if (self.modelindex_lod0 != self.modelindex_lod1)
		item_customize();

	return TRUE;
}

void(void) spawnfunc_item_invisibility {
	if (!g_powerup_invisibility) {
		remove(self);
		return;
	}
	self.invisibility_finished = (self.count ? self.count : g_balance_powerup_invisibility_time);
	item_start(sv_model_powerupinvisibility, "models/items/g_invisibility.md3", "misc/powerup.wav", g_pickup_respawntime_powerup, g_pickup_respawntimejitter_powerup, "Invisibility", ITEM_INVISIBILITY, FLAG_POWERUP, item_generic_pickupevalfunc, 100000);
	self.modelflags |= MF_ROTATE;
	self.customizeentityforclient = item_glow_customize;
	powerup_invisibility_init();
}

void(void) spawnfunc_item_speed {
	if (!g_powerup_speed) {
		remove(self);
		return;
	}
	self.speed_finished = (self.count ? self.count : g_balance_powerup_speed_time);
	item_start(sv_model_powerupspeed, "models/items/g_speed.md3", "misc/powerup_shield.wav", g_pickup_respawntime_powerup, g_pickup_respawntimejitter_powerup, "Speed", ITEM_SPEED, FLAG_POWERUP, item_generic_pickupevalfunc, 100000);
	self.modelflags |= MF_ROTATE;
	self.customizeentityforclient = item_glow_customize;
	powerup_speed_init();
}

float(entity player, entity door) item_key_apply {
	float has_keys = (door.items & ITEM_KEYS);
	if not(has_keys) return TRUE;
	has_keys = (has_keys == (has_keys & player.items));
	if not(has_keys) {
		if (door.state == FUNC_STATE_BOTTOM)
		if (clienttype(player) == VM_CLIENTTYPE_REAL) {
			string s;
			if  (door.items & ITEM_KEY1)
				s = "Silver Key";
			else if (door.items & ITEM_KEY2)
				s = "Gold Key";
			else if (door.items & ITEM_KEY3)
				s = "Blood Key";
			else
				s = "Unknown Key";

			if (time >= self.attack_finished_single) {
				self.attack_finished_single = time + 1;
				sound_play2(player, "misc/talk.wav");
			}
			print_to_spec(player, PRINT_CENTER, "This door required {1}", s, "", "");
		}
		return FALSE;
	} else if (sv_gameplayfix_keys_vanish) {
		if (door.state == FUNC_STATE_BOTTOM && has_keys) {
			entity pl;
			PLAYER_FOR_EACH(pl) if ((pl.items & door.items) && (!team_teams || pl.team == player.team)) {
				pl.items &= ~(door.items & ITEM_KEYS);
				if (clienttype(pl) == VM_CLIENTTYPE_REAL) {
					if (door.items & ITEM_KEY1)
						print_to(pl, PRINT_CENTER, "{1}^7 is used", "^5Silver Key", "", "");

					if (door.items & ITEM_KEY2)
						print_to(pl, PRINT_CENTER, "{1}^7 is used", "^3Gold Key", "", "");

					if (door.items & ITEM_KEY3)
						print_to(pl, PRINT_CENTER, "{1}^7 is used", "^1Blood Key", "", "");
				}
				sound(pl, CHAN_AUTO, "kh/destroy.wav", VOL_BASE, ATTN_NORM);
			}
		}
	}
	return TRUE;
}

var void(entity spot) item_key_player_spawn_next;
void(entity spot) item_key_player_spawn {
	item_key_player_spawn_next(spot);
	if (sv_gameplayfix_keys_vanish) {
		entity pl;
		PLAYER_FOR_EACH(pl) {
			if (self != pl && (!team_teams || self.team == pl.team)) {
				self.items |= (pl.items & ITEM_KEYS);
				break;
			}
		}
	} else
		self.items &= ~ITEM_KEYS; //items probably already cleared, but just in case
}

float item_key_init_done;
void(void) item_key_init {
	if (item_key_init_done) return;
	item_key_init_done = TRUE;
	CVAR_CACHE(sv_gameplayfix_keys_vanish);
	item_key_player_spawn_next = plugin_chain_player_spawn;
	plugin_chain_player_spawn = item_key_player_spawn;
}

void(float key, string name, vector _colormod) item_key_spawn {
	item_key_init();
	setorigin(self, self.origin + '0 0 1' * 48);
	string tn = self.targetname;
	self.targetname = "";
	float rt, rtj;
	if (sv_gameplayfix_keys_vanish) {
		rt = -1;
		rtj = 0;
	} else {
		rt = cvar("g_pickup_respawntime_key");
		rtj = cvar("g_pickup_respawntimejitter_key");
	}
	item_start("", "models/keyhunt/key.md3", "kh/collect.wav", rt, rtj, name, key, 0, item_generic_pickupevalfunc, 100000);
	self.targetname = tn;
	self.colormod = _colormod;
	self.effects = VM_EF_FULLBRIGHT | VM_EF_STARDUST;
	setsize(self, self.mins - '0 0 1' * 48, self.maxs);
}

void(void) spawnfunc_item_key_gold {
	item_key_spawn(ITEM_KEY2, "Gold Key", '1 1 0');
}

void(void) spawnfunc_item_key_silver {
	item_key_spawn(ITEM_KEY1, "Silver Key", '0 0 0');
}

void(void) spawnfunc_item_key_blood {
	item_key_spawn(ITEM_KEY3, "Blood Key", '1 0 0');
}

void(void) spawnfunc_item_jetpack {
	if (player_start_items & ITEM_JETPACK) {
		remove(self);
		return;
	}
	self.ammo_fuel = (self.count ? self.count : g_pickup_fuel_jetpack);
	item_start("", "models/items/g_jetpack.md3", "misc/itempickup.wav", g_pickup_respawntime_powerup, g_pickup_respawntimejitter_powerup, "Jet pack", ITEM_JETPACK, FLAG_POWERUP, commodity_pickupevalfunc, BOT_PICKUP_RATING_LOW);
	jetpack_enable();
}

//Q1 compat
void spawnfunc_item_health (void) {if (self.spawnflags & 2) spawnfunc_item_health_mega();else spawnfunc_item_health_medium();}

//1st april joke
void(void) item_mushroom_touch {
	item_touch();
	if (item_touch_picked)
	if (clienttype(other) == VM_CLIENTTYPE_REAL) {
		msg_entity = other;
		net_write_byte(MSG_ONE, SVC_TEMPENTITY);
		net_write_byte(MSG_ONE, NET_TE_CSQC_TRIP);
		net_write_byte(MSG_ONE, self.cnt);
		if (sv_sound_mushroom != "")
			announce(other, sv_sound_mushroom, "");
	}
}

void(void) spawnfunc_item_mushroom {
	self.max_health = cvar("g_pickup_healthmushroom_max");
	self.health = cvar("g_pickup_healthmushroom");
	self.cnt = cvar("g_pickup_healthmushroom_time");
	item_start(sv_model_mushroom, "models/items/g_h100.md3", "misc/megahealth.wav", g_pickup_respawntime_mushroom, g_pickup_respawntimejitter_mushroom, "Mushroom", ITEM_HEALTH, 0, commodity_pickupevalfunc, BOT_PICKUP_RATING_HIGH);
	self.touch = item_mushroom_touch;
}

voidfunc(string s) item_spawnfunc_for {
	if (s == "nails") s = "bullets";
	if (plugin_chain_ItemForbidden(strcat("item_", s)))
		return NULL;

#define RETURN_SPAWNFUNC_FOR(x) if (s == #x) return spawnfunc_item_##x;
	RETURN_SPAWNFUNC_FOR(health_small)
	RETURN_SPAWNFUNC_FOR(health_medium)
	RETURN_SPAWNFUNC_FOR(health_large)
	RETURN_SPAWNFUNC_FOR(health_mega)
	RETURN_SPAWNFUNC_FOR(armor_small)
	RETURN_SPAWNFUNC_FOR(armor_medium)
	RETURN_SPAWNFUNC_FOR(armor_big)
	RETURN_SPAWNFUNC_FOR(armor_large)
	RETURN_SPAWNFUNC_FOR(bullets)
	RETURN_SPAWNFUNC_FOR(cells)
	RETURN_SPAWNFUNC_FOR(rockets)
	RETURN_SPAWNFUNC_FOR(shells)
	RETURN_SPAWNFUNC_FOR(strength)
	RETURN_SPAWNFUNC_FOR(invincible)
	RETURN_SPAWNFUNC_FOR(invisibility)
	RETURN_SPAWNFUNC_FOR(speed)
	RETURN_SPAWNFUNC_FOR(akimbo)
#undef RETURN_SPAWNFUNC_FOR
	return NULL;
}

void(string _model, string defmodel, string snd) item_precache {
	if (_model != "")
		precache_model(_model);

	if (defmodel != _model)
		precache_model(defmodel);

	if (snd != "")
		precache_sound(snd);
}

float(entity pl) item_drop_required {
	if not(g_pickup_weapons_max) return FALSE;
	if not(g_pickup_weapons) return FALSE;
	if not(g_pickup_weapons) return FALSE;
	if not(g_pickup_items) return FALSE;
	if (g_pickup_nodrop) return FALSE;
	float weapons_count = 0;
	entity e;
	WEAPON_INFO_FOR_EACH(e) {
		if ((pl.weapons & e.weapons) || (pl.weapons_extra & e.weapons_extra)) {
			weapons_count++;
		}
	}
	if (weapons_count < g_pickup_weapons_max) return FALSE;
	for (e = findradius(ENTITY_CENTER(pl), vlen(pl.maxs - pl.mins) / 2); e; e = e.chain) {
		if (e != pl)
		if (e.solid == VM_SOLID_TRIGGER)
		if (math_boxes_overlap(e.absmin, e.absmax, pl.absmin, pl.absmax))
		if (e.flags & FLAG_WEAPON)
		if ((e.weapons && !(e.weapons & pl.weapons)) || (e.weapons_extra && !(e.weapons_extra & pl.weapons_extra))) {
			return TRUE;
		}
	}
	return FALSE;
}

void(void) item_init {
	CVAR_CACHE(g_balance_pause_armor_rot);
	CVAR_CACHE(g_balance_pause_fuel_rot);
	CVAR_CACHE(g_balance_pause_health_regen);
	CVAR_CACHE(g_balance_pause_health_rot);
	CVAR_CACHE(g_fullbrightitems);
	CVAR_CACHE(g_pickup_respawntime_weapon);
	CVAR_CACHE(g_pickup_respawntime_ammo);
	CVAR_CACHE(g_pickup_respawntime_healthsmall);
	CVAR_CACHE(g_pickup_respawntime_healthmedium);
	CVAR_CACHE(g_pickup_respawntime_healthlarge);
	CVAR_CACHE(g_pickup_respawntime_healthmega);
	CVAR_CACHE(g_pickup_respawntime_armorsmall);
	CVAR_CACHE(g_pickup_respawntime_armormedium);
	CVAR_CACHE(g_pickup_respawntime_armorbig);
	CVAR_CACHE(g_pickup_respawntime_armorlarge);
	CVAR_CACHE(g_pickup_respawntime_powerup);
	CVAR_CACHE(g_pickup_respawntimejitter_weapon);
	CVAR_CACHE(g_pickup_respawntimejitter_ammo);
	CVAR_CACHE(g_pickup_respawntimejitter_healthsmall);
	CVAR_CACHE(g_pickup_respawntimejitter_healthmedium);
	CVAR_CACHE(g_pickup_respawntimejitter_healthlarge);
	CVAR_CACHE(g_pickup_respawntimejitter_healthmega);
	CVAR_CACHE(g_pickup_respawntimejitter_armorsmall);
	CVAR_CACHE(g_pickup_respawntimejitter_armormedium);
	CVAR_CACHE(g_pickup_respawntimejitter_armorbig);
	CVAR_CACHE(g_pickup_respawntimejitter_armorlarge);
	CVAR_CACHE(g_pickup_respawntimejitter_powerup);
	CVAR_CACHE(g_pickup_respawntime_mushroom);
	CVAR_CACHE(g_pickup_respawntimejitter_mushroom);
	CVAR_CACHE(g_pickup_shells_max);
	CVAR_CACHE(g_pickup_nails_max);
	CVAR_CACHE(g_pickup_rockets_max);
	CVAR_CACHE(g_pickup_cells_max);
	CVAR_CACHE(g_pickup_fuel_max);
	CVAR_CACHE(g_use_ammunition);
	CVAR_CACHE(g_pickup_items);
	CVAR_CACHE(g_pickup_nodrop);
	CVAR_CACHE(g_pickup_weapons);
	CVAR_CACHE(g_pickup_weapons_max);
	CVAR_CACHE(g_pickup_shells);
	CVAR_CACHE(g_pickup_nails);
	CVAR_CACHE(g_pickup_rockets);
	CVAR_CACHE(g_pickup_cells);
	CVAR_CACHE(g_pickup_fuel);
	CVAR_CACHE(g_pickup_armorsmall);
	CVAR_CACHE(g_pickup_armorsmall_max);
	CVAR_CACHE(g_pickup_armormedium);
	CVAR_CACHE(g_pickup_armormedium_max);
	CVAR_CACHE(g_pickup_armorbig);
	CVAR_CACHE(g_pickup_armorbig_max);
	CVAR_CACHE(g_pickup_armorlarge);
	CVAR_CACHE(g_pickup_armorlarge_max);
	CVAR_CACHE(g_pickup_healthsmall);
	CVAR_CACHE(g_pickup_healthsmall_max);
	CVAR_CACHE(g_pickup_healthmedium);
	CVAR_CACHE(g_pickup_healthmedium_max);
	CVAR_CACHE(g_pickup_healthlarge);
	CVAR_CACHE(g_pickup_healthlarge_max);
	CVAR_CACHE(g_pickup_healthmega);
	CVAR_CACHE(g_pickup_healthmega_max);
	CVAR_CACHE(g_pickup_fuel_jetpack);
	CVAR_CACHE(g_pickup_use_wait);
	CVAR_CACHE(g_powerup_akimbo);
	CVAR_CACHE(g_powerup_strength);
	CVAR_CACHE(g_powerup_speed);
	CVAR_CACHE(g_powerup_invisibility);
	CVAR_CACHE(g_powerup_shield);
	CVAR_CACHE(g_powerup_addition);
	CVAR_CACHE(g_balance_powerup_akimbo_time);
	CVAR_CACHE(g_balance_powerup_strength_time);
	CVAR_CACHE(g_balance_powerup_invisibility_time);
	CVAR_CACHE(g_balance_powerup_invincible_time);
	CVAR_CACHE(g_balance_powerup_speed_time);
	CVAR_CACHE(g_pickup_weapon_ammo_limit);
	CVAR_CACHE(g_pickup_dropped_lifetime);
	CVAR_CACHE(g_pickup_ammo_negative_is_infinite);
	CVAR_CACHE(sv_gameplayfix_item_ignore_nodrop);
	CVAR_CACHE(sv_gameplayfix_item_ignore_noimpact);
	CVAR_CACHE(sv_item_tracecull);
	CVAR_CACHE_STR(sv_model_powerupstrength);
	CVAR_CACHE_STR(sv_model_powerupinvincible);
	CVAR_CACHE_STR(sv_model_powerupinvisibility);
	CVAR_CACHE_STR(sv_model_powerupspeed);
	CVAR_CACHE_STR(sv_model_ammobullets);
	CVAR_CACHE_STR(sv_model_ammocells);
	CVAR_CACHE_STR(sv_model_ammorockets);
	CVAR_CACHE_STR(sv_model_ammoshells);
	CVAR_CACHE_STR(sv_model_healthsmall);
	CVAR_CACHE_STR(sv_model_healthmedium);
	CVAR_CACHE_STR(sv_model_healthlarge);
	CVAR_CACHE_STR(sv_model_healthmega);
	CVAR_CACHE_STR(sv_model_mushroom);
	sv_sound_mushroom = cvar_string_zone_ifneeded("sv_sound_mushroom");
	if (sv_sound_mushroom != "")
		precache_sound(sv_sound_mushroom);

	CVAR_CACHE_STR(sv_model_armorsmall);
	CVAR_CACHE_STR(sv_model_armormedium);
	CVAR_CACHE_STR(sv_model_armorbig);
	CVAR_CACHE_STR(sv_model_armorlarge);
	CVAR_CACHE(g_weapon_stay);
	CVAR_CACHE(g_ghost_items);
	if (g_ghost_items >= 1)
		g_ghost_items = 0.13; // default alpha value

	entity e;
	float i;
	// initialize starting values for players
	player_start_weapons = 0;
	player_start_items = 0;
	player_start_health = cvar("g_balance_health_start");
	player_start_armorvalue = cvar("g_balance_armor_start");
	if (g_use_ammunition) {
		player_start_ammo_shells = max(0, cvar("g_start_ammo_shells"));
		player_start_ammo_nails = max(0, cvar("g_start_ammo_nails"));
		player_start_ammo_rockets = max(0, cvar("g_start_ammo_rockets"));
		player_start_ammo_cells = max(0, cvar("g_start_ammo_cells"));
	} else {
		player_start_ammo_shells = 0;
		player_start_ammo_nails = 0;
		player_start_ammo_rockets = 0;
		player_start_ammo_cells = 0;
		player_start_items |= ITEM_UNLIMITED_AMMO;
	}
	WEAPON_INFO_FOR_EACH(e) {
		if (!(e.weapon))
			continue;

		if (cvar(strcat("g_start_weapon_", e.netname)) > 0) {
			player_start_weapons |= e.weapons;
			player_start_weapons_extra |= e.weapons_extra;
			weapon_precache(e.weapon);
		}
	}
}
