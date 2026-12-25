void(void) weapon_info_send {
	entity e;
	net_write_byte(MSG_ENTITY, g_weapon_ammo_shells_low);
	net_write_byte(MSG_ENTITY, g_weapon_ammo_rockets_low);
	net_write_byte(MSG_ENTITY, g_weapon_ammo_cells_low);
	net_write_byte(MSG_ENTITY, g_weapon_ammo_bullets_low);
	net_write_byte(MSG_ENTITY, g_weapon_ammo_warning);
	WEAPON_INFO_FOR_EACH(e) {
		if not(e.weapon) continue;
		net_write_byte(MSG_ENTITY, e.weapon);
		net_write_byte(MSG_ENTITY, e.impulse);
		net_write_int24(MSG_ENTITY, e.items);
		net_write_string(MSG_ENTITY, e.netname);
		net_write_short(MSG_ENTITY, e.ammo_rockets);
	}
	net_write_byte(MSG_ENTITY, 0);
}

entity(string s) weapon_info_by_name {
	float i;
	entity e;
	WEAPON_INFO_FOR_EACH(e) {
		if (e.netname == s)
			return e;
	}
	return NULL;
}
