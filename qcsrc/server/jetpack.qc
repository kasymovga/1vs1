entity jetpack_physics;
float g_jetpack_attenuation;
float g_balance_pause_fuel_regen;
float g_balance_fuel_limit;
float g_balance_fuel_regen;
float g_balance_fuel_regenlinear;
float g_balance_fuel_regenstable;
float g_balance_fuel_rot;
float g_balance_fuel_rotlinear;
float g_balance_fuel_rotstable;
float g_balance_pause_fuel_rot_spawn;

float(entity to, float sf) jetpack_physics_send {
	net_write_byte(MSG_ENTITY, NET_CSQC_PHYSICS_JETPACK);
	net_write_coord(MSG_ENTITY, g_jetpack_acceleration_side);
	net_write_coord(MSG_ENTITY, g_jetpack_acceleration_up);
	net_write_coord(MSG_ENTITY, g_jetpack_antigravity);
	net_write_coord(MSG_ENTITY, g_jetpack_maxspeed_side);
	net_write_coord(MSG_ENTITY, g_jetpack_maxspeed_up);
	net_write_byte(MSG_ENTITY, !!g_jetpack_hook_button);
	return TRUE;
}

var void(void) jetpack_player_health_armor_mods_set_next;
void(void) jetpack_player_health_armor_mods_set {
	self.ammo_fuel = player_calc_rot_regen(self.ammo_fuel, g_balance_fuel_regenstable, g_balance_fuel_regen, g_balance_fuel_regenlinear, plugin_player_regen_mod * frametime * (time > self.pauseregen_finished) * ((self.items & ITEM_FUEL_REGEN) != 0), g_balance_fuel_rotstable, g_balance_fuel_rot, g_balance_fuel_rotlinear, plugin_player_rot_mod * frametime * (time > self.pauserotfuel_finished), g_balance_fuel_limit);
	jetpack_player_health_armor_mods_set_next();
}

void(float fuel_fact) jetpack_finished {
	self.ammo_fuel -= g_jetpack_fuel * frametime * fuel_fact;
	// jetpack also inhibits health regeneration, but only for 1 second
	self.pauseregen_finished = max(self.pauseregen_finished, time + g_balance_pause_fuel_regen);
}

float(float fvel) jetpack_velocity_mod {
	if(g_jetpack_fuel)
		return min(1, self.ammo_fuel / (g_jetpack_fuel * frametime * fvel));

	return 1;
}

float(void) jetpack_using {
	if (self.items & ITEM_JETPACK) {
		if (!g_jetpack_fuel || self.ammo_fuel > 0)
			return TRUE;

		if not(self.buttons_old & 2)
		if (self.items & ITEM_FUEL_REGEN)
			PRINT_TO_INFO_IF_REAL_SHORT(self, "You don't have any fuel for the ^2Jetpack");
	}
	return FALSE;
}

var void() jetpack_player_effects_next_link;
void() jetpack_player_effects {
	if ((self.items & ITEM_FUEL_REGEN) || self.ammo_fuel > 0 || !g_jetpack_fuel)
		self.items |= ITEM_FUEL;
	else
		self.items &= ~ITEM_FUEL;

	if ((g_jetpack_hook_button ? self.BUTTON_HOOK : (self.BUTTON_JUMP && (self.flags & FLAG_JUMPRELEASED) && !(self.flags & FLAG_ONGROUND))) && !self.waterlevel && jetpack_using() && !self.deadflag) {
		if not(self.modelflags & MF_ROCKET) {
			sound(self, CHAN_TRIGGER, "misc/jetpack_fly.wav", VOL_BASE, g_jetpack_attenuation);
			self.modelflags |= MF_ROCKET;
		}
	} else {
		if (self.modelflags & MF_ROCKET) {
			sound_stop(self, CHAN_TRIGGER);
			self.modelflags &= ~MF_ROCKET;
		}
	}
	jetpack_player_effects_next_link();
}

float jetpack_enabled;
void(void) jetpack_enable {
	if (jetpack_enabled)
		return;

	jetpack_enabled = TRUE;
	jetpack_physics = spawn();
	net_link_entity(jetpack_physics, FALSE, 0, jetpack_physics_send);
	CVAR_CACHE(g_jetpack_acceleration_side);
	CVAR_CACHE(g_jetpack_acceleration_up);
	CVAR_CACHE(g_jetpack_antigravity);
	CVAR_CACHE(g_jetpack_maxspeed_side);
	CVAR_CACHE(g_jetpack_maxspeed_up);
	CVAR_CACHE(g_jetpack_fuel);
	CVAR_CACHE(g_jetpack_attenuation);
	CVAR_CACHE(g_jetpack_hook_button);
	if (g_jetpack_hook_button)
		hint_add("Press hook key to activate jetpack after you picked up one.");
	else
		hint_add("Press jump key while midair to activate jetpack after you picked up one.");

	CVAR_CACHE(g_balance_pause_fuel_regen);
	CVAR_CACHE(g_balance_fuel_limit);
	CVAR_CACHE(g_balance_fuel_regen);
	CVAR_CACHE(g_balance_fuel_regenlinear);
	CVAR_CACHE(g_balance_fuel_regenstable);
	CVAR_CACHE(g_balance_fuel_rot);
	CVAR_CACHE(g_balance_fuel_rotlinear);
	CVAR_CACHE(g_balance_fuel_rotstable);
	physics_jetpack_enable();
	jetpack_player_effects_next_link = plugin_chain_player_effects;
	plugin_chain_player_effects = jetpack_player_effects;
	jetpack_player_health_armor_mods_set_next = plugin_chain_player_health_armor_mods_set;
	plugin_chain_player_health_armor_mods_set = jetpack_player_health_armor_mods_set;
}

void(entity e, string args, float set) jetpack_ability_init {
	if (e) {
		if (set) {
			e.items |= (ITEM_JETPACK | ITEM_FUEL_REGEN);
			e.ammo_fuel = (g_jetpack_fuel ? max(0, cvar("g_balance_fuel_rotstable")): 999);
		}
	} else
		jetpack_enable();
}

void(void) jetpack_init {
	CVAR_CACHE(g_jetpack);
	ability_register("jetpack", jetpack_ability_init);
	if not(g_jetpack)
		return;

	jetpack_enable();
	player_start_items |= (ITEM_JETPACK | ITEM_FUEL_REGEN);
	player_start_ammo_fuel = (g_jetpack_fuel ? max(0, cvar("g_balance_fuel_rotstable")): 999);
}
