#define FLIST_NICK     0
#define FLIST_RAW      1
#define FLIST_ONLINE   2
#define FLIST_SPEC     3
#define FLIST_SERVER   4
#define FLIST_MAP      5
#define FLIST_CNAME    6
#define FLIST_COLS     7

float g_online_buf;
float g_online_count;
float g_online_last_build;

float(string cvarname, string target_clean) gui_rexuiz_friends_has_nick {
	float i, n;
	string t = strtolower(strdecolorize(target_clean));
	if (t == "")
		return FALSE;
	n = tokenize_console(cvar_string(cvarname));
	for (i = 0; i < n; ++i)
		if (strtolower(strdecolorize(argv(i))) == t)
			return TRUE;
	return FALSE;
}

void(string cvarname, string nick) gui_rexuiz_friends_add_nick {
	string clean = strdecolorize(nick);
	string cur, out;
	if (clean == "")
		return;
	if (gui_rexuiz_friends_has_nick(cvarname, clean))
		return;
	cur = cvar_string(cvarname);
	if (strstrofs(clean, " ", 0) >= 0 || strstrofs(clean, ";", 0) >= 0)
		out = strcat(cur, (cur != "" ? " " : ""), "\"", clean, "\"");
	else
		out = strcat(cur, (cur != "" ? " " : ""), clean);
	cvar_set(cvarname, out);
}

void(string cvarname, string nick) gui_rexuiz_friends_remove_nick {
	string target = strtolower(strdecolorize(nick));
	string cur = cvar_string(cvarname);
	string out = "";
	float i, n;
	if (target == "")
		return;
	n = tokenize_console(cur);
	for (i = 0; i < n; ++i) {
		string tok = strdecolorize(argv(i));
		if (tok == "" || strtolower(tok) == target)
			continue;
		if (out != "")
			out = strcat(out, " ");
		if (strstrofs(tok, " ", 0) >= 0 || strstrofs(tok, ";", 0) >= 0)
			out = strcat(out, "\"", tok, "\"");
		else
			out = strcat(out, tok);
	}
	cvar_set(cvarname, out);
}

void(float force) gui_rexuiz_friends_rebuild_online_cache {
	float f_name, f_map, f_cname, f_players;
	float scount, s, i, lcount, p, tokc;
	float linebuf;
	string plist, sname, smap, scname, line, rawname, cleanname;
	float score, ping, dup, k;

	if (!force && g_online_buf >= 0 && (time - g_online_last_build) < 0.75)
		return;

	if (g_online_buf < 0)
		g_online_buf = str_array_create();
	g_online_count = 0;
	g_online_last_build = time;

	f_name = gethostcacheindexforkey("name");
	f_map = gethostcacheindexforkey("map");
	f_cname = gethostcacheindexforkey("cname");
	f_players = gethostcacheindexforkey("players");
	if (f_players < 0)
		return;

	linebuf = str_array_create();
	scount = gethostcachevalue(VM_SLIST_HOSTCACHEVIEWCOUNT);
	for (s = 0; s < scount && g_online_count < 256; ++s) {
		plist = gethostcachestring(f_players, s);
		if (plist == "")
			continue;
		sname = strdecolorize(gethostcachestring(f_name, s));
		smap = gethostcachestring(f_map, s);
		scname = gethostcachestring(f_cname, s);

		lcount = tokenizebyseparator(plist, "\n");
		for (i = 0; i < lcount; ++i)
			str_array_set(linebuf, i, argv(i));

		for (i = 0; i < lcount && g_online_count < 256; ++i) {
			line = str_array_get(linebuf, i);
			if (line == "")
				continue;
			tokc = tokenize_console(line);
			if (tokc < 3)
				continue;
			score = stof(argv(0));
			ping = stof(argv(1));
			if (ping <= 0)
				continue;

			if (tokc >= 4)
				rawname = argv(3);
			else
				rawname = argv(2);

			cleanname = strdecolorize(rawname);
			if (cleanname == "")
				continue;

			dup = FALSE;
			for (k = 0; k < g_online_count; ++k) {
				if (strtolower(str_array_get(g_online_buf, k * FLIST_COLS + FLIST_NICK)) == strtolower(cleanname) &&
				    str_array_get(g_online_buf, k * FLIST_COLS + FLIST_SERVER) == sname) {
					dup = TRUE;
					break;
				}
			}
			if (dup)
				continue;

			p = g_online_count * FLIST_COLS;
			str_array_set(g_online_buf, p + FLIST_NICK, cleanname);
			str_array_set(g_online_buf, p + FLIST_RAW, rawname);
			str_array_set(g_online_buf, p + FLIST_ONLINE, "1");
			str_array_set(g_online_buf, p + FLIST_SPEC, (score == -666 ? "1" : "0"));
			str_array_set(g_online_buf, p + FLIST_SERVER, sname);
			str_array_set(g_online_buf, p + FLIST_MAP, smap);
			str_array_set(g_online_buf, p + FLIST_CNAME, scname);
			g_online_count += 1;
		}
	}
	str_array_delete(linebuf);
}

float(string clean_nick) gui_rexuiz_friends_find_online {
	float i;
	string t = strtolower(clean_nick);
	if (g_online_buf < 0 || t == "")
		return -1;
	for (i = 0; i < g_online_count; ++i)
		if (strtolower(str_array_get(g_online_buf, i * FLIST_COLS + FLIST_NICK)) == t)
			return i;
	return -1;
}

//=============================================================================
// Right-Click Quick Context Menu Dialog
//=============================================================================

void(entity btn, entity me) gui_rexuiz_friendcontext_toggle_friend_click {
	if (me.fcTargetNick && me.fcTargetNick != "") {
		if (gui_rexuiz_friends_has_nick("cl_friends", me.fcTargetNick))
			gui_rexuiz_friends_remove_nick("cl_friends", me.fcTargetNick);
		else
			gui_rexuiz_friends_add_nick("cl_friends", me.fcTargetNick);
		if (me.fcOwnerDialog)
			me.fcOwnerDialog.friendsDialogRefreshAll(me.fcOwnerDialog);
	}
	gui_dialog_close(me);
}

void(entity btn, entity me) gui_rexuiz_friendcontext_toggle_foe_click {
	if (me.fcTargetNick && me.fcTargetNick != "") {
		if (gui_rexuiz_friends_has_nick("cl_foes", me.fcTargetNick))
			gui_rexuiz_friends_remove_nick("cl_foes", me.fcTargetNick);
		else
			gui_rexuiz_friends_add_nick("cl_foes", me.fcTargetNick);
		if (me.fcOwnerDialog)
			me.fcOwnerDialog.friendsDialogRefreshAll(me.fcOwnerDialog);
	}
	gui_dialog_close(me);
}

void(entity btn, entity me) gui_rexuiz_friendcontext_join_click {
	if (me.fcTargetCName && me.fcTargetCName != "") {
		localcmd("connect ", me.fcTargetCName, "\n");
		gui_dialog_close(me);
	}
}

void(entity btn, entity me) gui_rexuiz_friendcontext_close_click {
	gui_dialog_close(me);
}

void(entity btn, entity me) gui_rexuiz_friendcontext_ftell_click {
	if (me.fcTargetNick && me.fcTargetNick != "") {
		gui_dialog_close(me);
		localcmd("togglemenu 0; messagemode_ftell\n");
	}
}

void(entity me, string nick, string srv, string cname, entity ownerDlg) gui_rexuiz_friendcontext_load {
	float is_friend, is_foe, is_online;
	str_unzone_ifneeded(me.fcTargetNick);
	str_unzone_ifneeded(me.fcTargetServer);
	str_unzone_ifneeded(me.fcTargetCName);
	me.fcTargetNick = str_zone_ifneeded(nick);
	me.fcTargetServer = str_zone_ifneeded(srv);
	me.fcTargetCName = str_zone_ifneeded(cname);
	me.fcOwnerDialog = ownerDlg;

	is_friend = gui_rexuiz_friends_has_nick("cl_friends", nick);
	is_foe = gui_rexuiz_friends_has_nick("cl_foes", nick);
	is_online = (cname != "");

	me.fcNickLabel.setText(me.fcNickLabel, nick);
	me.fcServerLabel.setText(me.fcServerLabel, is_online ? srv : _("Offline"));
	me.fcFriendBtn.setText(me.fcFriendBtn, is_friend ? _("Remove from Friends") : _("Add to Friends"));
	me.fcFoeBtn.setText(me.fcFoeBtn, is_foe ? _("Unmute (Remove Foe)") : _("Mute (Add to Foes)"));
	me.fcJoinBtn.disabled = !is_online;
	me.fcFTellBtn.disabled = !(is_online && is_friend);
}

void(entity me) gui_rexuiz_friendcontext_fill {
	entity e;
	me.TR(me);
		me.TD(me, 1, 2, me.fcNickLabel = gui_rexuiz_textlabel_make(0.5, ""));
	me.TR(me);
		me.TD(me, 1, 2, me.fcServerLabel = gui_rexuiz_textlabel_make(0.5, ""));
	me.TR(me);
		me.TD(me, 1, 2, me.fcFriendBtn = gui_rexuiz_button_make(_("Add to Friends"), '0 0 0'));
			me.fcFriendBtn.onClick = gui_rexuiz_friendcontext_toggle_friend_click;
			me.fcFriendBtn.onClickEntity = me;
	me.TR(me);
		me.TD(me, 1, 2, me.fcFoeBtn = gui_rexuiz_button_make(_("Mute (Add to Foes)"), '0 0 0'));
			me.fcFoeBtn.onClick = gui_rexuiz_friendcontext_toggle_foe_click;
			me.fcFoeBtn.onClickEntity = me;
	me.TR(me);
		me.TD(me, 1, 2, me.fcJoinBtn = gui_rexuiz_button_make(_("Join Server"), '0 0 0'));
			me.fcJoinBtn.onClick = gui_rexuiz_friendcontext_join_click;
			me.fcJoinBtn.onClickEntity = me;
	me.TR(me);
		me.TD(me, 1, 2, me.fcFTellBtn = gui_rexuiz_button_make(_("Message (ftell)"), '0 0 0'));
			me.fcFTellBtn.onClick = gui_rexuiz_friendcontext_ftell_click;
			me.fcFTellBtn.onClickEntity = me;
	me.TR(me);
		me.TD(me, 1, 2, e = gui_rexuiz_button_make(_("Close"), '0 0 0'));
			e.onClick = gui_rexuiz_friendcontext_close_click;
			e.onClickEntity = me;
}

entity(void) gui_rexuiz_dialog_friendcontext_spawn {
	entity me = gui_rexuiz_dialog_spawn();
	me.fill = gui_rexuiz_friendcontext_fill;
	me.friendContextLoad = gui_rexuiz_friendcontext_load;
	me.title = _("Player Actions");
	me.color = SKINCOLOR_DIALOG_FRIENDS;
	me.intendedWidth = 0.36;
	me.rows = 7;
	me.columns = 2;
	me.classname = "NexuizFriendContextDialog";
	return me;
}

//=============================================================================
// Friends / Foes / Online ListBox
//=============================================================================

void(entity me, vector relOrigin, vector relSize, vector absOrigin, vector absSize) gui_rexuiz_friendslist_resize {
	gui_rexuiz_listbox_resize(me, relOrigin, relSize, absOrigin, absSize);
	me.realFontSize_y = me.fontSize / (absSize_y * me.itemHeight);
	me.realFontSize_x = me.fontSize / (absSize_x * (1 - me.controlWidth));
	me.realUpperMargin = 0.5 * (1 - me.realFontSize_y);
}

void(entity me) gui_rexuiz_friendslist_rebuild {
	float i, n, oidx, p, pass;
	string cvarname, nick, filt;
	float tmpbuf, tmpcount;

	gui_rexuiz_friends_rebuild_online_cache(FALSE);
	me.nItems = 0;

	if (me.flMode == 2) {
		filt = (me.flFilterString ? strtolower(me.flFilterString) : "");
		for (i = 0; i < g_online_count; ++i) {
			string onick = str_array_get(g_online_buf, i * FLIST_COLS + FLIST_NICK);
			string osrv = str_array_get(g_online_buf, i * FLIST_COLS + FLIST_SERVER);
			if (filt != "" && strstrofs(strtolower(onick), filt, 0) < 0 && strstrofs(strtolower(osrv), filt, 0) < 0)
				continue;
			p = me.nItems * FLIST_COLS;
			str_array_set(me.flItemBuf, p + FLIST_NICK, onick);
			str_array_set(me.flItemBuf, p + FLIST_RAW, str_array_get(g_online_buf, i * FLIST_COLS + FLIST_RAW));
			str_array_set(me.flItemBuf, p + FLIST_ONLINE, "1");
			str_array_set(me.flItemBuf, p + FLIST_SPEC, str_array_get(g_online_buf, i * FLIST_COLS + FLIST_SPEC));
			str_array_set(me.flItemBuf, p + FLIST_SERVER, osrv);
			str_array_set(me.flItemBuf, p + FLIST_MAP, str_array_get(g_online_buf, i * FLIST_COLS + FLIST_MAP));
			str_array_set(me.flItemBuf, p + FLIST_CNAME, str_array_get(g_online_buf, i * FLIST_COLS + FLIST_CNAME));
			me.nItems += 1;
		}
		return;
	}

	cvarname = (me.flMode == 0 ? "cl_friends" : "cl_foes");
	tmpbuf = str_array_create();
	n = tokenize_console(cvar_string(cvarname));
	tmpcount = 0;
	for (i = 0; i < n; ++i) {
		nick = strdecolorize(argv(i));
		if (nick != "") {
			str_array_set(tmpbuf, tmpcount, nick);
			tmpcount += 1;
		}
	}

	for (pass = 0; pass < 2; ++pass) {
		for (i = 0; i < tmpcount; ++i) {
			nick = str_array_get(tmpbuf, i);
			oidx = gui_rexuiz_friends_find_online(nick);
			if ((pass == 0 && oidx < 0) || (pass == 1 && oidx >= 0))
				continue;
			p = me.nItems * FLIST_COLS;
			str_array_set(me.flItemBuf, p + FLIST_NICK, nick);
			if (oidx >= 0) {
				str_array_set(me.flItemBuf, p + FLIST_RAW, str_array_get(g_online_buf, oidx * FLIST_COLS + FLIST_RAW));
				str_array_set(me.flItemBuf, p + FLIST_ONLINE, "1");
				str_array_set(me.flItemBuf, p + FLIST_SPEC, str_array_get(g_online_buf, oidx * FLIST_COLS + FLIST_SPEC));
				str_array_set(me.flItemBuf, p + FLIST_SERVER, str_array_get(g_online_buf, oidx * FLIST_COLS + FLIST_SERVER));
				str_array_set(me.flItemBuf, p + FLIST_MAP, str_array_get(g_online_buf, oidx * FLIST_COLS + FLIST_MAP));
				str_array_set(me.flItemBuf, p + FLIST_CNAME, str_array_get(g_online_buf, oidx * FLIST_COLS + FLIST_CNAME));
			} else {
				str_array_set(me.flItemBuf, p + FLIST_RAW, nick);
				str_array_set(me.flItemBuf, p + FLIST_ONLINE, "0");
				str_array_set(me.flItemBuf, p + FLIST_SPEC, "0");
				str_array_set(me.flItemBuf, p + FLIST_SERVER, "");
				str_array_set(me.flItemBuf, p + FLIST_MAP, "");
				str_array_set(me.flItemBuf, p + FLIST_CNAME, "");
			}
			me.nItems += 1;
		}
	}
	str_array_delete(tmpbuf);
}

void(entity me) gui_rexuiz_friendslist_draw {
	if (me.flLastRefresh < 0 || (time - me.flLastRefresh) >= 1.0) {
		me.flLastRefresh = time;
		me.friendsListRebuild(me);
	}
	gui_listbox_draw(me);
}

void(entity me, float i, vector absSize, float isSelected) gui_rexuiz_friendslist_item_draw {
	float p = i * FLIST_COLS;
	string nick, srv, smap, line;
	float is_online, is_spec;
	vector col;
	float alpha;

	if (isSelected)
		gui_draw_fill('0 0 0', '1 1 0', SKINCOLOR_LISTBOX_SELECTED, SKINALPHA_LISTBOX_SELECTED);

	nick = str_array_get(me.flItemBuf, p + FLIST_NICK);
	is_online = stof(str_array_get(me.flItemBuf, p + FLIST_ONLINE));
	is_spec = stof(str_array_get(me.flItemBuf, p + FLIST_SPEC));
	srv = str_array_get(me.flItemBuf, p + FLIST_SERVER);
	smap = str_array_get(me.flItemBuf, p + FLIST_MAP);

	if (me.flMode == 0) {
		if (is_online) {
			col = '0.35 1 0.55';
			alpha = 1;
			line = strcat(nick, (is_spec ? " [spec] - " : " - "), srv, " (", smap, ")");
		} else {
			col = '0.6 0.6 0.6';
			alpha = 0.65;
			line = strcat(nick, " (offline)");
		}
	} else if (me.flMode == 1) {
		if (is_online) {
			col = '1 0.45 0.45';
			alpha = 0.95;
			line = strcat(nick, " - ", srv);
		} else {
			col = '0.75 0.5 0.5';
			alpha = 0.7;
			line = strcat(nick, " (muted)");
		}
	} else {
		if (gui_rexuiz_friends_has_nick("cl_friends", nick)) {
			col = '0.35 1 0.55';
			alpha = 1;
			line = strcat("[F] ", nick, (is_spec ? " [spec] - " : " - "), srv);
		} else if (gui_rexuiz_friends_has_nick("cl_foes", nick)) {
			col = '1 0.45 0.45';
			alpha = 0.9;
			line = strcat("[M] ", nick, " - ", srv);
		} else {
			col = '0.92 0.95 1';
			alpha = 0.92;
			line = strcat(nick, (is_spec ? " [spec] - " : " - "), srv);
		}
	}

	line = gui_draw_text_shorten_to_width(line, (1 - 2 * me.realFontSize_x) / me.realFontSize_x, 0);
	gui_draw_text(me.realUpperMargin * eY + me.realFontSize_x * eX, line, me.realFontSize, col, alpha, 0);
}

string(entity me) gui_rexuiz_friendslist_selected_nick {
	if (me.nItems <= 0 || me.selectedItem < 0 || me.selectedItem >= me.nItems)
		return "";
	return str_array_get(me.flItemBuf, me.selectedItem * FLIST_COLS + FLIST_NICK);
}

string(entity me) gui_rexuiz_friendslist_selected_cname {
	if (me.nItems <= 0 || me.selectedItem < 0 || me.selectedItem >= me.nItems)
		return "";
	return str_array_get(me.flItemBuf, me.selectedItem * FLIST_COLS + FLIST_CNAME);
}

void(entity me, float i, vector where, float doubleclick) gui_rexuiz_friendslist_item_click {
	if (doubleclick) {
		string cname = str_array_get(me.flItemBuf, i * FLIST_COLS + FLIST_CNAME);
		if (cname != "")
			localcmd("connect ", cname, "\n");
	}
}

float(entity me, vector pos) gui_rexuiz_friendslist_mouse_move {
	if (pos_x >= 0 && pos_x < (1 - me.controlWidth) && pos_y >= 0 && pos_y < 1)
		me.flHoverItem = floor((me.scrollPos + pos_y) / me.itemHeight);
	else
		me.flHoverItem = -1;
	return 1;
}

float(entity me, float scan, float ascii, float shift) gui_rexuiz_friendslist_key_down {
	if (scan == VM_K_MOUSE2 || scan == VM_K_SPACE) {
		float idx = me.selectedItem;
		if (scan == VM_K_MOUSE2 && me.flHoverItem >= 0 && me.flHoverItem < me.nItems) {
			idx = me.flHoverItem;
			me.setSelected(me, idx);
		}
		if (idx >= 0 && idx < me.nItems && main.friendContextDialog) {
			vector org, sz;
			string nick = str_array_get(me.flItemBuf, idx * FLIST_COLS + FLIST_NICK);
			string srv = str_array_get(me.flItemBuf, idx * FLIST_COLS + FLIST_SERVER);
			string cname = str_array_get(me.flItemBuf, idx * FLIST_COLS + FLIST_CNAME);
			org = gui_box_to_global(eY * (idx * me.itemHeight - me.scrollPos), me.origin, me.size);
			sz = gui_box_to_global_size(eY * me.itemHeight + eX * (1 - me.controlWidth), me.size);
			main.friendContextDialog.friendContextLoad(main.friendContextDialog, nick, srv, cname, me.flOwnerDialog);
			gui_modalcontroller_origin_open_click(me, main.friendContextDialog, org, sz);
			return 1;
		}
	} else if (scan == VM_K_ENTER) {
		string cname = me.friendsListSelectedCName(me);
		if (cname != "") {
			localcmd("connect ", cname, "\n");
			return 1;
		}
	}
	return gui_listbox_key_down(me, scan, ascii, shift);
}

entity(float mode) gui_rexuiz_friendslist_make {
	entity me = gui_rexuiz_listbox_spawn();
	me.flMode = mode;
	me.flItemBuf = str_array_create();
	me.flLastRefresh = -1;
	me.flHoverItem = -1;
	me.rowsPerItem = 1;
	me.draw = gui_rexuiz_friendslist_draw;
	me.drawListBoxItem = gui_rexuiz_friendslist_item_draw;
	me.clickListBoxItem = gui_rexuiz_friendslist_item_click;
	me.resizeNotify = gui_rexuiz_friendslist_resize;
	me.keyDown = gui_rexuiz_friendslist_key_down;
	me.mouseMove = gui_rexuiz_friendslist_mouse_move;
	me.friendsListRebuild = gui_rexuiz_friendslist_rebuild;
	me.friendsListSelectedNick = gui_rexuiz_friendslist_selected_nick;
	me.friendsListSelectedCName = gui_rexuiz_friendslist_selected_cname;
	me.configureNexuizListBox(me);
	me.nItems = 0;
	me.classname = "NexuizFriendsList";
	return me;
}

//=============================================================================
// Friends Main Menu Dialog (4th Main Window: Friends | Foes | Online)
//=============================================================================

void(entity me) gui_rexuiz_dialog_friends_refresh_all {
	gui_rexuiz_friends_rebuild_online_cache(TRUE);
	if (me.fdFriendsList) me.fdFriendsList.friendsListRebuild(me.fdFriendsList);
	if (me.fdFoesList) me.fdFoesList.friendsListRebuild(me.fdFoesList);
	if (me.fdOnlineList) me.fdOnlineList.friendsListRebuild(me.fdOnlineList);
}

void(entity btn, entity me) gui_rexuiz_dialog_friends_add_friend_click {
	string nick = me.fdFriendInput.text;
	if (nick == "")
		nick = me.fdOnlineList.friendsListSelectedNick(me.fdOnlineList);
	if (nick != "") {
		gui_rexuiz_friends_add_nick("cl_friends", nick);
		me.fdFriendInput.setText(me.fdFriendInput, "");
		me.friendsDialogRefreshAll(me);
	}
}

void(entity btn, entity me) gui_rexuiz_dialog_friends_remove_friend_click {
	string nick = me.fdFriendsList.friendsListSelectedNick(me.fdFriendsList);
	if (nick != "") {
		gui_rexuiz_friends_remove_nick("cl_friends", nick);
		me.friendsDialogRefreshAll(me);
	}
}

void(entity btn, entity me) gui_rexuiz_dialog_friends_join_friend_click {
	string cname = me.fdFriendsList.friendsListSelectedCName(me.fdFriendsList);
	if (cname != "")
		localcmd("connect ", cname, "\n");
}

void(entity btn, entity me) gui_rexuiz_dialog_friends_add_foe_click {
	string nick = me.fdFoeInput.text;
	if (nick == "")
		nick = me.fdOnlineList.friendsListSelectedNick(me.fdOnlineList);
	if (nick != "") {
		gui_rexuiz_friends_add_nick("cl_foes", nick);
		me.fdFoeInput.setText(me.fdFoeInput, "");
		me.friendsDialogRefreshAll(me);
	}
}

void(entity btn, entity me) gui_rexuiz_dialog_friends_remove_foe_click {
	string nick = me.fdFoesList.friendsListSelectedNick(me.fdFoesList);
	if (nick != "") {
		gui_rexuiz_friends_remove_nick("cl_foes", nick);
		me.friendsDialogRefreshAll(me);
	}
}

void(entity btn, entity me) gui_rexuiz_dialog_friends_scan_click {
	resethostcachemasks();
	refreshhostcache();
	localcmd("friend_scan\n");
	me.friendsDialogRefreshAll(me);
}

void(entity btn, entity me) gui_rexuiz_dialog_friends_add_online_click {
	string nick = me.fdOnlineList.friendsListSelectedNick(me.fdOnlineList);
	if (nick != "") {
		gui_rexuiz_friends_add_nick("cl_friends", nick);
		me.friendsDialogRefreshAll(me);
	}
}

void(entity btn, entity me) gui_rexuiz_dialog_friends_mute_online_click {
	string nick = me.fdOnlineList.friendsListSelectedNick(me.fdOnlineList);
	if (nick != "") {
		gui_rexuiz_friends_add_nick("cl_foes", nick);
		me.friendsDialogRefreshAll(me);
	}
}

void(entity box, entity me) gui_rexuiz_dialog_friends_filter_change {
	str_unzone_ifneeded(me.fdOnlineList.flFilterString);
	if (box.text != "")
		me.fdOnlineList.flFilterString = str_zone_ifneeded(box.text);
	else
		me.fdOnlineList.flFilterString = NULL;
	me.fdOnlineList.friendsListRebuild(me.fdOnlineList);
}

void(entity me) gui_rexuiz_dialog_friends_fill {
	entity e, btn;
	g_online_buf = -1;
	g_online_count = 0;
	g_online_last_build = -10;

	me.TR(me);
		me.TD(me, 1, 2, e = gui_rexuiz_textlabel_make(0.5, _("Friends")));
		me.TD(me, 1, 2, e = gui_rexuiz_textlabel_make(0.5, _("Foes (Muted)")));
		me.TD(me, 1, 2, e = gui_rexuiz_textlabel_make(0.5, _("Online")));

	me.TR(me);
		me.TD(me, 1, 2, me.fdFriendInput = gui_rexuiz_inputbox_make(0, NULL));
			me.fdFriendInput.onEnter = gui_rexuiz_dialog_friends_add_friend_click;
			me.fdFriendInput.onEnterEntity = me;
		me.TD(me, 1, 2, me.fdFoeInput = gui_rexuiz_inputbox_make(0, NULL));
			me.fdFoeInput.onEnter = gui_rexuiz_dialog_friends_add_foe_click;
			me.fdFoeInput.onEnterEntity = me;
		me.TD(me, 1, 2, me.fdOnlineFilter = gui_rexuiz_inputbox_make(0, NULL));
			me.fdOnlineFilter.onChange = gui_rexuiz_dialog_friends_filter_change;
			me.fdOnlineFilter.onChangeEntity = me;

	me.TR(me);
		me.TD(me, me.rows - 5, 2, me.fdFriendsList = gui_rexuiz_friendslist_make(0));
			me.fdFriendsList.flOwnerDialog = me;
		me.TD(me, me.rows - 5, 2, me.fdFoesList = gui_rexuiz_friendslist_make(1));
			me.fdFoesList.flOwnerDialog = me;
		me.TD(me, me.rows - 5, 2, me.fdOnlineList = gui_rexuiz_friendslist_make(2));
			me.fdOnlineList.flOwnerDialog = me;

	me.gotoRC(me, me.rows - 3, 0);
		me.TD(me, 1, 1, btn = gui_rexuiz_button_make(_("Add"), '0 0 0'));
			btn.onClick = gui_rexuiz_dialog_friends_add_friend_click;
			btn.onClickEntity = me;
		me.TD(me, 1, 1, btn = gui_rexuiz_button_make(_("Remove"), '0 0 0'));
			btn.onClick = gui_rexuiz_dialog_friends_remove_friend_click;
			btn.onClickEntity = me;

		me.TD(me, 1, 1, btn = gui_rexuiz_button_make(_("Mute"), '0 0 0'));
			btn.onClick = gui_rexuiz_dialog_friends_add_foe_click;
			btn.onClickEntity = me;
		me.TD(me, 1, 1, btn = gui_rexuiz_button_make(_("Unmute"), '0 0 0'));
			btn.onClick = gui_rexuiz_dialog_friends_remove_foe_click;
			btn.onClickEntity = me;

		me.TD(me, 1, 1, btn = gui_rexuiz_button_make(_("Scan"), '0 0 0'));
			btn.onClick = gui_rexuiz_dialog_friends_scan_click;
			btn.onClickEntity = me;
		me.TD(me, 1, 1, btn = gui_rexuiz_button_make(_("+ Friend"), '0 0 0'));
			btn.onClick = gui_rexuiz_dialog_friends_add_online_click;
			btn.onClickEntity = me;

	me.gotoRC(me, me.rows - 2, 0);
		me.TD(me, 1, 2, btn = gui_rexuiz_button_make(_("Join Friend's Server"), '0 0 0'));
			btn.onClick = gui_rexuiz_dialog_friends_join_friend_click;
			btn.onClickEntity = me;
		me.TD(me, 1, 2, e = gui_rexuiz_checkbox_make(0, "cl_friends_hud", _("Show Friends HUD")));
		me.TD(me, 1, 2, btn = gui_rexuiz_button_make(_("+ Mute Online"), '0 0 0'));
			btn.onClick = gui_rexuiz_dialog_friends_mute_online_click;
			btn.onClickEntity = me;

	me.gotoRC(me, me.rows - 1, 0);
		me.TD(me, 1, 6, e = gui_rexuiz_textlabel_make(0.5, _("Right-click any player for quick menu  |  Double-click to join server")));
}

entity(void) gui_rexuiz_dialog_friends_spawn {
	entity me = gui_rexuiz_dialog_spawn();
	me.fill = gui_rexuiz_dialog_friends_fill;
	me.friendsDialogRefreshAll = gui_rexuiz_dialog_friends_refresh_all;
	me.title = _("Friends");
	me.color = SKINCOLOR_DIALOG_FRIENDS;
	me.intendedWidth = 0.96;
	me.rows = 24;
	me.columns = 6;
	me.classname = "NexuizFriendsDialog";
	return me;
}
