#define MONSTER_IGNOREFIRE 1
#define MONSTER_IGNORESLIME 2
#define MONSTER_IGNOREDROWN 4
#define MONSTER_CLIPGROUP 65536

#define MONSTER_SPAWN_AUTORESPAWN 1
#define MONSTER_SPAWN_FREEHUNT 2
#define MONSTER_SPAWN_STAYSTILL 4
#define MONSTER_SPAWN_SHIELDED 8

float g_monster_pushfactor;
float monster_difficulty;
float sv_gameplayfix_disable_monster_noise4;

void(entity m, string s, float force) monster_sound {
	if (force)
		m.watersound_finished = 0;

	if (s != "")
	if (m.watersound_finished < time) {
		m.watersound_finished = time + 4 + random() * 2;
		sound(m, CHAN_VOICE, s, VOL_BASEVOICE, (m.atten ? m.atten : ATTN_NORM));
	}
}

var void(void) monster_world_frame_start_next;
void(void) monster_world_frame_start {
	monster_world_frame_start_next();
	entity cl;
	float voice = 0;
	CLIENT_FOR_EACH_REAL(cl) {
		voice  = 0;
		entity m = findradius(cl.origin + cl.view_ofs, 400);
		for (; m; m = m.chain) {
			if (m.classname != "monster") continue;
			if (m.health < 1) continue;
			if (m.noise4 != "")
			if (m.watersound_finished + 4 < time) {
				if not(voice) {
					random_selection_init();
					string s = m.noise4;
					while (s != "") {
						random_selection_add(NULL, 0, str_car(s), 1, 1);
						s = str_cdr(s);
					}
					m.watersound_finished = time + 4 + random() * 2;
					sound(m, CHAN_VOICE, random_selection_chosen_string, VOL_BASEVOICE, ATTN_NORM);
					voice = 1;
				} else {
					m.watersound_finished = time - random() * 3; // prevent ambient sounds
				}
			}
			if (m.nextstep < time) {
				if (m.waterlevel && m.waterlevel < VM_WATERLEVEL_SUBMERGED) {
					m.nextstep = time + 5 + random();
					sound(m, CHAN_TRIGGER, "misc/outwater.wav", VOL_BASEVOICE * 0.25, ATTN_NORM);
				} else if ((m.flags & FLAG_ONGROUND) && m.noise != "") {
					string s = m.noise;
					float spd = stof(str_car(s));
					s = str_cdr(s);
					if (vlen(m.velocity) >= spd) {
						float t1 = stof(str_car(s));
						s = str_cdr(s);
						float t2 = stof(str_car(s));
						s = str_cdr(s);
						float r = stof(str_car(s));
						s = str_cdr(s);
						m.nextstep = time + t1 + random() * t2;
						sound(m, CHAN_PLAYER, sound_random(s, r), VOL_BASEVOICE, 0.1);
					}
				} else
					m.nextstep = time + 1;
			}
		}
		if (voice) {
			for (m = findradius(cl.origin + cl.view_ofs, 600); m; m = m.chain) {
				if (m.classname != "monster") continue;
				if (m.health < 1) continue;
				if (m.noise4 != "")
				if (m.watersound_finished + 4 < time)
					m.watersound_finished = time - random() * 3; // prevent ambient sounds
			}
		}
	}
}

void monster_set_route() {
	float f1 = 0, f2 = 0, f3 = 0, f4 = 0;
	entity p;
	self.bot_strategytime = time + 1 + random() * 1;
	if (self.items & ITEM_JETPACK) {
		self.navigation_jetpack_goal = NULL;
		if (self.enemy) {
			trace_line(ENTITY_CENTER(self), ENTITY_CENTER(self.enemy), TRACE_MOVE_NOMONSTERS, self);
			if (trace_fraction == 1) {
				self.goalcurrent = self.enemy;
				return;
			}
		}
		f1 = bot_ai_navigation_jetpack;
		f2 = bot_ai_navigation_jetpack_mindistance;
		bot_ai_navigation_jetpack = TRUE;
		bot_ai_navigation_jetpack_mindistance = 100;
	}
	bot_navigation_movemode = TRACE_MOVE_NORMAL;
	navigation_clearroute();
	if (self.enemy)
		navigation_single(player_entity(self.enemy));
	else {
		navigation_goalrating_start();
		PLAYER_FOR_EACH(p)
			if (p.health >= 1)
			if (p.deadflag == DEAD_NO)
				navigation_routerating(player_entity(p), 10000, 10000);

		navigation_goalrating_end();
	}
	if (self.items & ITEM_JETPACK) {
		bot_ai_navigation_jetpack = f1;
		bot_ai_navigation_jetpack_mindistance = f2;
	}
}

vector monster_checkpoint(entity e) {
	float x_perm = e.maxs_x - e.mins_x;
	float y_perm = e.maxs_y - e.mins_y;
	float z_perm = e.maxs_z - e.mins_z;
	vector v;
	v = e.origin + e.mins;
	v_x = v_x + x_perm * random();
	v_y = v_y + y_perm * random();
	v_z = v_z + z_perm * random();
	return v;
}

float notice_sound_finished;
entity(float distance, float heardistance, float fov_factor, float attack_delay, float attack_delay_jitter) monster_look_for_player {
	entity e, pl;
	vector v;
	vector checkpoint;
	float f;
	entity p = NULL;
	if not(map_finished)
	PLAYER_FOR_EACH(pl)
	if ((e = player_entity(pl)))
	if (e.health >= 1)
	if (e.takedamage)
	if not(e.flags & FLAG_NOTARGET)
	if (e.deadflag == DEAD_NO) {
		if (team_teams) {
			if not(self.team)
				continue;

			if (self.team == e.team)
				continue;
		}
		vector eo = ENTITY_CENTER(e);
		vector o = self.origin + self.view_ofs;
		f = vlen(eo - o);
		if (f <= heardistance) {
			checkpoint = monster_checkpoint(e);
			trace_line(o, checkpoint, TRACE_MOVE_NOMONSTERS, NULL);
			if (trace_fraction == 1) {
				p = e;
				break;
			}
		} else if (f <= distance) {
			checkpoint = monster_checkpoint(e);
			v = normalize(eo - o);
			makevectors(self.angles);
			if (v * normalize(v_forward) >= fov_factor) {
				trace_line(o, checkpoint, TRACE_MOVE_NOMONSTERS, NULL);
				if (trace_fraction == 1) {
					distance = f;
					p = e;
				}
			}
		}
	}
	if (p) {
		if (self.enemy)
		if (self.enemy.classname == "monster_walk_path" || self.enemy.classname == "path_corner")
			self.message2 = self.enemy.targetname;

		self.think = self.weapon_think;
		self.enemy = p;
		self.attack_finished_single = time + random() * attack_delay_jitter + attack_delay;
		self.think();
		if (time > notice_sound_finished) {
			monster_sound(self, self.noise1, FALSE);
			notice_sound_finished = time + 5;
		}
	}
	return p;
}

void monster_drop_item(float item_code, string _model, string _sound, string _name, .float itemfield, float itemvalue) {
	if (random() > 0.3)
		return;

	if (player_start_items & ITEM_UNLIMITED_WEAPON_AMMO)
		return;

	entity e = self;
	self = spawn();
	self.itemfield = itemvalue;
	setorigin(self, ENTITY_CENTER(e));
	self.classname = "item"; //force drop even if g_pickup_nodrop 1
	self.noalign = 1; //prevent drop to floor
	item_start("", _model, _sound, 15, 0, _name, item_code, 0, item_generic_pickupevalfunc, 100);
	self.movetype = VM_MOVETYPE_TOSS;
	self.classname = "droppeditem"; //force item removing on pickup
	self = e;
}

void monster_die() {
	violence_gib_splash(self, 1, 1, self.enemy);
	self.solid = VM_SOLID_NOT;
	self.alpha = -1;
	self.nextthink = time;
	self.event_damage = NULL;
	self.takedamage = FALSE;
	if (self.spawnflags & MONSTER_SPAWN_SHIELDED) {
		entity e;
		e = NULL;
		while ((e = find(e, targetname, "monster_shield_destroy"))) {
			if (e.owner == self) {
				remove(e);
				break;
			}
		}
	}
	self.think = stdproc_remove;
	if (self.ammo_shells)
		monster_drop_item(ITEM_SHELLS, "models/items/a_shells.md3", "misc/itempickup.wav", "Shells", ammo_shells, self.ammo_shells);

	if (self.ammo_nails)
		monster_drop_item(ITEM_NAILS, "models/items/a_bullets.mdl", "misc/itempickup.wav", "Bullets", ammo_nails, self.ammo_nails);

	if (self.ammo_rockets)
		monster_drop_item(ITEM_ROCKETS, "models/items/a_rockets.md3", "misc/itempickup.wav", "Rockets", ammo_rockets, self.ammo_rockets);

	if (self.ammo_cells)
		monster_drop_item(ITEM_CELLS, "models/items/a_cells.md3", "misc/itempickup.wav", "Cells", ammo_cells, self.ammo_cells);
}

void(entity inflictor, entity attacker, float _damage, float deathtype, vector hitloc, vector force) monster_corpse_event_damage {
	self.health = self.health - _damage;
	self.velocity = self.velocity + force * self.damageforcescale;
	if (self.health < -200)
		monster_die();
}

void(void) monster_die_think {
	if (self.cnt < time)
		monster_die();

	monster_common_composite_anim(self.anim_die1, self.anim_die1, self.anim_die1, FALSE, FALSE);
	self.nextthink = time;
}

void monster_die_animated() {
	monster_common_composite_anim(self.anim_die1, self.anim_die1, self.anim_die1, FALSE, FALSE);
	self.movetype = VM_MOVETYPE_TOSS;
	self.solid = VM_SOLID_CORPSE;
	self.cnt = time + 5;
	self.nextthink = time;
	self.think = monster_die_think;
	self.event_damage = monster_corpse_event_damage;
}

void monster_event_damage(entity inflictor, entity attacker, float _damage, float deathtype, vector hitloc, vector force) {
	if (self.spawnflags & MONSTER_SPAWN_SHIELDED) {
		entity sh = spawn();
		sh.alpha = 0.5;
		sh.scale  = (128 / vlen(self.maxs - self.mins))*2;
		setmodel(sh, "models/vhshield.md3");
		sh.effects = VM_EF_LOWPRECISION;
		sh.angles = vectoangles(normalize(-force));
		sh.nextthink = time + 0.2;
		sh.think = stdproc_remove;
		setorigin(sh, hitloc + normalize(force) * sh.scale * 100);
		print_to_spec(attacker, PRINT_CENTER, "Enemy protected by shield!", "", "", "");
		return;
	}
	if (deathtype == DEATH_LAVA || deathtype == DEATH_FIRE) {
		if (self.flags & MONSTER_IGNOREFIRE)
			return;
	} else if (deathtype == DEATH_SLIME) {
		if (self.flags & MONSTER_IGNORESLIME)
			return;
	} else if (deathtype == DEATH_DROWN) {
		if (self.flags & MONSTER_IGNOREDROWN) {
			self.air_finished = time + 10;
			return;
		}
	} else if (deathtype == DEATH_FALL)
		return;

	float isenemy = (!attacker || attacker.team != self.team || (!team_teams && str_sub(attacker.classname, 0, 7) != "monster"));
	if (!isenemy) {
		if (g_friendlyfire)
			_damage = _damage * g_friendlyfire;
		else
			return;
	}
	if (isenemy)
		self.health = self.health - _damage;

	violence_gib_splash_at(hitloc, force, 2, bound(0, _damage, 200) / 16, self, attacker);
	self.velocity = self.velocity + force * self.damageforcescale;
	if (self.health < 1) {
		sound_stop(self, CHAN_TRIGGER);
		sound_stop(self, CHAN_VOICE);
		monster_sound(self, self.noise2, FALSE);
		plugin_monster_killed(attacker);
		entity o = self.owner;
		float quant = plugin_monster_quant();
		if (o.spawnflags & 1) {
			o.nextthink = time + o.respawntime;
			o.dmg = o.dmg + quant;
		}
		o.frags = o.frags - 1;
		o.dmg_inflictor = attacker;
		if (o.frags < 1 && !o.nextthink) {
			activator = attacker;
			entity oldself = self;
			self = o;
			trigger_use_targets();
			self = oldself;
		}
		self.enemy = attacker;
		if (self.use) self.use();
		if (self.anim_die1 != '0 0 0')
			monster_die_animated();
		else
			monster_die();
	} else {
		monster_sound(self, self.noise3, FALSE);
		if (attacker && isenemy) {
			if (self.enemy) {
				if (self.enemy.classname == "monster_walk_path" || self.enemy.classname == "path_corner")
					self.message2 = self.enemy.targetname;
				else
					return;
			} else if (self.attack_finished_single < time)
				self.attack_finished_single = time + 0.5 * random();

			self.enemy = attacker;
			self.think = self.weapon_think;
		}
	}
}

vector(void) monster_get_direction {
	if (self.goalcurrent)
		navigation_poptouchedgoals(((self.flags & FLAG_ONGROUND) ? 0 : (vlen(self.velocity) * 0.25)));

	vector v;
	if (self.goalcurrent) {
		//print("self.goalcurrent=", self.goalcurrent.classname, "\n");
		if (self.navigation_jetpack_goal == self.goalcurrent) {
			v = self.navigation_jetpack_point - ENTITY_CENTER(self);
			//print("Trying fly\n");
		} else
			v = ENTITY_CENTER(self.goalcurrent) - ENTITY_CENTER(self);
	} else if (self.enemy) {
		v = ENTITY_CENTER(self.enemy) - ENTITY_CENTER(self);
	} else if (self.movedir == '0 0 0') {
		makevectors(self.angles);
		v = v_forward;
	} else
		v = self.movedir;

	v = normalize(v);
	return v;
}

vector monster_move_swim(float _speed, float blend_factor) {
	vector v = '0 0 0';
	if (self.waterlevel < VM_WATERLEVEL_SWIMMING) {
		_speed *= 0.25;
		self.gravity = 1;
	} else
		self.gravity = 0.01;

	v = normalize(ENTITY_CENTER(self.enemy) - ENTITY_CENTER(self));
	if (self.waterlevel == VM_WATERLEVEL_SUBMERGED) {
		v_z = v_z + 0.1 * vlen(v);
	}
	move_simple(normalize(v), _speed, blend_factor * frametime);
	return v;
}

void monster_move_fly_idle(float distance, float heardistance, float fov_factor, float attack_delay, float attack_delay_jitter, float beakspeed) {
	self.movetype = VM_MOVETYPE_FLY;
	self.nextthink = time;
	if (monster_look_for_player(3000, 500, 0, 1, 1)) {
		return;
	}
	if (self.waterlevel) {
		vector v = self.velocity;
		v_z -= beakspeed;
		v = normalize(v) * max(0, vlen(v) - beakspeed * frametime);
		v_z += beakspeed;
		self.velocity = v;
	} else
		self.velocity = normalize(self.velocity) * max(0, vlen(self.velocity) - beakspeed * frametime);
}

vector(float _speed, float blend_factor, float rushdistance) monster_move_walk {
	float vel_z_save;
	vector v;
	if (self.waterlevel == VM_WATERLEVEL_SUBMERGED) {
		_speed *= 0.5;
		//if(self.air_finished < time + 6)
		if not(self.flags & MONSTER_IGNOREDROWN)
			self.velocity_z += (_speed - self.velocity_z) * frametime;
	}
	if (self.velocity_z > 200)
	if not(self.flags & FLAG_ONGROUND)
		return normalize(self.velocity);

	if (rushdistance)
	if (self.enemy) {
		vector eo = ENTITY_CENTER(self.enemy);
		vector o = ENTITY_CENTER(self);
		if (rushdistance > vlen(o - eo)) {
			trace_line(o, eo, TRACE_MOVE_WORLDONLY, self);
			if (trace_fraction == 1) {
				v = normalize(eo - o);
				v_z = 0;
				vel_z_save = self.velocity_z;
				move_simple(v, _speed, blend_factor * frametime);
				self.velocity_z = vel_z_save;
				return v;
			}
		}
	}
	if (self.bot_strategytime < time)
		monster_set_route();

	if (self.spectatortime < time) {
		v = monster_get_direction();
		v_z = 0;
		if (self.flags & FLAG_ONGROUND) {
			float t = (self.maxs_x * 2) / _speed;
			self.spectatortime = time + t;
			vector o = self.origin + v * _speed * t * 1.5;
			trace_box(o, self.mins, self.maxs, o - '0 0 1000', TRACE_MOVE_NOMONSTERS, self);
			if (trace_startsolid) {
				//Check for wall
				trace_box(self.origin, self.mins, self.maxs, o, TRACE_MOVE_NOMONSTERS, self);
				float trace_fraction_nostep;
				if (trace_plane_normal_z < 0.1 && trace_plane_normal_z > -0.1)
					trace_fraction_nostep = trace_fraction;
				else
					trace_fraction_nostep = 1;

				vector step = '0 0 1' * sv_stepheight;
				vector step2 = step;
				step2_z = max(step_z + self.mins_z + 1, self.maxs_z) - self.maxs_z;
				trace_box(self.origin, self.mins + step, self.maxs + step2, o, TRACE_MOVE_NOMONSTERS, self);
				if not(trace_startsolid)
				if (trace_fraction <= trace_fraction_nostep)
				if (trace_plane_normal_z < 0.1)
				if (trace_plane_normal_z > -0.1) {
					v -= (trace_plane_normal * (v * trace_plane_normal) * 2);
					v_z = 0;
					v = normalize(v);
					vector o = self.origin + v * _speed * t * 1.5;
					trace_box(o, self.mins, self.maxs, o - '0 0 1000', TRACE_MOVE_NOMONSTERS, self);
					if not(trace_startsolid) {
						if (trace_fraction == 1) //too deep
							v = -v;
						else if (trace_fraction > 0.01) {
							o = trace_endpos;
							trace_box(o, self.mins, self.maxs, o, TRACE_MOVE_NOMONSTERS, self);
							if (trace_dpstartcontents & VM_DPCONTENTS_LIQUIDSMASK) {
								if (trace_dpstartcontents & (VM_DPCONTENTS_SLIME | VM_DPCONTENTS_LAVA))
									v = -v;
								else if (!(self.flags & MONSTER_IGNOREDROWN) &&
										pointcontents(o + (self.maxs + self.mins) * 0.5) == CONTENT_WATER) {
									v = -v;
								}
							}
						}
					}
				}
			} else {
				if (trace_fraction == 1) //too deep
					v = -v;
				else if (trace_fraction > 0.01) {
					o = trace_endpos;
					trace_box(o, self.mins, self.maxs, o, TRACE_MOVE_NOMONSTERS, self);
					if (trace_dpstartcontents & VM_DPCONTENTS_LIQUIDSMASK) {
						if (trace_dpstartcontents & (VM_DPCONTENTS_SLIME | VM_DPCONTENTS_LAVA))
							v = -v;
						else if (!(self.flags & MONSTER_IGNOREDROWN) &&
								pointcontents(o + (self.maxs + self.mins) * 0.5) == CONTENT_WATER) {
							v = -v;
						}
					}
				}
			}
		}
		self.movedir = v;
	} else
		v = self.movedir;

	vel_z_save = self.velocity_z;
	if not(self.flags & FLAG_ONGROUND)
		_speed = _speed * 0.5;

	move_simple(v, _speed, blend_factor * frametime);
	self.velocity_z = vel_z_save;
	return v;
}

void(float _speed, float blend_factor, float rushdistance, float rspeed) monster_move_walk_rotate {
	vector a = vectoangles(monster_move_walk(_speed, blend_factor, rushdistance));
	self.angles_y = approach_angle(self.angles_y, a_y, 720 * frametime);
}

vector monster_move_fly(float _speed, float blend_factor) {
	float save_g_jetpack_maxspeed_up = g_jetpack_maxspeed_up;
	float save_g_jetpack_maxspeed_side = g_jetpack_maxspeed_side;
	g_jetpack_maxspeed_up = _speed;
	g_jetpack_maxspeed_side = _speed;
	vector v;
	if (self.bot_strategytime < time)
		monster_set_route();

	g_jetpack_maxspeed_up = save_g_jetpack_maxspeed_up;
	g_jetpack_maxspeed_side = save_g_jetpack_maxspeed_side;
	v = monster_get_direction();
	v_z = v_z + 0.5;
	move_simple(normalize(v), _speed, blend_factor * frametime);
	return v;
}

void monster_shield_restore(void) {
	self.owner.spawnflags |= MONSTER_SPAWN_SHIELDED;
}

void monster_shield_destroy(void) {
	self.owner.spawnflags &= ~MONSTER_SPAWN_SHIELDED;
	monster_sound(self.owner, self.owner.noise3, TRUE);
	print_to_spec(activator, PRINT_CENTER, "Enemy shield is broken!", "", "", "");
	self.nextthink = time + 10;
	self.think = monster_shield_restore;
}

void monster_spawn_think() {
	float quant = plugin_monster_quant();
	if (team_teams)
	if not(self.team)
		return;

	if (self.dmg < quant) {
		if (self.frags < 1) {
			activator = self.dmg_inflictor;
			trigger_use_targets();
		}
		return;
	}
	entity e = findradius(ENTITY_CENTER(self), 1);
	for ( ; e; e = e.chain) {
		if (e.classname == "monster") {
			e.velocity += randomvec() * 100 + '0 0 100';
		}
	}
	self.teleport_time = time;
	entity oldself = self;
	self = spawn();
	self.angles = oldself.angles;
	setorigin(self, oldself.origin);
	sound (self, CHAN_TRIGGER, "misc/teleport.wav", VOL_BASE, ATTN_NORM);
	pointparticles(particleeffectnum("teleport"), ENTITY_CENTER(self), '0 0 0', 1);
	self.owner = oldself;
	self.reset = stdproc_remove;
	oldself.weapon_think();
	self.pushfactor = self.damageforcescale * g_monster_pushfactor;
	if (self.pushfactor) {
		self.touch = push_touch;
	}
	self.spawnflags = oldself.spawnflags;
	if (self.spawnflags & MONSTER_SPAWN_SHIELDED) {
		precache_model("models/vhshield.md3");
		entity shield_destroy = spawn();
		shield_destroy.owner = self;
		shield_destroy.targetname = "monster_shield_destroy";
		shield_destroy.use = monster_shield_destroy;
	}
	setsize(self, oldself.mins, oldself.maxs);
	if not(self.frags)
		self.frags = 1;

	physics_unstuck();
	if (g_sideview)
		self.clipgroup = MONSTER_CLIPGROUP;

	self = oldself;
	self.dmg = self.dmg - quant;
	self.frags = self.frags + 1;
	self.nextthink = time + self.respawntime;
}

void monster_spawn_use() {
	if not(self.spawnflags & 1)
		self.reset();

	if (activator)
	if (plugin_monster_team_switchable())
		self.team = activator.team;

	if (self.teleport_time && self.teleport_time + self.respawntime > time)
		self.nextthink = self.teleport_time + self.respawntime;
	else
		self.think();
}

void monster_prepare(void() hunt, void() walk, void() idle) {
	CVAR_CACHE(sv_gameplayfix_disable_monster_noise4);
	self.classname = "monster";
	self.health = self.owner.health;
	self.dmg_edge = self.owner.dmg_edge;
	self.dmg_force = self.owner.dmg_force;
	self.dmg_radius = self.owner.dmg_radius;
	self.noise = self.owner.noise;
	self.noise1 = self.owner.noise1;
	self.noise2 = self.owner.noise2;
	self.noise3 = self.owner.noise3;
	if (sv_gameplayfix_disable_monster_noise4)
		self.noise4 = "";
	else
		self.noise4 = self.owner.noise4;
	self.watersound_finished = time - random() * 2; // prevent ambient sounds right after spawn
	self.iscreature = TRUE;
	self.bot_attack = TRUE;
	self.team = self.owner.team;
	self.weapon_think = hunt;
	self.nextthink = time;
	self.dphitcontentsmask = VM_DPCONTENTS_SOLID | VM_DPCONTENTS_MONSTERCLIP | VM_DPCONTENTS_BOTCLIP | VM_DPCONTENTS_BODY;
	string t = self.owner.target;
	if (t == "")
		t = self.target;

	if (t != "") {
		self.enemy = find(NULL, targetname, t);
		if (self.enemy.classname != "monster_walk_path" && self.enemy.classname != "path_corner")
			self.enemy = NULL;
	}
	if (self.enemy || (self.owner.spawnflags & 2)) {
		self.think = walk;
		//print("Prepare route\n");
	} else
		self.think = idle;

	self.event_damage = monster_event_damage;
	if (self.team > 0)
		self.colormod = team_colormod(self.team);
}

void monster_set_fly() {
	self.items = ITEM_JETPACK | ITEM_UNLIMITED_WEAPON_AMMO;
}

float monster_walk_finished(void() idle, float dist) {
	if not(self.enemy) //Free walk
		return FALSE;

	vector v = ENTITY_CENTER(self.enemy) - ENTITY_CENTER(self);
	v_z = 0;
	if (vlen(v) < dist) {
		if (self.enemy.target != "")
			self.enemy = find(NULL, targetname, self.enemy.target);
		else
			self.enemy = NULL;

		if not(self.enemy) {
			self.think = idle;
			idle();
			return TRUE;
		} else
			monster_set_route();
	} else if not(self.goalcurrent) {
		if (self.bot_strategytime < time)
			monster_set_route();
	}
	return FALSE;
}

float monster_check_target(void() walk, void() guard) {
	entity e = self.enemy;
	if (e.health < 1 || e.deadflag != DEAD_NO || !e.takedamage) {
		self.enemy = NULL;
		if (self.message2 != "")
			self.enemy = find(NULL, targetname, self.message2);

		if (self.enemy || (self.owner.spawnflags & 2)) {
			self.think = walk;
			monster_set_route();
		} else
			self.think = guard;

		self.think();
		return TRUE;
	} else if (self.bot_strategytime < time)
		monster_set_route();

	return FALSE;
}

float monster_common_init_done;
void monster_common_init() {
	if (monster_common_init_done) return;
	monster_common_init_done = TRUE;
	precache_sound("misc/teleport.wav");
	CVAR_CACHE(g_monster_pushfactor);
	float g_monster_difficulty;
	if (g_campaign)
		g_monster_difficulty = g_campaign_skill;
	else
		g_monster_difficulty = cvar("g_monster_difficulty");

	monster_difficulty = 0.5 + bound(-1.5, g_monster_difficulty, 3) * 0.25;
	monster_world_frame_start_next = plugin_chain_world_frame_start;
	plugin_chain_world_frame_start = monster_world_frame_start;
}

void monster_init(void() init_func) {
	monster_common_init();
	entity_move_out_of_solid(self);
	if (find(NULL, classname, self.classname) != self)
		return;

	init_func();
}

string monster_classname() {
	float spawn_suffix = strstrofs(self.classname, "_spawn", 0);
	if (spawn_suffix >= 0) {
		return str_sub(self.classname, 8, spawn_suffix - 8);
	}
	return str_sub(self.classname, 8, -1);
}

void monster_prepare_spawn(void() spawnfunc, void() resetfunc) {
	self.weapon_think = spawnfunc;
	self.think = monster_spawn_think;
	self.use = monster_spawn_use;
	self.nextthink = 0;
	self.dmg = max(self.cnt, 1);
	self.frags = 0;
	self.reset = resetfunc;
	self.dmg_edge = cvar(strcat("g_monster_", monster_classname(), "_damage")) * monster_difficulty;
	self.dmg_force = cvar(strcat("g_monster_", monster_classname(), "_force"));
	self.health = cvar(strcat("g_monster_", monster_classname(), "_health")) * monster_difficulty;
	self.dmg_radius = cvar(strcat("g_monster_", monster_classname(), "_radius"));
	if (!self.respawntime)
		self.respawntime = 1;

	if not(self.team)
		self.team = -1;

	if (self.targetname == "") {
		self.nextthink = time;
	}
	if (self.noise != "") {
		string s = str_cdr(str_cdr(str_cdr(self.noise)));
		sound_random_precache(str_cdr(s), stof(str_car(s)));
	}
	if (self.noise1 != "")
		precache_sound(self.noise1);

	if (self.noise2 != "")
		precache_sound(self.noise2);

	if (self.noise3 != "")
		precache_sound(self.noise3);

	if (self.noise4 != "") {
		string s = self.noise4;
		while (s != "") {
			precache_sound(str_car(s));
			s = str_cdr(s);
		}
	}
	if not(self.spawnflags & MONSTER_SPAWN_STAYSTILL) {
		vector org = ENTITY_CENTER(self);
		trace_line(org, org - '0 0 64', TRACE_MOVE_WORLDONLY, NULL);
		if not(trace_startsolid)
		if (trace_fraction < 1)
			waypoint_spawn(trace_endpos + '0 0 32', trace_endpos + '0 0 32', WAYPOINTFLAG_GENERATED);
	}
}

void spawnfunc_monster_walk_path() {
	vector org = waypoint_fixorigin(ENTITY_CENTER(self));
	waypoint_spawn(org, org, WAYPOINTFLAG_GENERATED);
}

void(void) monster_monsters_init_delayed {
	string monster_list = cvar_string("g_monsters_spawn");
	string head, tail;
	tail = monster_list;
	float n, i;
	string monster_name;
	string monster_func;
	string _monster_classname;
	float monster_count;
	entity monster;
	entity oldself;
	while (tail != "") {
		head = str_car(tail);
		tail = str_cdr(tail);
		n = strstrofs(head, ":", 0);
		if (n > 0) {
			monster_name = str_sub(head, 0, n);
			monster_count = stof(str_sub(head, n + 1, -1));
		} else {
			monster_name = head;
			monster_count = 1;
		}
		_monster_classname = str_zone_ifneeded(strcat("monster_", monster_name, "_spawn"));
		monster_func = strcat("spawnfunc_monster_", monster_name, "_spawn");
		if (isfunction(monster_func)) {
			for (i = 0; i < monster_count; i++) {
				monster = spawn();
				monster.classname = _monster_classname;
				monster.cnt = 1;
				monster.respawntime = 10;
				monster.spawnflags = 3;
				oldself = self;
				self = monster;
				callfunction(monster_func);
				if not(entity_move_to_random_location(monster, VM_DPCONTENTS_SOLID | VM_DPCONTENTS_CORPSE | VM_DPCONTENTS_PLAYERCLIP, VM_DPCONTENTS_SLIME | VM_DPCONTENTS_LAVA | VM_DPCONTENTS_SKY | VM_DPCONTENTS_BODY | VM_DPCONTENTS_DONOTENTER, Q3SURFACEFLAG_SKY, 10, 1024, 256)) {
					print("Cant find place for ", monster_name, "\n");
					stdproc_remove();
				}
				self = oldself;
			}
		} else
			print("Function ", monster_func, " not found\n");
	}
}

void(void) monster_monsters_init {
	entity_initialize(NULL, monster_monsters_init_delayed, INITPRIO_LAST);
	precache_model("models/items/a_bullets.mdl");
	precache_model("models/items/a_shells.md3");
	precache_model("models/items/a_rockets.md3");
	precache_model("models/items/a_cells.md3");
	precache_sound("misc/itempickup.wav");
}

void monster_group_reset() {
}

void monster_group_counter_remove() {
	self.owner.enemy = NULL;
	entity e = NULL;
	while ((e = find(e, target2, self.targetname))) {
		e.target2 = "";
	}
	str_unzone_ifneeded(self.targetname);
	remove(self);
}

void monster_group_counter_use() {
	self.cnt = self.cnt - 1;
	if (self.cnt <= 0) {
		trigger_use_targets();
		self.use = NULL;
		self.think = monster_group_counter_remove;
		self.nextthink = time;
	}
}

void monster_group_use() {
	if (self.enemy)
		return;

	entity e = NULL;
	entity group = spawn();
	group.targetname = str_zone_ifneeded(strcat("_monster_group", ftos(self.cnt)));
	while ((e = find(e, targetname, self.target))) {
		e.target2 = group.targetname;
	}
	group.use = monster_group_counter_use;
	group.target = self.target2;
	group.owner = self;
	group.reset = monster_group_counter_remove;
	group.cnt = 0;
	self.enemy = group;
	entity oldself = self;
	while ((e = find(e, targetname, oldself.target))) {
		group.cnt = group.cnt + 1;
		self = e;
		self.use();
	}
	if (group.cnt <= 0) {
		self = group;
		monster_group_counter_remove();
	}
	self = oldself;
}

float monster_groups;
void spawnfunc_monster_group() {
	self.reset = monster_group_reset;
	self.use = monster_group_use;
	monster_groups++;
	self.cnt = monster_groups;
}


vector monster_look_to_end;
float(entity _enemy) monster_look_to {
	monster_look_to_end = monster_checkpoint(self.enemy);
	trace_line(self.origin + self.view_ofs, monster_look_to_end, TRACE_MOVE_WORLDONLY, NULL);
	if (trace_fraction == 1)
		return TRUE;

	return FALSE;
}

entity(float clientanimate, float type, float docull, entity _owner) monster_projectile {
	entity proj = projectile(clientanimate, type, docull, _owner);
	proj.realowner = proj;
	proj.team = _owner.team;
	proj.netname = _owner.netname;
	proj.classname = "monster_projectile";
	return proj;
}

void(float distance, float heardistance, float fov_factor, float attack_delay, float attack_delay_jitter, float beakspeed) monster_idle {
	self.nextthink = time;
	if (monster_look_for_player(distance, heardistance, fov_factor, attack_delay, attack_delay_jitter)) {
		return;
	}
	if (self.waterlevel == VM_WATERLEVEL_SUBMERGED) {
		if not(self.flags & MONSTER_IGNOREDROWN)
			self.velocity_z += (beakspeed - self.velocity_z) * frametime;
	}
	move_beak_simple(beakspeed * frametime);
}

float(float distance, float heardistance, float fov_factor, float attack_delay, float attack_delay_jitter, void() idle, float reachdist) monster_walk_prepare {
	self.nextthink = time;
	if (monster_look_for_player(distance, heardistance, fov_factor, attack_delay, attack_delay_jitter)) {
		return TRUE;
	}
	if (monster_walk_finished(idle, reachdist))
		return TRUE;

	return FALSE;
}

float(void() guard, void() walk) monster_hunt_prepare {
	self.nextthink = time;
	if (monster_check_target(walk, guard))
		return TRUE;

	return FALSE;
}
