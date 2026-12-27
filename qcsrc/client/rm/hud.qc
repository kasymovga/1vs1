#define RM_HUD_SECWIDTH_NORMAL 103
#define RM_HUD_SECWIDTH_WIDE 206
#define RM_HUD_SECWIDTH_HEALTH 217
#define RM_HUD_LINE_SLICE(code) code; if (!rm_skin_line_full || !linedrawn) { rm_skin_draw_slice(hudline_pos, hudline, slice_basecolor, slice_basealpha); linedrawn = 1; }
#define RM_HUD_LINE_SECTOR(code,bg,bbg,a,ba) code rm_skin_draw_sector(hud_sector_pos, hud_sector + sector_mod, a*sector_alphamod, bg, hud_sector_drawflag); rm_skin_draw_borders(hud_sector_pos, hud_sector + sector_mod, ba*sector_alphamod, bbg);
#define RM_HUD_BG_SECTOR ((rm_skin_sector_teamcolor == RM_SKIN_TC_ALWAYS) ? sector_teamcolor : sector_basecolor)
#define RM_HUD_BG_SECTOR_TEAM ((rm_skin_sector_teamcolor != RM_SKIN_TC_NEVER) ? sector_teamcolor : sector_basecolor)
#define RM_HUD_BG_SECTOR_PROGRESS ((rm_skin_progress_sector_colormode) ? ((rm_skin_progress_sector_colormode == 1) ? sector_teamcolor + rm_skin_progress_sector_teamcolor_mod : rm_skin_progress_sector_color) : RM_HUD_BG_SECTOR)
#define RM_HUD_BG_BORDER ((rm_skin_border_teamcolor == RM_SKIN_TC_ALWAYS) ? border_teamcolor : border_basecolor)
#define RM_HUD_BG_BORDER_TEAM ((rm_skin_border_teamcolor != RM_SKIN_TC_NEVER) ? border_teamcolor : border_basecolor)
#define RM_HUD_BG_BORDER_PROGRESS ((rm_skin_progress_border_colormode) ? ((rm_skin_progress_border_colormode == 1) ? border_teamcolor + rm_skin_progress_border_teamcolor_mod : rm_skin_progress_border_color) : RM_HUD_BG_BORDER)
#define RM_HUD_A_SECTOR ((rm_skin_sector_teamcolor == RM_SKIN_TC_ALWAYS) ? sector_teamalpha : sector_basealpha)
#define RM_HUD_A_SECTOR_TEAM ((rm_skin_sector_teamcolor != RM_SKIN_TC_NEVER) ? sector_teamalpha : sector_basealpha)
#define RM_HUD_A_SECTOR_PROGRESS ((rm_skin_progress_sector_colormode) ? ((rm_skin_progress_sector_colormode == 1) ? max(RM_HUD_A_SECTOR_TEAM, rm_skin_progress_sector_teamcolor_minalpha) : rm_skin_progress_sector_alpha) : RM_HUD_A_SECTOR)
#define RM_HUD_A_BORDER ((rm_skin_border_teamcolor == RM_SKIN_TC_ALWAYS) ? border_teamalpha : border_basealpha)
#define RM_HUD_A_BORDER_TEAM ((rm_skin_border_teamcolor != RM_SKIN_TC_NEVER) ? border_teamalpha : border_basealpha)
#define RM_HUD_A_BORDER_PROGRESS ((rm_skin_progress_border_colormode) ? ((rm_skin_progress_border_colormode == 1) ? max(RM_HUD_A_BORDER_TEAM, rm_skin_progress_border_teamcolor_minalpha) : rm_skin_progress_border_alpha) : RM_HUD_A_BORDER)

float rm_hud_game_info_wide;

vector rm_hud_sector_clip_pos, rm_hud_sector_clip_size;
vector rm_hud_sector_border_right_pos, rm_hud_sector_border_left_pos, rm_hud_sector_border_right_size, rm_hud_sector_border_left_size;
float rm_hud_flash_resultalpha;
vector rm_hud_flash_resultcolor;
float rm_hud_flash_alpha;
vector rm_hud_flash_color;
float rm_hud_flash_intensivity;
float rm_hud_flash_appeartime;
float rm_hud_flash_fadetime;
float rm_hud_flash_enabled;

void(float p) rm_hud_score_draw;

void(void) rm_hud_flash_read {
	float a, i, t;
	vector c;
	c_x = net_read_coord();
	c_y = net_read_coord();
	c_z = net_read_coord();
	t = net_read_coord();
	i = net_read_coord();
	a = net_read_coord();
	rm_hud_flash(c, t, i, a);
}

void(void) rm_hud_flash_team_read {
	float a, i, t;
	vector c;
	c = team_rgb(team_my);
	t = net_read_coord();
	i = net_read_coord();
	a = net_read_coord();
	rm_hud_flash(c, t, i, a);
}

void(vector colour, float staytime, float intensivity, float alph) rm_hud_flash {
	rm_hud_flash_color = colour;
	rm_hud_flash_intensivity = intensivity;
	rm_hud_flash_alpha = alph;
	rm_hud_flash_appeartime = time;
	rm_hud_flash_fadetime = time + staytime;
	rm_hud_flash_enabled = TRUE;
}

void(vector basecolor, float basealpha, float additive, float imod, float amod) rm_hud_flash_apply {
	float a, i;
	vector c;
	imod *= rm_skin_flash_intmod;
	amod *= rm_skin_flash_alphamod;
	rm_hud_flash_resultalpha = basealpha;
	rm_hud_flash_resultcolor = basecolor;
	if (!rm_hud_flash_enabled)
		return;

	if (time < rm_hud_flash_appeartime)
		return;	//weird

	if (time < rm_hud_flash_fadetime)
		a = 1 - bound(0, 1 - 11 * (time - rm_hud_flash_appeartime), 1);
	else
		a = 1; // cause fade

	if (a >= 1)
		a = bound(0, 1 - 11 * (time - (rm_hud_flash_fadetime - 1)), 1);

	if (a <= 0 && time > rm_hud_flash_fadetime) {
		rm_hud_flash_enabled = FALSE;
		return;
	}
	i = rm_hud_flash_intensivity * a;
	i *= imod;
	a *= rm_hud_flash_alpha;
	a *= amod;
	a = min(a, 1.0);
	if (additive)
		c = basecolor + rm_hud_flash_color * i;
	else {
		c_x = max(basecolor_x * (1 - min(i, 1.0)), rm_hud_flash_color_x * i);
		c_y = max(basecolor_y * (1 - min(i, 1.0)), rm_hud_flash_color_y * i);
		c_z = max(basecolor_z * (1 - min(i, 1.0)), rm_hud_flash_color_z * i);
	}
	rm_hud_flash_resultalpha = max(basealpha, a);
	rm_hud_flash_resultcolor = c;
}

void(vector sectorpos, vector sectorsize) rm_hud_get_sector_border_values {
	vector pos_left, pos_right, size_left, size_right;
	float offset_right, offset_left;
	size_left = rm_skin_size_border_left * rm_skin_scale_border_left;
	offset_left = (sectorsize_y - size_left_y) / 2;
	pos_left = sectorpos;
	pos_left_y += offset_left;
	pos_left = pos_left + rm_skin_offset_border_left;
	size_right = rm_skin_size_border_right * rm_skin_scale_border_right;
	offset_right = (sectorsize_y - size_right_y) / 2;
	pos_right = sectorpos + '1 0 0' * sectorsize_x;
	pos_right_x -= size_right_x;
	pos_right_y += offset_right;
	pos_right = pos_right + rm_skin_offset_border_right;
	rm_hud_sector_border_left_pos   = pos_left;
	rm_hud_sector_border_left_size  = size_left;
	rm_hud_sector_border_right_pos  = pos_right;
	rm_hud_sector_border_right_size = size_right;
}

void(vector sectorpos, vector sectorsize) rm_hud_get_sector_clip_area {
	rm_hud_sector_clip_pos = sectorpos;
	rm_hud_sector_clip_size = sectorsize;
	rm_hud_sector_clip_pos_x += rm_skin_sector_padding_left - 1;
	rm_hud_sector_clip_size_x -= rm_skin_sector_padding_left - 1;
	rm_hud_sector_clip_size_x -= rm_skin_sector_padding_right;
	rm_hud_sector_clip_pos_y += rm_skin_sector_padding_top;
	rm_hud_sector_clip_size_y -= rm_skin_sector_padding_top;
	rm_hud_sector_clip_size_y -= rm_skin_sector_padding_bottom;
}

void(vector sectorpos, vector sectorsize) rm_hud_get_sector_border_clip_area {
	rm_hud_sector_clip_pos = sectorpos;
	rm_hud_sector_clip_size = sectorsize;
	if (rm_skin_border_simple) {
		rm_hud_sector_clip_pos_x  -= rm_skin_border_simple;
		rm_hud_sector_clip_size_x += rm_skin_border_simple*2;
		rm_hud_sector_clip_pos_y  -= rm_skin_border_simple;
		rm_hud_sector_clip_size_y += rm_skin_border_simple*2;
	} else {
		rm_hud_get_sector_border_values(sectorpos, sectorsize);
		float ol = rm_hud_sector_border_left_pos_y;
		float or = rm_hud_sector_border_right_pos_y;
		float al = ol + rm_hud_sector_border_left_size_y;
		float ar = or + rm_hud_sector_border_right_size_y;
		float h  = max(fabs(ol - ar), fabs(or - al));
		float hd = h - rm_hud_sector_clip_size_y;
		rm_hud_sector_clip_pos_x  = rm_hud_sector_border_left_pos_x - 1;
		rm_hud_sector_clip_size_x = rm_hud_sector_border_right_pos_x - rm_hud_sector_clip_pos_x + rm_hud_sector_border_right_size_x + 1;
		rm_hud_sector_clip_pos_y -= hd/2;
		rm_hud_sector_clip_size_y = h;
	}
}

void(vector sectorpos, vector sectorsize) rm_hud_get_sector_full_clip_area {
	vector p, s;
	vector p1, s1, p2, s2;
	rm_hud_get_sector_clip_area(sectorpos, sectorsize);
	p1 = rm_hud_sector_clip_pos; s1 = rm_hud_sector_clip_size;
	rm_hud_get_sector_border_clip_area(sectorpos, sectorsize);
	p2 = rm_hud_sector_clip_pos; s2 = rm_hud_sector_clip_size;
	s = '1 0 0' * fabs((min(p1_x, p2_x) - max(p1_x + s1_x, p2_x + s2_x))) + '0 1 0' * fabs((min(p1_y, p2_y) - max(p1_y + s1_y, p2_y + s2_y)));
	p = '1 0 0' * min(p1_x, p2_x) + '0 1 0' * min(p1_y, p2_y);
	rm_hud_sector_clip_size = s;
	rm_hud_sector_clip_pos  = p;
}

void (vector pos, vector mySize) rm_hud_draw_ranking  {
	if (!CVAR(rm_showrankings) || !rm_active)
		return;

	entity me;
	if (view_spectatee_status > 0)
		me = player_slots[view_spectatee_status - 1];
	else
		me = player_slots[player_localentnum - 1];

	//pos_y -= sbar_info_pos;
	entity pl, tm;
#define SCOREPANEL_MAX_ENTRIES 6
#define SCOREPANEL_ASPECTRATIO 2
	float entries = bound(1, floor(SCOREPANEL_MAX_ENTRIES * mySize_y/mySize_x * SCOREPANEL_ASPECTRATIO), SCOREPANEL_MAX_ENTRIES);
	if (team_teams > 1)
		entries = entries / 2;

	const vector fontsize = '8 8 0'; //'1 1 0' * (mySize_y/entries);
	vector score_color;
	score_color = '1 1 1';
	float name_size = mySize_x*0.75;
	float spacing_size = mySize_x*0.04;
	const float highlight_alpha = 0.2;
	string s;
	float j, i;
	j = 0;
	for (tm = team_list.sort_next; tm && j < 2; tm = tm.sort_next) {
		if (tm.team == TEAM_COLOR_SPECTATOR)
			continue;

		i = 0;
		for (pl = player_list.sort_next; pl && i < entries; pl = pl.sort_next) {
			if (pl.team != tm.team)
				continue;

			if (pl == me)
				drawfill(pos, eX * mySize_x + eY * fontsize_y, '1 1 1', highlight_alpha * sbar_alpha_fg, VM_DRAWFLAG_NORMAL);

			if (team_teams > 1)
				score_color = team_rgb(pl.team) * 0.8;

			s = str_shorten_to_width(player_name(pl.sv_entnum), name_size / fontsize_x, str_width_colors);
			drawcolorcodedstring(pos + eX * (name_size - stringwidth(s, TRUE) * fontsize_x), s, fontsize, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
			drawstring(pos + eX * (name_size + spacing_size), ftos(pl.(scores[ps_primary])), fontsize, score_color, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
			pos_y += fontsize_y;
			++i;
		}
		pos_y += 3;
		++j;
	}
#undef SCOREPANEL_MAX_ENTRIES
#undef SCOREPANEL_ASPECTRATIO
}

void(float prog, vector hud_sector_pos, vector hud_sector, vector c_sector, vector c_border, float a_sector, float a_border, vector c_sector_p, vector c_border_p, float a_sector_p, float a_border_p, float sector_alphamod, float hud_sector_drawflag, float transition) rm_hud_draw_progress_bar_sector {
	float invert = 0;
	float overcharge = 0;
	if (prog < 0) {
		prog *= -1;
		invert = 1;
	}
	if (prog > 1) {
		prog = prog - 1;
		overcharge = 1;
	}
	if (prog <= 0.01)
		prog = 0;

	float prog_bgalpha = rm_skin_progress_bgalpha;
	if (transition) {
		float t1 = transition;
		float t2 = (1 - transition);
		c_sector = c_sector * t1 + c_sector_p * t2;
		c_border = c_border * t1 + c_border_p * t2;
		a_sector = a_sector * t1 + a_sector_p * t2;
		a_border = a_border * t1 + a_border_p * t2;
		prog_bgalpha = prog_bgalpha + t2 * (1 - prog_bgalpha);
	}
	switch (rm_skin_progress_mode) {
	case 0: // Use the whole sector as both the background and the bar
		rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector * sector_alphamod * prog_bgalpha, c_sector, hud_sector_drawflag);
		rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border * sector_alphamod * prog_bgalpha, c_border);
		if (overcharge) {
			rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector_p * sector_alphamod, c_sector_p, hud_sector_drawflag);
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border_p * sector_alphamod, c_border_p);
		}
		rm_hud_get_sector_full_clip_area(hud_sector_pos, hud_sector);
		drawsetcliparea(rm_hud_sector_clip_pos_x + rm_hud_sector_clip_size_x * (1-prog) * invert, rm_hud_sector_clip_pos_y, rm_hud_sector_clip_size_x * prog, rm_hud_sector_clip_size_y);
		if (overcharge) {
			if (rm_skin_progress_sector_overcharge_alpha)
				rm_skin_draw_sector(hud_sector_pos, hud_sector,
						a_sector_p * sector_alphamod * rm_skin_progress_sector_overcharge_alpha,
						c_sector_p * rm_skin_progress_sector_overcharge_colormul + rm_skin_progress_sector_overcharge_colormod,
						hud_sector_drawflag);
			if (rm_skin_progress_border_overcharge_alpha)
				rm_skin_draw_borders(hud_sector_pos, hud_sector,
						a_border_p * sector_alphamod * rm_skin_progress_border_overcharge_alpha,
						c_border_p * rm_skin_progress_border_overcharge_colormul + rm_skin_progress_border_overcharge_colormod);
		} else {
			rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector_p * sector_alphamod, c_sector_p, hud_sector_drawflag);
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border_p * sector_alphamod, c_border_p);
		}
		drawresetcliparea();
		break;
	case 1: // Use the border for progressbar, rest as background
		rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector * sector_alphamod, c_sector, hud_sector_drawflag);
		rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border * sector_alphamod * prog_bgalpha, c_border);
		if (overcharge)
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border_p * sector_alphamod, c_border_p);

		rm_hud_get_sector_border_clip_area(hud_sector_pos, hud_sector);
		drawsetcliparea(rm_hud_sector_clip_pos_x + rm_hud_sector_clip_size_x * (1-prog) * invert, rm_hud_sector_clip_pos_y, rm_hud_sector_clip_size_x * prog, rm_hud_sector_clip_size_y);
		if (overcharge) {
			if (rm_skin_progress_border_overcharge_alpha)
				rm_skin_draw_borders(hud_sector_pos, hud_sector,
								a_border_p * sector_alphamod * rm_skin_progress_border_overcharge_alpha,
								c_border_p * rm_skin_progress_border_overcharge_colormul + rm_skin_progress_border_overcharge_colormod);
		} else
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border_p * sector_alphamod, c_border_p);

		drawresetcliparea();
		break;
	case 2: // Draw border with full opacity, use the rest as progressbar
		rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector * sector_alphamod * prog_bgalpha, c_sector, hud_sector_drawflag);
		if (overcharge)
			rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector_p * sector_alphamod, c_sector_p, hud_sector_drawflag);

		rm_hud_get_sector_clip_area(hud_sector_pos, hud_sector);
		drawsetcliparea(rm_hud_sector_clip_pos_x + rm_hud_sector_clip_size_x * (1-prog) * invert, rm_hud_sector_clip_pos_y, rm_hud_sector_clip_size_x * prog, rm_hud_sector_clip_size_y);
		if (overcharge) {
			if (rm_skin_progress_sector_overcharge_alpha)
				rm_skin_draw_sector(hud_sector_pos, hud_sector,
								a_sector_p * sector_alphamod * rm_skin_progress_sector_overcharge_alpha,
								c_sector_p * rm_skin_progress_sector_overcharge_colormul + rm_skin_progress_sector_overcharge_colormod,
								hud_sector_drawflag);
		} else
			rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector_p * sector_alphamod, c_sector_p, hud_sector_drawflag);

		drawresetcliparea();
		rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border * sector_alphamod, c_border);
		break;
	case 3: // Use the border for the normal progress bar and the sector background for overcharge
		rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector * sector_alphamod, c_sector, hud_sector_drawflag);
		if (overcharge) {
			rm_hud_get_sector_clip_area(hud_sector_pos, hud_sector);
			drawsetcliparea(rm_hud_sector_clip_pos_x + rm_hud_sector_clip_size_x * (1-prog) * invert, rm_hud_sector_clip_pos_y, rm_hud_sector_clip_size_x * prog, rm_hud_sector_clip_size_y);
			if (rm_skin_progress_sector_overcharge_alpha)
				rm_skin_draw_sector(hud_sector_pos, hud_sector,
								a_sector_p * sector_alphamod * rm_skin_progress_sector_overcharge_alpha,
								c_sector_p * rm_skin_progress_sector_overcharge_colormul + rm_skin_progress_sector_overcharge_colormod,
								hud_sector_drawflag);

			drawresetcliparea();
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border * sector_alphamod * prog_bgalpha, c_border);
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border_p * sector_alphamod, c_border_p);
		} else {
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border * sector_alphamod * prog_bgalpha, c_border);
			rm_hud_get_sector_border_clip_area(hud_sector_pos, hud_sector);
			drawsetcliparea(rm_hud_sector_clip_pos_x + rm_hud_sector_clip_size_x * (1-prog) * invert, rm_hud_sector_clip_pos_y, rm_hud_sector_clip_size_x * prog, rm_hud_sector_clip_size_y);
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border_p * sector_alphamod, c_border_p);
			drawresetcliparea();
		}
		break;
	case 4:// Use the sector background for the normal progress bar and the border for overcharge
		rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector * sector_alphamod, c_sector, hud_sector_drawflag);
		if (overcharge) {
			rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector_p * sector_alphamod, c_sector_p, hud_sector_drawflag);
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border * sector_alphamod, c_border);
			rm_hud_get_sector_border_clip_area(hud_sector_pos, hud_sector);
			drawsetcliparea(rm_hud_sector_clip_pos_x + rm_hud_sector_clip_size_x * (1-prog) * invert, rm_hud_sector_clip_pos_y, rm_hud_sector_clip_size_x * prog, rm_hud_sector_clip_size_y);
			if (rm_skin_progress_border_overcharge_alpha)
				rm_skin_draw_borders(hud_sector_pos, hud_sector,
								a_border_p * sector_alphamod * rm_skin_progress_border_overcharge_alpha,
								c_border_p * rm_skin_progress_border_overcharge_colormul + rm_skin_progress_border_overcharge_colormod);

			drawresetcliparea();
		} else {
			rm_hud_get_sector_clip_area(hud_sector_pos, hud_sector);
			drawsetcliparea(rm_hud_sector_clip_pos_x + rm_hud_sector_clip_size_x * (1-prog) * invert, rm_hud_sector_clip_pos_y, rm_hud_sector_clip_size_x * prog, rm_hud_sector_clip_size_y);
			rm_skin_draw_sector(hud_sector_pos, hud_sector, a_sector_p * sector_alphamod, c_sector_p, hud_sector_drawflag);
			drawresetcliparea();
			rm_skin_draw_borders(hud_sector_pos, hud_sector, a_border * sector_alphamod, c_border);
		}
		break;
	}
	if (rm_skin_image_progress_head == "" || !rm_skin_progress_head_alpha)
		return;

	// TODO: more customization options here
	vector hpos = '0 0 0';
	vector hsize = rm_skin_size_progress_head;
	hsize_y = rm_hud_sector_clip_size_y;
	hsize_x *= 0.5;
	hpos_y = rm_hud_sector_clip_pos_y;
	hpos_x = rm_hud_sector_clip_pos_x + rm_hud_sector_clip_size_x*(invert ? 1 - prog : prog) - hsize_x * 0.5;
	float a = rm_skin_progress_head_alpha;
	if (prog > 0.90)
		a *= (1 - prog) / 0.10;
	else if (prog < 0.10)
		a *= 1 - (0.10 - prog) / 0.10;

	if (a) drawpic(hpos, rm_skin_image_progress_head, hsize, rm_skin_progress_head_color, a, VM_DRAWFLAG_NORMAL);
}

float(float i) rm_hud_get_ammo_low {
	switch (i) {
	case 0: return weapon_ammo_shells_low;
	case 1: return weapon_ammo_bullets_low;
	case 2: return weapon_ammo_rockets_low;
	case 3: return weapon_ammo_cells_low;
	}
	return 0;
}

float(float i) rm_hud_get_ammo_stat {
	switch (i) {
	case 0: return VM_STAT_SHELLS;
	case 1: return VM_STAT_NAILS;
	case 2: return VM_STAT_ROCKETS;
	case 3: return VM_STAT_CELLS;
	}
	return -1;
}

float(float i) rm_hud_get_ammo_item_code {
	switch(i) {
	case 0: return ITEM_SHELLS;
	case 1: return ITEM_NAILS;
	case 2: return ITEM_ROCKETS;
	case 3: return ITEM_CELLS;
	}
	return -1;
}

string(float i) rm_hud_get_ammo_picture {
	switch(i) {
	case 0: return "gfx/hud/sb_shells";
	case 1: return "gfx/hud/sb_bullets";
	case 2: return "gfx/hud/sb_rocket";
	case 3: return "gfx/hud/sb_cells";
	}
	return "";
}

float rm_hud_ammo_progress;
float rm_hud_ammo_notify_time;
float rm_hud_hg_nadecount_update;
float rm_hud_hg_nadecount2_update;
float rm_hud_ammo_last;
float rm_hud_hg_maxcd;
float rm_hud_hg_maxcd2;

vector(float h, float a, float armorblock) rm_hud_healtharmor_maxdamage {
	// NOTE: we'll always choose the SMALLER value...
	float healthdamage, armordamage, armorideal;
	vector v;
	if (armorblock < 1) {
		healthdamage = (h - 1) / (1 - armorblock); // damage we can take if we could use more health
		armordamage = a + (h - 1); // damage we can take if we could use more armor
		armorideal = healthdamage * armorblock;
	} else {
		healthdamage = a + h;
		armordamage = a + h;
		armorideal = healthdamage;
	}
	v_y = armorideal;
	if (armordamage < healthdamage) {
		v_x = armordamage;
		v_z = 1;
	} else {
		v_x = healthdamage;
		v_z = 0;
	}
	return v;
}

void(vector pos, float hgtype, float hgammo, float regen, float regenrate, float regenmax, float regenpaused, float hgcd, float hgcdmax) rm_hud_draw_nadget_regen_sector {
	string hgicon = nadget_TypeToIcon(hgtype, TRUE, (rm_active && (getstati(STAT_RUNES) & RM_BUFFS_ADEPT)));
	vector hgcolor = '1 1 1' - '0.3 0.8 0.8' * regenpaused;
	vector hgsize = '32 32 0';
	if (hgcd > 0) {
		float cdh = hgsize_y * (hgcd / hgcdmax);
		drawsetcliparea(pos_x, pos_y, hgsize_x, cdh);
		drawpic(pos, hgicon, hgsize, hgcolor, sbar_alpha_fg * 0.3, VM_DRAWFLAG_NORMAL);
		drawsetcliparea(pos_x, pos_y + cdh, hgsize_x, hgsize_y);
		drawpic(pos, hgicon, hgsize, hgcolor, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
		drawresetcliparea();
	} else {
		drawpic(pos, hgicon, hgsize, hgcolor, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
	}
	sbar_draw_num(pos + '26 5 0', hgammo, 3, 0, 24, '1 1 1' - '0 1 1' * (!hgammo), 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
	if (CVAR(rm_shownadgetregen) && rm_active) {
		string hgtxt;
		float rtime;
		if (regenrate) {
			rtime = regen * regenmax / regenrate;
			hgtxt = ftos(rtime);
			float dotpos = strstrofs(hgtxt, ".", 0);
			if (dotpos >= 0)
				hgtxt = str_sub(hgtxt, 0, dotpos + 2);
			else
				hgtxt = strcat(hgtxt, ".0");
		} else {
			float rpercent = 1 - regen;
			if (rpercent <= 0)
				return;

			if (rpercent >= 0.7)
				rtime = 0;
			else if(rpercent >= 0.5)
				rtime = 5;
			else
				rtime = 10;

			hgtxt = strcat(ftos(rint(rpercent * 100)), "%");
		}
		drawfont = sbar_bigfont;
		float tsize = hgsize_x / stringwidth(hgtxt, FALSE);
		drawstring(pos + '0.5 0 0' * (RM_HUD_SECWIDTH_NORMAL - hgsize_x) + '0 0.5 0' * (hgsize_y - tsize), hgtxt, '1 1 0' * tsize, '1 0 0' + '0 1 0' * (rtime >= 5) + '0 0 1' * (rtime >= 10), 1, VM_DRAWFLAG_NORMAL);
		drawfont = sbar_font;
	}
}

void(string s) rm_hud_draw_name {
	vector pos = '0 0 0';
	drawfont = sbar_bigfont;
	pos_y = CVAR(vid_conheight) - 50 - sbar_fontsize_y * 2;
	drawcolorcodedstring(pos, s, sbar_fontsize * 2, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
	drawfont = sbar_font;
}

float rm_hud_draw_server_info_movealpha;
void(void) rm_hud_draw_server_info {
	if (sbar_showscores) {
		rm_hud_draw_server_info_movealpha = 0;
		return;
	}
	if(pmove_vel_x || pmove_vel_y || pmove_vel_z)
		rm_hud_draw_server_info_movealpha = approach(rm_hud_draw_server_info_movealpha, 1, 3 * frametime);
	else
		rm_hud_draw_server_info_movealpha = approach(rm_hud_draw_server_info_movealpha, 0, 3 * frametime);

	vector pos = '0 0.6 0' * CVAR(vid_conheight);
	float a = 0.5 * (1 - sbar_scoreboard_fade_alpha - rm_hud_draw_server_info_movealpha);
	if (a <= 0)
		return;

	vector sz_big  = sbar_fontsize_spec * a * 2;
	vector sz_norm = sbar_fontsize * a * 2;
	drawfont = sbar_bigfont;
	draw_string_colorcoded_center(pos, main_hostname, sz_big, a, VM_DRAWFLAG_NORMAL);
	pos_y += sz_big_y + sz_norm_y * 0.5;
	drawfont = sbar_font;
	draw_string_center(pos, main_rexuiz_info, sz_norm, '1 0.6 0', a, VM_DRAWFLAG_NORMAL);
	pos_y += sz_norm_y * 2;
	draw_string_colorcoded_center(pos, strcat("Playing ^5", game_type_name_long(game_type), " ^7on ^2", map_shortname), sz_norm, a, VM_DRAWFLAG_NORMAL);
	if (main_motd == "")
		return;

	pos_y += sz_big_y * 1.5;
	drawfont = sbar_bigfont;
	draw_string_colorcoded_center(pos, "Message of The Day", sz_big, a, VM_DRAWFLAG_NORMAL);
	pos_y += sz_big_y + sz_norm_y * 0.5;
	drawfont = sbar_font;
	float n = tokenizebyseparator(main_motd, "\n");
	float i;
	for (i = 0; i < n; ++i) {
		draw_string_colorcoded_center(pos, argv(i), sz_norm, a, VM_DRAWFLAG_NORMAL);
		pos_y += sz_norm_y;
	}
}

float rm_hud_powerups_enabled;

void(vector sectorpos) rm_hud_powerups_draw {
	if not(rm_hud_powerups_enabled)
		return;

	string str_icon = "gfx/hud/sb_str", inv_icon = "gfx/hud/sb_invinc", str_icon2 = "", str_icon3 = "", inv_icon2 = "", inv_icon3 = "";
	vector pos, numpos;
	vector bottom;
	bottom_x = CVAR(vid_conwidth) / 2;
	bottom_y = CVAR(vid_conheight);
	bottom_z = 0;
	vector picsize;
	float strength_time, strength_time2 = 0, strength_time3 = 0, invincibility_time, invincibility_time2 = 0, invincibility_time3 = 0, countdown_fontsize;
	picsize = '22 22 0';
	pos = sectorpos;
	pos_y -= 1;
	numpos = pos + '8 10 0';
	countdown_fontsize = 14;
	strength_time = getstatf(STAT_STRENGTH_FINISHED);
	invincibility_time = getstatf(STAT_INVINCIBLE_FINISHED);
	if not(strength_time) {
		strength_time = getstatf(STAT_INVISIBILITY_FINISHED);
		if (strength_time) {
			strength_time -= time;
			str_icon = "gfx/hud/sb_invisibility";
			strength_time2 = getstatf(STAT_AKIMBO_FINISHED);
			if (strength_time2) {
				strength_time2 -= time;
				str_icon2 = "gfx/hud/sb_akimbo";
			}
		} else {
			strength_time = getstatf(STAT_AKIMBO_FINISHED);
			if (strength_time) {
				strength_time -= time;
				str_icon = "gfx/hud/sb_akimbo";
			}
		}
	} else {
		strength_time -= time;
		strength_time2 = getstatf(STAT_INVISIBILITY_FINISHED);
		if (strength_time2) {
			strength_time2 -= time;
			str_icon2 = "gfx/hud/sb_invisibility";
			strength_time3 = getstatf(STAT_AKIMBO_FINISHED);
			if (strength_time3) {
				strength_time3 -= time;
				str_icon3 = "gfx/hud/sb_akimbo";
			}
		} else {
			strength_time2 = getstatf(STAT_AKIMBO_FINISHED);
			if (strength_time2) {
				strength_time2 -= time;
				str_icon2 = "gfx/hud/sb_akimbo";
			}
		}
	}
	if not(invincibility_time) {
		invincibility_time = getstatf(STAT_SPEED_FINISHED);
		if (invincibility_time) {
			invincibility_time -= time;
			inv_icon = "gfx/hud/sb_speed";
			invincibility_time2 = getstati(STAT_FUEL);
			if (invincibility_time2) {
				inv_icon2 = "gfx/hud/sb_fuel";
			}
		} else {
			invincibility_time = getstati(STAT_FUEL);
			if (invincibility_time)
				inv_icon = "gfx/hud/sb_fuel";
		}
	} else {
		invincibility_time -= time;
		invincibility_time2 = getstatf(STAT_SPEED_FINISHED);
		if (invincibility_time2) {
			invincibility_time2 -= time;
			inv_icon2 = "gfx/hud/sb_speed";
			invincibility_time3 = getstati(STAT_FUEL);
			if (invincibility_time3) {
				inv_icon3 = "gfx/hud/sb_fuel";
			}
		} else {
			invincibility_time2 = getstati(STAT_FUEL);
			if (invincibility_time2)
				inv_icon2 = "gfx/hud/sb_fuel";
		}
	}
	if (strength_time) {
		if (strength_time > 0) {
			if (strength_time < 5) {
				draw_pic_expanding_two(pos, str_icon, picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE,
					bound(0, (ceil(strength_time) - strength_time) / 0.5, 1));
			} else {
				drawpic(pos, str_icon, picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
			}
			if (ceil(strength_time) < 10)
				numpos_x -= countdown_fontsize;

			sbar_draw_num(numpos, ceil(strength_time), 2, 0, countdown_fontsize, '1 1 1', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
		} else if(strength_time > -1) {
			draw_pic_expanding(pos, str_icon, picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE,
				bound(0, -strength_time / 0.5, 1));
		}
		if (strength_time2) {
			drawpic(pos + '30 0 0', str_icon2, '12 12 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
			sbar_draw_num(pos + '30 2 0', ceil(strength_time2), 2, 0, 8, '1 1 1', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
			if (strength_time3) {
				drawpic(pos + '36 16 0', str_icon3, '6 6 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
				sbar_draw_num(pos + '34 14 0', ceil(strength_time3), 2, 0, 6, '1 1 1', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
			}
		}
	}
	pos_x += 80;
	numpos = pos - '16 -10 0';
	//invincibility
	if (invincibility_time) {
		if (invincibility_time > 0) {
			if (invincibility_time < 5) {
				draw_pic_expanding_two(pos, inv_icon, picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE,
					bound(0, (ceil(invincibility_time) - invincibility_time) / 0.5, 1));
			} else {
				drawpic(pos, inv_icon, picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
			}
			sbar_draw_num(numpos, ceil(invincibility_time), 2, 0, countdown_fontsize, '1 1 1', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
		} else if(invincibility_time > -1) {
			draw_pic_expanding(pos, inv_icon, picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE,
				bound(0, -invincibility_time / 0.5, 1));
		}
		if (invincibility_time2) {
			drawpic(pos + '-30 0 0', inv_icon2, '12 12 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
			sbar_draw_num(pos + '-30 2 0', ceil(invincibility_time2), 2, 0, 8, '1 1 1', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
			if (invincibility_time3) {
				drawpic(pos + '-30 16 0', inv_icon3, '6 6 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
				sbar_draw_num(pos + '-30 14 0', ceil(invincibility_time3), 2, 0, 6, '1 1 1', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
			}
		}
	}
	if (sbar_keys_is_powerups)
	if (sbar_stat_items & ITEM_KEYS) {
		pos = sectorpos;
		if (sbar_stat_items & ITEM_KEY1) {
			drawpic(pos + (strength_time ? '0 -32 0' : '0 0 0'), "gfx/hud/sb_kh_blue", picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
		}
		if (sbar_stat_items & ITEM_KEY2) {
			drawpic(pos + ((strength_time2 || invincibility_time2) ? '40 -32 0' : '40 0 0'), "gfx/hud/sb_kh_yellow", picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
		}
		if (sbar_stat_items & ITEM_KEY3) {
			drawpic(pos + (invincibility_time ? '80 -32 0' : '80 0 0'), "gfx/hud/sb_kh_red", picsize, '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_ADDITIVE);
		}
	}
}

float rm_hud_vhealth = 0;
float rm_hud_powerups_fadetime;
float rm_hud_powerups_appeartime;
float rm_hud_powerups_finalstate;
float rm_hud_powerups_state;
void(void) rm_hud_draw {
	float hgregen = 0;
	float hgregen2 = 0;
	vector slice_basecolor = rm_skin_line_color;
	float slice_basealpha = rm_skin_line_alpha;
	float border_basealpha = rm_skin_border_alpha;
	vector color, hudline = '0 0 0', hudline_pos = '0 0 0', hud_sector = '0 0 0', hud_sector_pos = '0 0 0';
	float linedrawn = 0;
	rm_hud_flash_apply(slice_basecolor, slice_basealpha, TRUE, rm_skin_flash_line_imod, rm_skin_flash_line_amod);
	slice_basecolor = rm_hud_flash_resultcolor;
	slice_basealpha = rm_hud_flash_resultalpha;
	float sector_gap, sector_vgap, sector_sgap;
	float bw_left, bw_right;
	vector sector_basecolor = rm_skin_sector_color;
	vector border_basecolor = rm_skin_border_color;
	float sector_basealpha = rm_skin_sector_alpha;
	float sector_teamalpha = sector_basealpha;
	float border_teamalpha = border_basealpha;
	float sector_alphamod = 1;
	float hud_sector_drawflag = VM_DRAWFLAG_NORMAL;
	float ammosector_pos = 0, nadesector_pos = 0, nadesector2_pos = 0, next_sector;
	vector scoresector_pos = SBAR_SCORE_POSITION_DEFAULT, scoresector_size = '0 0 0';
	vector game_info_pos = '0 0 0', game_info_size = '0 0 0';
	vector powerup_pos = '0 0 0';
	vector base_teamcolor;
	float hgbonus = getstati(STAT_HGBONUSTYPE);
	float hgtype = (hgbonus ? hgbonus : getstati(STAT_HGTYPE));
	if (view_spectatee_status) {
		if (view_observer_status) {
			RM(rm_hud_draw_server_info());
		} else
			rm_hud_draw_name(player_name(view_spectatee_status - 1));
	}
	if (hgtype && !hgbonus)
		hgregen = sbar_nadget_regen(STAT_HGREGEN, STAT_HGREGENMAX);

	float hgtype2 = getstati(STAT_HGTYPE2);
	if (hgtype2)
		hgregen2 = sbar_nadget_regen(STAT_HGREGEN2, STAT_HGREGENMAX2);

	if (CVAR(rm_hud_healthcolor)) {
		base_teamcolor = rm_hud_healtharmor_maxdamage(getstati(VM_STAT_HEALTH), getstati(VM_STAT_ARMOR), sbar_armor_block_percentage);
		base_teamcolor = view_healthcolor(base_teamcolor_x);
	} else if (team_teams > 1) {
		base_teamcolor = team_rgb(team_my);
	} else {
		base_teamcolor_x = CVAR(sbar_color_bg_r);
		base_teamcolor_y = CVAR(sbar_color_bg_g);
		base_teamcolor_z = CVAR(sbar_color_bg_b);
	}
	vector sector_teamcolor = (base_teamcolor + rm_skin_sector_teamcolor_mod + rm_skin_get_team_color_mod_sector(team_my)) * rm_skin_sector_teamcolor_brightness;
	vector border_teamcolor = (base_teamcolor + rm_skin_border_teamcolor_mod + rm_skin_get_team_color_mod_border(team_my)) * rm_skin_border_teamcolor_brightness;
	rm_hud_flash_apply(border_teamcolor, border_teamalpha, TRUE, rm_skin_flash_border_imod, rm_skin_flash_border_amod);
	border_teamcolor = rm_hud_flash_resultcolor;
	border_teamalpha = rm_hud_flash_resultalpha;
	rm_hud_flash_apply(sector_teamcolor, sector_teamalpha, TRUE, rm_skin_flash_sector_imod, rm_skin_flash_sector_amod);
	sector_teamcolor = rm_hud_flash_resultcolor;
	sector_teamalpha = rm_hud_flash_resultalpha;
	vector sector_mod = '0 0 0';
	bw_left = rm_skin_get_border_width(RM_SKIN_BORDER_LEFT);
	bw_right = rm_skin_get_border_width(RM_SKIN_BORDER_RIGHT);
	if (CVAR(cl_rm_hud_alt)) {
		sector_gap   = rm_skin_sector_gap_alt_x      + rm_skin_sector_gap_fract_alt_x      * CVAR(vid_conwidth);
		sector_vgap  = rm_skin_sector_gap_alt_y      + rm_skin_sector_gap_fract_alt_y      * CVAR(vid_conheight);
		sector_sgap  = rm_skin_sector_gap_screen_alt + rm_skin_sector_gap_screen_fract_alt * CVAR(vid_conwidth);
	} else {
		sector_gap   = rm_skin_sector_gap_x          + rm_skin_sector_gap_fract_x          * CVAR(vid_conwidth);
		sector_vgap  = rm_skin_sector_gap_y          + rm_skin_sector_gap_fract_y          * CVAR(vid_conheight);
		sector_sgap  = rm_skin_sector_gap_screen     + rm_skin_sector_gap_screen_fract     * CVAR(vid_conwidth);
	}
	sbar_bottom_y -= 10;
	sbar_bottomleft_y -= 10;
	sbar_bottomright_y -= 10;
	float armor, health;
	armor = getstati(VM_STAT_ARMOR);
	health = getstati(VM_STAT_HEALTH);
	float deathorobserver = (health < 1 || view_observer_status);
	//float stat_items = getstati(STAT_ITEMS);
	float stat_weapons = getstati(STAT_WEAPONS);
	float fade = 3.2 - 2 * (time - sbar_weapons_time);
	fade = bound(0.7, fade, 1);
	vector bg_size; // hud background size
	bg_size = '1600 58 0';
	vector s_health = '0 0 0';
	float isclip = getstati(STAT_BULLETS_LOADED);
	hudline_y = 15;
	hudline_pos_y = sbar_bottom_y - 24;
	hud_sector_y = 21;
	hud_sector_pos_y = sbar_bottom_y - 27;
	vector mxdmg = rm_hud_healtharmor_maxdamage(getstati(VM_STAT_HEALTH), getstati(VM_STAT_ARMOR), sbar_armor_block_percentage);
	rm_hud_vhealth += (min(mxdmg_x + 1, sbar_health_nice * 2) - rm_hud_vhealth) * frametime * 10;
	rm_hud_ammo_progress = -1;
	float a; // i will be the ammo type (already declared), a will contain how much ammo there is of type i
	float a_unused = 0;
	float a_none = TRUE;
	float i;
	if not(deathorobserver) {
		for (i = 0; i < 4; ++i) {
			a = getstati(rm_hud_get_ammo_stat(i));
			if (sbar_stat_items & rm_hud_get_ammo_item_code(i)) {
				if (isclip || a > 0)
					a_none = FALSE;

				if not(isclip)
					++a_unused;
			} else if (a <= 0) {
				++a_unused;
			} else {
				if not(CVAR(sbar_showcurrentammo))
					a_none = FALSE;
			}
			if (isclip && ((rm_hud_get_ammo_item_code(i) & sbar_stat_items))) {
				rm_hud_ammo_progress = bound(0, (1 - isclip / getstati(STAT_BULLETS_LOADED_MAX)), 1);
			}
		}
	}
	float pw_alpha = 0;
	rm_hud_powerups_enabled = ((sbar_stat_items & ITEM_POWERUPS) ? 1 : 0);
	if not(rm_hud_powerups_enabled)
	if (sbar_keys_is_powerups) {
		rm_hud_powerups_enabled = ((sbar_stat_items & ITEM_KEYS) ? 1 : 0);
	}
	if (rm_hud_powerups_enabled != rm_hud_powerups_state) {
		if (rm_hud_powerups_enabled)
			rm_hud_powerups_appeartime = time;
		else
			rm_hud_powerups_fadetime = time;

		rm_hud_powerups_state = rm_hud_powerups_enabled;
	}
	if (rm_hud_powerups_state != rm_hud_powerups_finalstate) {
		if (rm_hud_powerups_state) {
			pw_alpha = 1 - bound(0, 1 - 4 * (time - rm_hud_powerups_appeartime), 1);
			if(pw_alpha >= 1)
				rm_hud_powerups_finalstate = rm_hud_powerups_state;
		} else {
			pw_alpha = bound(0, 1 - 4 * (time - rm_hud_powerups_fadetime), 1);
			if (!pw_alpha)
				rm_hud_powerups_finalstate = rm_hud_powerups_state;
		}
	} else
		pw_alpha = rm_hud_powerups_finalstate;

	if (CVAR(cl_rm_hud_alt)) {/// RM hud layout
		if (rm_skin_line_full) {
			RM_HUD_LINE_SLICE({
				hudline_pos_x = 0;
				hudline_x = sbar_topright_x;
			})
		}
		float thlimit = 0;
		// we_need_to_go_wider.jpg
		rm_hud_game_info_wide = 0;
		if not(deathorobserver) {
			// pre-healtharmor
			RM_HUD_LINE_SLICE({
				hudline_x = sector_sgap - bw_left;
			})
			// healtharmor
			{
				hud_sector_x = RM_HUD_SECWIDTH_HEALTH;
				hud_sector_pos_x = sector_sgap;
				sector_mod = '0 0 0'; //'-1 0 0';
				s_health = hud_sector_pos;
			}
			rm_hud_dmgtakenorigin = '1 0 0' * (hud_sector_pos_x + 0.5 * hud_sector_x) + '0 1 0' * hud_sector_pos_y;
			rm_hud_draw_progress_bar_sector(bound(0.01, rm_hud_vhealth/ sbar_health_nice, 2), hud_sector_pos, hud_sector,
					RM_HUD_BG_SECTOR_TEAM, RM_HUD_BG_BORDER_TEAM, RM_HUD_A_SECTOR_TEAM, RM_HUD_A_BORDER_TEAM,
					RM_HUD_BG_SECTOR_PROGRESS, RM_HUD_BG_BORDER_PROGRESS, RM_HUD_A_SECTOR_PROGRESS, RM_HUD_A_BORDER_PROGRESS,
					sector_alphamod, hud_sector_drawflag, 0);
			// healtharmor | ammo
			RM_HUD_LINE_SLICE({
				hudline_x = sector_gap - bw_right - bw_left;
				hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
			})
			// ammo
			ammosector_pos = hud_sector_pos_x = hudline_pos_x - bw_right + sector_gap;
			hud_sector_x = RM_HUD_SECWIDTH_NORMAL;
			if (a_none) {
				RM_HUD_LINE_SLICE({
					hudline_pos_x = hud_sector_pos_x - bw_left;
					hudline_x = hud_sector_x + bw_right + bw_left;
				})
			} else {
				sector_mod = '0 0 0';
				thlimit = hud_sector_pos_x + hud_sector_x + sector_gap;
				if (rm_hud_ammo_progress)
					rm_hud_draw_progress_bar_sector(rm_hud_ammo_progress, hud_sector_pos, hud_sector,
							RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER,
							RM_HUD_BG_SECTOR_PROGRESS, RM_HUD_BG_BORDER_PROGRESS, RM_HUD_A_SECTOR_PROGRESS, RM_HUD_A_BORDER_PROGRESS,
							sector_alphamod, hud_sector_drawflag, 0);
				else { RM_HUD_LINE_SECTOR({}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER) }
			}
			if (hgtype) if (ammosector_pos + (RM_HUD_SECWIDTH_NORMAL + sector_gap) * 2 < sbar_bottomright_x - sector_sgap - sector_gap - RM_HUD_SECWIDTH_NORMAL * 2) {
				// ammo | nades
				RM_HUD_LINE_SLICE({
					hudline_x = sector_gap - bw_right - bw_left;
					hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
				})
				// nades
				nadesector_pos = hud_sector_pos_x = hudline_pos_x - bw_right + sector_gap;
				hud_sector_x = RM_HUD_SECWIDTH_NORMAL;
				sector_mod = '0 0 0';
				sector_alphamod = 1;
				rm_hud_draw_progress_bar_sector(1-hgregen, hud_sector_pos, hud_sector,
						RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER,
						RM_HUD_BG_SECTOR_PROGRESS, RM_HUD_BG_BORDER_PROGRESS, RM_HUD_A_SECTOR_PROGRESS, RM_HUD_A_BORDER_PROGRESS,
						sector_alphamod, hud_sector_drawflag, bound(0, time - rm_hud_hg_nadecount_update, 1));
				if (hgtype2) {
					RM_HUD_LINE_SLICE({
						hudline_x = sector_gap - bw_right - bw_left;
						hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
					})
					nadesector2_pos = hud_sector_pos_x = hudline_pos_x - bw_right + sector_gap;
					rm_hud_draw_progress_bar_sector(1-hgregen2, hud_sector_pos, hud_sector,
							RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER,
							RM_HUD_BG_SECTOR_PROGRESS, RM_HUD_BG_BORDER_PROGRESS, RM_HUD_A_SECTOR_PROGRESS, RM_HUD_A_BORDER_PROGRESS,
							sector_alphamod, hud_sector_drawflag, bound(0, time - rm_hud_hg_nadecount2_update, 1));
				}
				thlimit = hud_sector_pos_x + hud_sector_x + sector_gap;
			}
		}
		// separator slice:
		float thwidth = (rm_hud_game_info_wide ? RM_HUD_SECWIDTH_WIDE : RM_HUD_SECWIDTH_NORMAL);
		next_sector = sbar_bottom_x - thwidth * 0.5;
		float low = (hud_sector_x + hud_sector_pos_x + sector_gap > next_sector);
		if (low) {
			next_sector = sbar_bottomright_x - RM_HUD_SECWIDTH_NORMAL - thwidth - sector_sgap - sector_gap;
			if (next_sector < thlimit) {
				thwidth = RM_HUD_SECWIDTH_NORMAL;
				rm_hud_game_info_wide = 0;
				next_sector = sbar_bottomright_x - RM_HUD_SECWIDTH_NORMAL - thwidth - sector_sgap - sector_gap;
			}
		}
		RM_HUD_LINE_SLICE({
			hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
			hudline_x = sbar_topright_x - hudline_pos_x - (sbar_bottomright_x - next_sector) - bw_left;
		})
		// teamhud
		hud_sector_x = thwidth;
		hud_sector_pos_x = next_sector;
		if (sbar_score_draw != sbar_nothing_draw && sbar_game_hud != sbar_nothing_draw) {
			RM_HUD_LINE_SECTOR({
				sector_mod = '0 0 0';
			}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, (rm_hud_game_info_enabled ? RM_HUD_A_SECTOR : 0), (rm_hud_game_info_enabled ? RM_HUD_A_BORDER : 0))
			if (rm_hud_game_info_enabled) {
				game_info_pos = hud_sector_pos - '0 8 0';
				game_info_size = hud_sector + '0 16 0';
			} else {
				hud_sector_pos_x = next_sector;
				hud_sector_x = -bw_right - bw_left;
			}
		} else {
			hud_sector_pos_x = next_sector;
			hud_sector_x = -bw_right - bw_left;
		}
		if (!low) {
			// teamhud | powerups
			next_sector = sbar_bottomright_x - RM_HUD_SECWIDTH_NORMAL * 2 - sector_gap - sector_sgap;
			RM_HUD_LINE_SLICE({
				hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
				hudline_x = sbar_topright_x - hudline_pos_x - (sbar_bottomright_x -
						(sbar_bottomright_x - RM_HUD_SECWIDTH_NORMAL - sector_sgap)) - bw_left;
			})
			// powerups
			if (pw_alpha) {
				RM_HUD_LINE_SECTOR({
					hud_sector_x = RM_HUD_SECWIDTH_NORMAL;
					hud_sector_pos_x = next_sector;
					powerup_pos = hud_sector_pos;
					sector_mod = '0 0 0';
					sector_alphamod = pw_alpha;
				}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER)
			}
			sector_alphamod = 1;
			// powerups | scores
			if not(!rm_hud_powerups_enabled || rm_hud_powerups_enabled != rm_hud_powerups_finalstate) {
				RM_HUD_LINE_SLICE({
					hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
					hudline_x = sector_gap - bw_right - bw_left;
				})
			}
			// scores
			RM_HUD_LINE_SECTOR({
				hud_sector_x = RM_HUD_SECWIDTH_NORMAL;
				scoresector_pos_x = hud_sector_pos_x = next_sector + RM_HUD_SECWIDTH_NORMAL + sector_gap;
				scoresector_pos_y = hud_sector_pos_y;
				scoresector_pos_z = 0;
				scoresector_size = hud_sector;
				sector_mod = '0 0 0';
			}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER)
			rm_hud_scoresorigin = '1 0 0' * (hud_sector_pos_x + 0.5 * hud_sector_x) + '0 1 0' * hud_sector_pos_y;
		} else { // If we don't have enough space, display powerups above the scores sector
			// teamhud | scores
			next_sector = sbar_bottomright_x - RM_HUD_SECWIDTH_NORMAL - sector_sgap;
			RM_HUD_LINE_SLICE({
				hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
				hudline_x = sbar_topright_x - hudline_pos_x - (sbar_bottomright_x - next_sector) - bw_left;
			})
			// scores
			RM_HUD_LINE_SECTOR({
				hud_sector_x = RM_HUD_SECWIDTH_NORMAL;
				scoresector_pos_x = hud_sector_pos_x = next_sector;
				scoresector_pos_y = hud_sector_pos_y;
				scoresector_pos_z = 0;
				scoresector_size = hud_sector;
				sector_mod = '0 0 0';
			}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER)
			if (pw_alpha) {
				// powerups (drawn above scores)
				RM_HUD_LINE_SECTOR({
					hud_sector_pos_y = hud_sector_pos_y - hud_sector_y - sector_vgap;
					powerup_pos = hud_sector_pos;
					sector_alphamod = pw_alpha;
				}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER)
				sector_alphamod = 1;
			}
		}
		// post-scores
		RM_HUD_LINE_SLICE({
			hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
			hudline_x = sbar_topright_x;
		})
	} else { /// emulate the nexuiz layout
		float centersector;
		centersector = sbar_bottom_x - RM_HUD_SECWIDTH_HEALTH * 0.5;
		if (hgtype2)
			centersector -= (RM_HUD_SECWIDTH_NORMAL + sector_gap) * 0.5;

		ammosector_pos = centersector - RM_HUD_SECWIDTH_NORMAL - sector_gap;
		nadesector_pos = centersector + RM_HUD_SECWIDTH_HEALTH + sector_gap;
		nadesector2_pos = nadesector_pos + RM_HUD_SECWIDTH_NORMAL + sector_gap;
		float mindist_right = nadesector_pos + RM_HUD_SECWIDTH_NORMAL + sector_gap;
		if (hgtype2)
			mindist_right = nadesector2_pos + RM_HUD_SECWIDTH_NORMAL + sector_gap;

		if (rm_skin_line_full) {
			RM_HUD_LINE_SLICE({
				hudline_pos_x = 0;
				hudline_x = sbar_topright_x;
			})
		}
		float left_sgap = min(sector_sgap, ammosector_pos - sector_gap - RM_HUD_SECWIDTH_NORMAL);
		// we_need_to_go_wider.jpg
		rm_hud_game_info_wide = 0;
		// pre-teamhud
		RM_HUD_LINE_SLICE({
			hudline_x = left_sgap - bw_left;
			next_sector = hudline_x + bw_left;
		})
		// teamhud
		if (rm_hud_game_info_wide)
			hud_sector_x = RM_HUD_SECWIDTH_WIDE;
		else
			hud_sector_x = RM_HUD_SECWIDTH_NORMAL;

		hud_sector_pos_x = next_sector;
		if (sbar_score_draw != sbar_nothing_draw && sbar_game_hud != sbar_nothing_draw) {
			RM_HUD_LINE_SECTOR({
				sector_mod = '0 0 0';
			}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, (rm_hud_game_info_enabled ? RM_HUD_A_SECTOR : 0), (rm_hud_game_info_enabled ? RM_HUD_A_BORDER : 0))
			if (rm_hud_game_info_enabled) {
				game_info_pos = hud_sector_pos - '0 8 0';
				game_info_size = hud_sector + '0 16 0';
			} else {
				hud_sector_x = -bw_left - bw_right;
				hud_sector_pos_x = next_sector;
			}
		} else {
			hud_sector_x = -bw_left - bw_right;
			hud_sector_pos_x = next_sector;
		}
		if not(deathorobserver) {
			RM_HUD_LINE_SLICE({
				hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
				hudline_x = sbar_topright_x - hudline_pos_x - (sbar_bottomright_x - ammosector_pos) - bw_left;
			})
			// ammo
			hud_sector_pos_x = ammosector_pos;
			hud_sector_x = RM_HUD_SECWIDTH_NORMAL;
			if (a_none) {
				RM_HUD_LINE_SLICE({
					hudline_pos_x = hud_sector_pos_x - bw_left;
					hudline_x = hud_sector_x + bw_right + bw_left;
				})
			} else {
				sector_mod = '0 0 0';
				if (rm_hud_ammo_progress)
					rm_hud_draw_progress_bar_sector(-rm_hud_ammo_progress, hud_sector_pos, hud_sector,
							RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER,
							RM_HUD_BG_SECTOR_PROGRESS, RM_HUD_BG_BORDER_PROGRESS, RM_HUD_A_SECTOR_PROGRESS, RM_HUD_A_BORDER_PROGRESS,
							sector_alphamod, hud_sector_drawflag, 0);
				else { RM_HUD_LINE_SECTOR({}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER) }
			}
			// ammo | health-armor
			RM_HUD_LINE_SLICE({
				hudline_x = sector_gap - bw_left - bw_right;
				hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
			})
			// health-armor
			hud_sector_x = RM_HUD_SECWIDTH_HEALTH;
			hud_sector_pos_x = centersector;
			sector_mod = '0 0 0';
			s_health = hud_sector_pos;
			rm_hud_dmgtakenorigin = '1 0 0' * (hud_sector_pos_x + 0.5 * hud_sector_x) + '0 1 0' * hud_sector_pos_y;
			rm_hud_draw_progress_bar_sector(bound(0.01, rm_hud_vhealth/ sbar_health_nice, 2), hud_sector_pos, hud_sector,
					RM_HUD_BG_SECTOR_TEAM, RM_HUD_BG_BORDER_TEAM, RM_HUD_A_SECTOR_TEAM, RM_HUD_A_BORDER_TEAM,
					RM_HUD_BG_SECTOR_PROGRESS, RM_HUD_BG_BORDER_PROGRESS, RM_HUD_A_SECTOR_PROGRESS, RM_HUD_A_BORDER_PROGRESS,
					sector_alphamod, hud_sector_drawflag, 0);
			// health-armor | nades
			RM_HUD_LINE_SLICE({
				hudline_x = sector_gap - bw_left - bw_right;
				hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
			})
			if (hgtype) {
				// nades
				hud_sector_pos_x = nadesector_pos;
				hud_sector_x = RM_HUD_SECWIDTH_NORMAL;
				sector_mod = '0 0 0';
				sector_alphamod = 1;
				rm_hud_draw_progress_bar_sector(1-hgregen, hud_sector_pos, hud_sector,
						RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER,
						RM_HUD_BG_SECTOR_PROGRESS, RM_HUD_BG_BORDER_PROGRESS, RM_HUD_A_SECTOR_PROGRESS, RM_HUD_A_BORDER_PROGRESS,
						sector_alphamod, hud_sector_drawflag, bound(0, time - rm_hud_hg_nadecount_update, 1));
				if (hgtype2) {
					RM_HUD_LINE_SLICE({
						hudline_x = sector_gap - bw_left - bw_right;
						hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
					})
					hud_sector_pos_x = nadesector2_pos;
					rm_hud_draw_progress_bar_sector(1-hgregen2, hud_sector_pos, hud_sector,
							RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER,
							RM_HUD_BG_SECTOR_PROGRESS, RM_HUD_BG_BORDER_PROGRESS, RM_HUD_A_SECTOR_PROGRESS, RM_HUD_A_BORDER_PROGRESS,
							sector_alphamod, hud_sector_drawflag, bound(0, time - rm_hud_hg_nadecount2_update, 1));
				} else
					nadesector2_pos = 0;
			} else {
				nadesector_pos = 0;
				nadesector2_pos = 0;
				mindist_right = centersector + RM_HUD_SECWIDTH_HEALTH + sector_gap;
				hud_sector_pos_x = hudline_pos_x - bw_right + sector_gap;
				hud_sector_x = -bw_right - bw_left;
			}
		}
		// separator slice:
		next_sector = max(mindist_right, sbar_bottomright_x - RM_HUD_SECWIDTH_NORMAL - sector_sgap);
		RM_HUD_LINE_SLICE({
			hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
			hudline_x = sbar_topright_x - hudline_pos_x - (sbar_bottomright_x - next_sector) - bw_left;
		})
		// scores
		RM_HUD_LINE_SECTOR({
			hud_sector_x = RM_HUD_SECWIDTH_NORMAL;
			scoresector_pos_x = hud_sector_pos_x = next_sector;
			scoresector_pos_y = hud_sector_pos_y;
			scoresector_pos_z = 0;
			scoresector_size = hud_sector;
			sector_mod = '0 0 0';
		}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER)
		rm_hud_scoresorigin = '1 0 0' * (hud_sector_pos_x + 0.5 * hud_sector_x) + '0 1 0' * hud_sector_pos_y;
		if (pw_alpha) {
			// powerups (drawn above scores)
			RM_HUD_LINE_SECTOR({
				hud_sector_pos_y = hud_sector_pos_y - hud_sector_y - sector_vgap;
				powerup_pos = hud_sector_pos;
				sector_alphamod = pw_alpha;
			}, RM_HUD_BG_SECTOR, RM_HUD_BG_BORDER, RM_HUD_A_SECTOR, RM_HUD_A_BORDER)
			sector_alphamod = 1;
		}
		// post-scores
		RM_HUD_LINE_SLICE({
			hudline_pos_x = hud_sector_pos_x + hud_sector_x + bw_right;
			hudline_x = sbar_topright_x;
		})
	}
	if not(deathorobserver) {
		vector health_pos, armor_pos;
		health_pos = s_health + '2 -1 0';
		armor_pos = health_pos + '112 0 0';
		// armor
		float x = armor;
		if (x > 0) {
			if (x > 45) {
				drawpic(armor_pos + '-7 -4.5 0', "gfx/hud/sb_armor", '32 32 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
				sbar_draw_num_colored(armor_pos + '24 0 0', x, 24, sbar_alpha_fg);
			} else {
				drawpic(armor_pos + '-7 -4.5 0', "gfx/hud/sb_armor", '32 32 0', '1 1 1', (x+10)/55 * sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
				sbar_draw_num_colored(armor_pos + '26 0 0', x, 24, (x+10)/55 * sbar_alpha_fg);
			}
		}
		// health
		x = health;
		drawpic(health_pos + '0 -4.5 0', "gfx/hud/sb_health", '32 32 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
		sbar_draw_num_colored(health_pos + '26 0 0', x, 24, sbar_alpha_fg);
	// weapon icons
		sbar_weapons_draw(SBAR_WEAPONS_POSITION_DEFAULT, 1);
		// ammo
		sbar_ammo_low_draw();
		float a_offset = 0;
		a_unused = 4 - a_unused;
		vector pos = '0 0 0';
		for (i = 0; i < 4; ++i) {
			a = getstati(rm_hud_get_ammo_stat(i)); // how much ammo do we have of type i?
			float itemcode = rm_hud_get_ammo_item_code(i);
			if (a <= 0 && !(isclip && (sbar_stat_items & itemcode)))
				continue;

			if (CVAR(sbar_showcurrentammo) || CVAR(vid_conwidth) < 800) {
				if (sbar_stat_items & itemcode) {
					if (rm_hud_ammo_notify_time < time)
						rm_hud_ammo_notify_time = time + 1;
					else
						rm_hud_ammo_notify_time = 0;

					pos_y = 33;
					pos = sbar_bottom - pos;
					pos_x = ammosector_pos;
					drawpic(pos + '0 5 0', rm_hud_get_ammo_picture(i), '24 24 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
					if (!a) {
						if (sbar_stat_items & ITEM_UNLIMITED_WEAPON_AMMO)
							a = max(0, isclip);

						draw_pic_expanding(pos + '0 5 0', rm_hud_get_ammo_picture(i), '24 24 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_NORMAL, 1 - bound(0, (rm_hud_ammo_notify_time - time)*2, 1));
					}
					if (a <= rm_hud_get_ammo_low(i) && !isclip)
						sbar_draw_num(pos + '26 5 0', a, 3, 0, 24, '0.7 0 0', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
					else
						sbar_draw_num(pos + '26 5 0', a, 3, 0, 24, '1 1 1', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
				}
			} else {
				if ((sbar_stat_items & itemcode) || ((!CVAR(cl_rm_hud_alt) || CVAR(vid_conwidth) < 950) && a_unused == 4 && i == rm_hud_ammo_last)) {
					pos_y = sbar_bottom_y - 33;
					pos_x = ammosector_pos;
					rm_hud_ammo_last = i;
					drawpic(pos + '0 5 0', rm_hud_get_ammo_picture(i), '24 24 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
					if (a <= rm_hud_get_ammo_low(i) && !isclip)
						sbar_draw_num(pos + '26 5 0', a, 3, 0, 24, '0.7 0 0', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
					else
						sbar_draw_num(pos + '26 5 0', (isclip ? max(0, isclip) : a), 3, 0, 24, '1 1 1', 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
				}
				if ((isclip || !(sbar_stat_items & itemcode)) && !(sbar_stat_items & ITEM_UNLIMITED_WEAPON_AMMO) && (i != rm_hud_ammo_last || CVAR(cl_rm_hud_alt))) {
					pos_y = sbar_bottom_y - 43;
					pos_x = ammosector_pos - bw_left + ((RM_HUD_SECWIDTH_NORMAL + bw_right)/2) + a_offset - (42/2) * min(a_unused, ((CVAR(cl_rm_hud_alt) && CVAR(vid_conwidth) >= 950) ? 4 : 3));
					drawpic(pos, rm_hud_get_ammo_picture(i), '10 10 0', '1 1 1', sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
					if (isclip || a > rm_hud_get_ammo_low(i))
						sbar_draw_num(pos + '9 1 0', a, 3, 0, 10, '0.7 0.7 0.7', 0, sbar_alpha_fg * 0.7, VM_DRAWFLAG_NORMAL);
					else
						sbar_draw_num(pos + '9 1 0', a, 3, 0, 10, '0.7 0 0', 0, sbar_alpha_fg * 0.7, VM_DRAWFLAG_NORMAL);

					a_offset += 42;
				}
			}
		}
		if (rm_hud_ammo_progress < 0)
			rm_hud_ammo_progress = 0;

		// nades
		vector hgapos = '0 0 0';
		hgapos_y = CVAR(vid_conheight) - CVAR(vid_conheight)/7;
		float hgammo = (hgbonus ? getstati(STAT_HGBONUS) : getstati(STAT_HGAMMO));
		float hgdetons = getstati(STAT_HGDETONABLES);
		float hgcd, hgcd2 = 0;
		if (hgtype) {
			hgcd = getstatf(STAT_HGREFIRE) - servertime;
			if (hgcd > 0) {
				if (hgcd > rm_hud_hg_maxcd) rm_hud_hg_maxcd = hgcd;
			} else rm_hud_hg_maxcd = 0;
			if (hgtype2) {
				hgcd2 = getstatf(STAT_HGREFIRE2) - servertime;
				if (hgcd2 > 0) {
					if (hgcd2 > rm_hud_hg_maxcd2) rm_hud_hg_maxcd2 = hgcd2;
				} else rm_hud_hg_maxcd2 = 0;
			}
			if (nadesector_pos) {
				pos_y = 33;
				pos = sbar_bottom - pos;
				pos_x = nadesector_pos;
				rm_hud_draw_nadget_regen_sector(pos, hgtype, hgammo, hgregen, getstatf(STAT_HGREGENRATE), getstatf(STAT_HGREGENMAX), getstati(STAT_HGREGENPAUSED), hgcd, rm_hud_hg_maxcd);
				if (nadesector2_pos) {
					pos_x = nadesector2_pos;
					rm_hud_draw_nadget_regen_sector(pos, hgtype2, getstati(STAT_HGAMMO2), getstatf(STAT_HGREGEN2), getstatf(STAT_HGREGENRATE2), getstatf(STAT_HGREGENMAX2), getstati(STAT_HGREGENPAUSED2), hgcd2, rm_hud_hg_maxcd2);
				}
			} else {
				// HUD doesn't support the nade sector - fallback to the old display method
				if (hgammo)
					draw_string_colorcoded_center(hgapos, strcat(nadget_TypeToExpandedName(hgtype), "s: ^3", ftos(hgammo)), sbar_fontsize, 0.6, VM_DRAWFLAG_NORMAL);
				else
					draw_string_colorcoded_center(hgapos, strcat(nadget_TypeToExpandedName(hgtype), "s: ^1", ftos(hgammo)), sbar_fontsize, 0.6, VM_DRAWFLAG_NORMAL);

				if (hgregen && hgregen != 1) {
					vector hgrsize = '70 3 0';
					hgapos_y += 10;
					hgapos_x = (CVAR(vid_conwidth) - hgrsize_x) * 0.5;
					hgrsize_x *= hgregen;
					drawfill(hgapos, hgrsize, '1 1 1' - '0 0.5 0.5' * getstati(STAT_HGREGENPAUSED), 0.5, VM_DRAWFLAG_NORMAL);
				}
				if (hgtype2) {
					hgapos_y += 5;
					hgammo = getstati(STAT_HGAMMO2);
					if (hgammo)
						draw_string_colorcoded_center(hgapos, strcat(nadget_TypeToExpandedName(hgtype2), "s: ^3", ftos(hgammo)), sbar_fontsize, 0.6, VM_DRAWFLAG_NORMAL);
					else
						draw_string_colorcoded_center(hgapos, strcat(nadget_TypeToExpandedName(hgtype2), "s: ^1", ftos(hgammo)), sbar_fontsize, 0.6, VM_DRAWFLAG_NORMAL);

					if (hgregen2 && hgregen2 != 1) {
						vector hgrsize = '70 3 0';
						hgapos_y += 10;
						hgapos_x = (CVAR(vid_conwidth) - hgrsize_x) * 0.5;
						hgrsize_x *= hgregen2;
						drawfill(hgapos, hgrsize, '1 1 1' - '0 0.5 0.5' * getstati(STAT_HGREGENPAUSED), 0.5, VM_DRAWFLAG_NORMAL);
					}
				}
			}
			sbar_nadget_messages(hgtype, hgapos, hgdetons, hgammo);
		}
	}
	// draw scores and timer
	if (sbar_score_draw == sbar_nothing_draw) {
		sbar_game_hud(scoresector_pos - '0 8 0', scoresector_size + '0 16 0', 1);
	} else if ((scores_flags[ps_primary] & SCORE_FLAG_TIME) && team_teams <= 1) { // race/cts record display on HUD
		sbar_score_draw(scoresector_pos, scoresector_size, 1);
	} else {
		rm_hud_score_draw(scoresector_pos_x);
	}
	rm_hud_draw_ranking(sbar_bottomright - '150 105 0', '100 100 0');
	sbar_timer();
	// draw strength/invincibility icon and timer
	rm_hud_powerups_draw(powerup_pos);
	sbar_runes_draw();
	if (sbar_score_draw != sbar_nothing_draw)
		sbar_game_hud(game_info_pos, game_info_size, 1);
}

void(float p) rm_hud_score_draw {
	float score, distribution, leader = 0;
	vector score_pos, secondary_score_pos, distribution_color;
	entity tm, pl, me;
	if (view_spectatee_status > 0)
		me = player_slots[view_spectatee_status - 1];
	else
		me = player_slots[player_localentnum - 1];

	vector bottomright;
	bottomright_x = CVAR(vid_conwidth);
	bottomright_y = CVAR(vid_conheight);
	bottomright_z = 0;
	vector rpos, rsize = '100 100 0';
	rpos = bottomright;
	rpos_y -= 150;
	rpos_x -= 105;
	bottomright_x = p + RM_HUD_SECWIDTH_NORMAL + 8;
	score_pos = bottomright - '178 38 0';
	secondary_score_pos = score_pos + '72 0 0';
	if (team_teams <= 1) { // non-teamgames, except race/cts
		// me vector := [team/connected frags id]
		pl = player_list.sort_next;
		if (pl == me)
			pl = pl.sort_next;

		if (pl)
			distribution = me.(scores[ps_primary]) - pl.(scores[ps_primary]);
		else
			distribution = 0;

		score = me.(scores[ps_primary]);
		if (distribution >= 5) {
			distribution_color = '0 1 0';
			leader = 1;
		} else if(distribution >= 0) {
			distribution_color = '1 1 1';
			leader = 1;
		} else if(distribution >= -5)
			distribution_color = '1 1 0';
		else
			distribution_color = '1 0 0';

		score_pos = score_pos + ((score > 9) ? '24 0 0' : '0 0 0');
		secondary_score_pos = score_pos + '24 0 0' * 2.7 + '16 0 0' * (distribution > 9);
		sbar_draw_num(score_pos, score, 4, 0, 24, '1 1 1' * ((!leader) ? 1 : 0.8) + ((!leader) ? '0.2 0.2 0.2' : '0 0 0'), leader, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
		sbar_draw_num(secondary_score_pos, distribution, 4, 3, 16, distribution_color, 0, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
	} else { // teamgames
		float max_fragcount;
		max_fragcount = -999;
		float shift;
		float scale, scale2;
		for (tm = team_list.sort_next; tm; tm = tm.sort_next) {
			if (tm.team == TEAM_COLOR_SPECTATOR || !tm.team_size) // no players? don't display
				continue;

			score = tm.(teamscores[ts_primary]);
			leader = 0;
			if (score > max_fragcount)
				max_fragcount = score;

			if (tm.team == team_my) {
				if (score > 999) {
					shift = 2.75;
					scale = 0.5;
				} else if (score > 99) {
					shift = 2.25;
					scale = 0.666;
				} else if (score > 9) {
					shift = 1;
					scale = 1;
				} else {
					shift = 0;
					scale = 1;
				}
				if (max_fragcount == score)
					leader = 1;

				sbar_draw_num(score_pos + shift * '24 0 0', score, 4, 0, 24 * scale, team_rgb(tm.team) * ((!leader) ? 1 : 0.8) + ((!leader) ? '0.2 0.2 0.2' : '0 0 0'), leader, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
			} else {
				if (max_fragcount == score)
					leader = 1;

				if (team_my == TEAM_COLOR_SPECTATOR) {
					if (team_count_no_spectator == 2) {
						scale = 0.75;
					} else if (team_count_no_spectator == 3) {
						scale = 0.5;
					} else {
						scale = 0.4;
					}
				} else {
					if (team_count_no_spectator == 2) {
						scale = 1;
					} else if (team_count_no_spectator == 3) {
						scale = 0.7;
					} else {
						scale = 0.5;
					}
				}
				scale2 = scale;
				if (score > 999) {
					if (team_count_no_spectator < 4 && team_my != TEAM_COLOR_SPECTATOR) scale *= 0.75;
					if (team_count_no_spectator == 2)
						shift = 2 * scale + 1 / scale;
					else
						shift = 3 * scale + 1 / scale;
				} else if (score > 99) {
					if (team_count_no_spectator == 2)
						shift = scale + 1 / scale;
					else
						shift = 2 * scale + 1 / scale;
				} else if (score > 9) {
					if (team_count_no_spectator == 2)
						shift = 1 / scale;
					else
						shift = scale + 1 / scale;
				} else {
					if (team_count_no_spectator == 2)
						shift = 1 / scale - scale;
					else
						shift = 1 / scale;
				}
				sbar_draw_num(secondary_score_pos + (shift) * '16 0 0', score, 4, 0, 16 * scale, team_rgb(tm.team) * ((!leader) ? 1 : 0.8) + ((!leader) ? '0.2 0.2 0.2' : '0 0 0'), leader, sbar_alpha_fg, VM_DRAWFLAG_NORMAL);
				secondary_score_pos = secondary_score_pos + '0 14 0' * scale2;
			}
		}
	}
}
