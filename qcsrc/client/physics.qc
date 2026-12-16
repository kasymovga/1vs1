.float pmove_flags;
float physics_button_crouch;
float physics_jump_velocity_factor;
float physics_start_teleport_time;
float physics_start_crouch;
float physics_start_flags;
float physics_start_frametime_accumulator;
float physics_start_nofriction_time;
vector physics_start_ladder_normal;
float physics_ground_time;
float physics_ground_curtime;
float physics_ground_oldtime;
float physics_ground_teleport_bit;
vector physics_ground_origin;
vector physics_ground_rotation;
vector physics_ground_angles;
vector physics_ground_oldorigin;
vector physics_ground_oldangles;
float physics_ground_lastent;
float physics_skimming_start;
float physics_cpmdoublejump_time_start;
float physics_command_frame;
float physics_predicted;

vector(void) physics_side_adjust_view {
	makevectors('0 90 0');
	vector o = view_origin - v_forward * 500 + '0 0 1' * g_sideview_up;
	if not(main_isdemo) {
		mouse_enable("gfx/crosshairuzi");
		vector v = mouse_position();
		vector v2;
		float f = CVAR(vid_conwidth) * 0.5;
		v2_x = tan(view_fovx * 0.5 * MATH_DEG2RAD) * (v_x - f) / f;
		f = CVAR(vid_conheight) * 0.5;
		v2_y = tan(view_fovy * 0.5 * MATH_DEG2RAD) * (v_y - f) / f;
		v2_z = 0;
		vector v3 = o + v_forward * 200 - v_up * v2_y * 200 + v_right * v2_x * 200;
		//pointparticles(particleeffectnum("laser_impact"), v3, '0 0 0', 0.01);
		view_angles = vectoangles(warpzone_plane_and_line_cross(view_origin, v_forward, o, normalize(v3 - o)) - view_origin);
		view_angles_z = 0;
		view_angles_x = -view_angles_x;
		R_SetView(VM_VF_CL_VIEWANGLES, view_angles);
	}
	view_fixangle = -1;
	view_fixed_angles = '0 90 0';
	view_crosshair = FALSE;
	if (view_width / view_height > 1.35)
		view_fov = 105;
	else
		view_fov = 115;

	return o;
}

vector(void) physics_top_adjust_view {
	makevectors(g_topview_angles);
	vector o = view_origin - v_forward * 500;
	if not(main_isdemo) {
		mouse_enable("gfx/crosshairuzi");
		vector v = mouse_position();
		vector v2;
		float f = CVAR(vid_conwidth) * 0.5;
		v2_x = tan(view_fovx * 0.5 * MATH_DEG2RAD) * (v_x - f) / f;
		f = CVAR(vid_conheight) * 0.5;
		v2_y = tan(view_fovy * 0.5 * MATH_DEG2RAD) * (v_y - f) / f;
		v2_z = 0;
		vector v3 = o + v_forward * 200 - v_up * v2_y * 200 + v_right * v2_x * 200;
		view_angles = vectoangles(warpzone_plane_and_line_cross(view_origin, '0 0 1', v3, v_forward) - view_origin);
		view_angles_x = 0;
		R_SetView(VM_VF_CL_VIEWANGLES, view_angles);
	}
	view_fixangle = -1;
	view_fixed_angles = g_topview_angles;
	view_crosshair = FALSE;
	if (view_width / view_height > 1.35)
		view_fov = 105;
	else
		view_fov = 115;

	return o;
}

vector(void) physics_vehicle_adjust_view {
	if (main_isdemo)
		return view_origin;

	view_vehicle = TRUE;
	return chase_adjust_view(vehicle_adjust_view_back, vehicle_adjust_view_up);
}

void(void) physics_vehicle_read_common {
	vehicle_adjust_view_up = net_read_coord();;
	vehicle_adjust_view_back = net_read_coord();
	vehicle_adjust_view_start_offs = net_read_coord();
	vector _mins, _maxs;
	_mins = net_read_vector();
	_maxs = net_read_vector();
	setsize(self, _mins, _maxs);
}

void(entity e) physics_vehicle_common_post {
	if (extension_DP_RM_SETRENDERENTITY) {
		setentityvec(physics_player_ent, VM_ENTITY_ORIGIN, e.origin);
		setentityvec(physics_player_ent, VM_ENTITY_ANGLES, e.angles);
	}
	physics_flags = self.flags;
	setorigin(physics, e.origin + '0 0 1' * vehicle_adjust_view_start_offs - physics.view_ofs);
}

float(void) physics_max_speed_mod {
	return physics_maxspeedmod;
}

float(void) physics_jump_velocity_mod {
	return physics_jump_velocity_factor;
}

void(void) physics_check_ground_hook {
}

void(void) physics_check_water_jump_hook {
}

void(void) physics_on_jump_hook {
}

void(void) physics_on_crouch_hook {
}

void(void) physics_frame_begin_hook {
	physics_velocity_frame_begin = physics_velocity;
}

float physics_triggers_predicted;
void(void) physics_triggers_predict {
	//last command frame skipped, because it's probably not sended to server and change of angles in prediction function will cause desyncronization
	//same thing with not full frames with g_physics_fixed 1
	if (physics_plug_frame_end && (!g_physics_fixed || frametime == 0.008) && physics_command_frame < clientcommandframe) {
		vector mins1, mins2, maxs1, maxs2;
		mins2 = self.origin + self.mins;
		maxs2 = self.origin + self.maxs;
		vector o = self.origin + (self.maxs + self.mins) * 0.5;
		entity e = findradius(o, vlen(self.maxs - self.mins) * 0.5);
		for (; e; e = e.chain) {
			if (e == self) continue;
			mins1 = e.origin + e.mins;
			maxs1 = e.origin + e.maxs;
			if (
					mins1_x >= maxs2_x
					|| mins1_y >= maxs2_y
					|| mins1_z >= maxs2_z
					|| maxs1_x <= mins2_x
					|| maxs1_y <= mins2_y
					|| maxs1_z <= mins2_z
					)
				continue;

			physics_plug_frame_end(e);
		}
	}
	physics_triggers_predicted = TRUE;
}

void(void) physics_frame_end_hook {
	if not(physics_triggers_predicted)
		physics_triggers_predict();

	physics_frametime = frametime;
	physics_triggers_predicted = FALSE;
	physics_teleport_time -= frametime;
	physics_velocity_frame_end = physics_velocity;
}

.vector pmove_velocity;
float physics_stair_smoothz;
float physics_lastwj;
float physics_last_dodging;
float physics_last_FORWARD_KEY_time;
float physics_last_BACKWARD_KEY_time;
float physics_last_RIGHT_KEY_time;
float physics_last_LEFT_KEY_time;
vector(void) physics_view_origin {
	vector v;
	physics_predicted = (physics && servercommandframe && clientcommandframe && physics_movetype != VM_MOVETYPE_NONE && physics_movetype != VM_MOVETYPE_FOLLOW && !view_spectatee_status);
	if (physics_predicted) {
		float frametime_save = frametime;
		float n = clientcommandframe;
		physics_skimming = physics_skimming_start;
		physics_cpmdoublejump_time = physics_cpmdoublejump_time_start;
		entity oldself = self;
		self = physics;
		self.velocity = physics_velocity = self.pmove_velocity;
		physics_teleport_time = physics_start_teleport_time;
		physics_deadflag = player_deadflag;
		physics_cantjump = (physics_deadflag != DEAD_NO);
		physics_flags = physics_start_flags;
		if (physics_plug_pre)
			physics_plug_pre();

		physics_crouch = physics_start_crouch;
		physics_ladder_normal = physics_start_ladder_normal;
		if (physics_start_crouch) {
			setsize(self, self.crouch_mins, self.crouch_maxs);
			self.view_ofs = self.crouch_view_ofs;
		} else {
			setsize(self, self.stand_mins, self.stand_maxs);
			self.view_ofs = self.stand_view_ofs;
		}
		self.origin = physics_start_origin;
		if (physics_ground_lastent)
		if (physics_ground_origin != physics_ground_oldorigin || physics_ground_angles != physics_ground_oldangles) {
			float f;
			f = max(0, (time - physics_ground_oldtime) / (physics_ground_time - physics_ground_oldtime));
			vector ground_curorigin = (1 - f) * physics_ground_oldorigin + f * physics_ground_origin;
			self.origin = physics_start_origin - (physics_ground_origin - ground_curorigin) + physics_ground_rotation * (1 - f);
			trace_box(self.origin, self.mins, self.maxs, self.origin - '0 0 8', TRACE_MOVE_NOMONSTERS, self);
			if (trace_startsolid) {
				trace_box(self.origin + '0 0 8', self.mins, self.maxs, self.origin, TRACE_MOVE_NOMONSTERS, self);
				if not(trace_startsolid)
				if (trace_fraction < 1)
					self.origin = trace_endpos;
			} else {
				if (trace_fraction < 1)
					self.origin = trace_endpos;
			}
		}
		pmove_org = self.origin;
		self.lastwj = physics_lastwj;
		if (g_dodging || g_dodging_frozen) {
			self.last_dodging_time = physics_last_dodging;
			self.last_FORWARD_KEY_time = physics_last_FORWARD_KEY_time;
			self.last_BACKWARD_KEY_time = physics_last_BACKWARD_KEY_time;
			self.last_RIGHT_KEY_time = physics_last_RIGHT_KEY_time;
			self.last_LEFT_KEY_time = physics_last_LEFT_KEY_time;
			self.lastkeys = getstatf(STAT_PRESSED_KEYS);
		}
		physics_frametime_accumulator = physics_start_frametime_accumulator;
		physics_nofriction = physics_start_nofriction_time;
		for (physics_command_frame = servercommandframe + 1; physics_command_frame <= n; physics_command_frame++) {
			if not(RetrieveMovementFrame(physics_command_frame)) {
				break;
			}
			frametime = input_timelength;
			physics_button_crouch = input_buttons & 16;
			physics_movement = input_movevalues;
			physics_v_angle = input_angles;
			physics_button_jump = input_buttons & 2;
			self.angles_y = input_angles_y;
			physics_player();
		}
		physics_lastcommandframe = physics_command_frame;
		if (physics_frametime_accumulator) {
			frametime = physics_frametime_accumulator;
			physics_player_frame();
		}
		if (physics_plug_post)
			physics_plug_post();

		self = oldself;
		frametime = frametime_save;
		v = physics.origin + physics.view_ofs;
		if (CVAR(cl_stairsmoothspeed)) {
			if (!(physics_flags & FLAG_ONGROUND) || physics_start_teleport_time > 0 || physics_was_teleported || physics_ground_lastent) {
				physics_stair_smoothz = v_z;
				physics_was_teleported = FALSE;
			} else {
				if (v_z > physics_stair_smoothz) {
					v_z = bound(v_z - sv_stepheight, physics_stair_smoothz + frametime * autocvar_cl_stairsmoothspeed, v_z);
				} else {
					v_z = bound(v_z, physics_stair_smoothz - frametime * autocvar_cl_stairsmoothspeed, v_z + sv_stepheight);
				}
				physics_stair_smoothz = v_z;
			}
		}
		if not(view_camera_free_active)
			R_SetView(VM_VF_ORIGIN, v);

		physics_end_origin = physics.origin;
	} else {
		physics_end_origin = pmove_org;
		physics_flags = physics_start_flags;
		v = physics_end_origin + '0 0 1' * getstati(VM_STAT_VIEWHEIGHT);
		if (view_camera_correction_needed) {
			if not(CVAR(chase_active))
			if not(view_camera_free_active)
				R_SetView(VM_VF_ORIGIN, v);

			view_camera_correction_needed = FALSE;
		}
	}
	return v;
}

void(void) physics_camera_setup {
	if (physics) {
		if (physics_plug_adjust_view) {
			view_camera_origin = physics_plug_adjust_view();
		} else
			view_camera_origin = view_origin;

		if not(view_camera_free_active) {
			if (physics_predicted)
			if not(physics_player_ent) {
				if (extension_DP_RM_SETRENDERENTITY) {
					if not(main_isdemo) {
						setentityvec(player_localentnum, VM_ENTITY_ORIGIN, physics.origin);
						vector v;
						v_x = 0;
						v_z = 0;
						v_y = view_angles_y;
						if (physics_deadflag == DEAD_NO)
							setentityvec(player_localentnum, VM_ENTITY_ANGLES, v);
					}
				} else {
					if (CVAR(chase_active))
						physics_end_origin = physics_start_origin;
				}
			}
			if (CVAR(chase_active) && !physics_plug_adjust_view && !view_observer_status) {
				view_angles += '0 1 0' * CVAR(chase_angle);
				makevectors(view_fixangle ? view_fixed_angles : view_angles);
				trace_box(view_camera_origin, '-4 -4 -4', '4 4 4', view_camera_origin - v_forward * CVAR(chase_back), TRACE_MOVE_NORMAL, world);
				view_camera_origin = trace_endpos;
				trace_box(view_camera_origin, '-4 -4 -4', '4 4 4', view_camera_origin + v_up * CVAR(chase_up), TRACE_MOVE_NORMAL, world);
				view_camera_origin = trace_endpos;
			}
			R_SetView(VM_VF_ORIGIN, view_camera_origin);
		}
	} else {
		view_camera_origin = view_origin;
	}
}

float physics_player_content;
void(float isnew) physics_read {
	float f = net_read_short();
	float f2;
	if (f & 16384)
		f2 = net_read_byte();
	else
		f2 = 0;

	physics = self;
	if (f & 1) {
		self.classname = "physics_player";
		if (cvar("cl_movement_replay"))
			cvar_clientsettemp("cl_movement_replay", "0");

		sv_stepheight = net_read_coord();
		g_stepairslowdown = net_read_coord();
		sv_gravity = net_read_coord();
		sv_maxairspeed = net_read_coord();
		sv_maxspeed = net_read_coord();
		sv_friction = net_read_coord();
		sv_accelerate = net_read_coord();
		sv_airaccelerate = net_read_coord();
		sv_airaccel_sideways_friction = net_read_coord();
		sv_airaccel_qw = net_read_coord();
		sv_stopspeed = net_read_coord();
		sv_airstopaccelerate = net_read_coord();
		sv_airstrafeaccelerate = net_read_coord();
		sv_maxairstrafespeed = net_read_coord();
		sv_aircontrol = net_read_coord();
		sv_warsowbunny_turnaccel = net_read_coord();
		sv_warsowbunny_airforwardaccel = net_read_coord();
		sv_warsowbunny_accel = net_read_coord();
		sv_warsowbunny_topspeed = net_read_coord();
		sv_warsowbunny_backtosideratio = net_read_coord();
		sv_jumpvelocity = net_read_coord();
		sv_waterjumpvelocity = net_read_coord();
		g_skimming_time = net_read_coord();
		g_waterfriction = net_read_coord();
		g_wateraccelerate = net_read_coord();
		g_maxwaterspeed = net_read_coord();
		float switches = net_read_coord();
		g_velocity_rounding = switches & 1;
		g_slicksurfaces_allowjump = switches & 2;
		sv_pogostick = switches & 4;
		sv_disable_crouch = switches & 8;
		sv_gameplayfix_q2airaccelerate = switches & 16;
		g_walljump = switches & 32;
		g_dodging = switches & 64;
		g_dodging_frozen = switches & 128;
		if (switches & 256) //g_playerclip_collisions
			physics_player_content = VM_DPCONTENTS_SOLID | VM_DPCONTENTS_PLAYERCLIP;
		else
			physics_player_content = VM_DPCONTENTS_SOLID;

		if not(switches & 512) //mod_q3bsp_curves_collisions
			cvar_clientsettemp("mod_q3bsp_curves_collisions" , "0");

		if (switches & 8192) //mod_collision_bih
			cvar_clientsettemp("mod_collision_bih" , "1");
		else
			cvar_clientsettemp("mod_collision_bih" , "0");

		g_q2doublejump = switches & 1024;
		g_doublejump_nopogostick = switches & 2048;
		g_slicksurfaces_levitation = switches & 4096;
		g_jumpvelocity_nodecrease = switches & 16384;
		g_cpmdoublejump = switches & 32768;
		g_jumpvelocity_noincrease = switches & 65536;
		g_physics_fixed = switches & 131072;
		g_adjust_view_offset = switches & 262144;
		if (switches & 524288) //collision_triangle_directional
			cvar_clientsettemp("collision_triangle_directional" , "-1");
		else if (switches & 1048576)
			cvar_clientsettemp("collision_triangle_directional" , "1");
		else
			cvar_clientsettemp("collision_triangle_directional" , "0");

		g_sideview = switches & 2097152;
		g_topview = switches & 4194304;
		g_doublejump = switches & 8388608;
		switches = net_read_byte();
		g_overbounce = switches & 1;
		if (switches & 2)
			cvar_clientsettemp("collision_surfaceflagsmerge", "1");
		else
			cvar_clientsettemp("collision_surfaceflagsmerge", "0");

		g_climb = switches & 4;
		g_walk_align_to_ground = switches & 8;
		g_nofriction_cpm_hacks = switches & 16;
		g_steponskydamage = switches & 32;
		g_steponslope = switches & 64;
		g_waterfriction_use_waterlevel = switches & 128;
		if (g_sideview)
			physics_plug_adjust_view = physics_side_adjust_view;
		else if (g_topview)
			physics_plug_adjust_view = physics_top_adjust_view;

		physics_have_doubjejump = (g_q2doublejump || g_cpmdoublejump);
		if (g_walljump) {
			g_walljump_delay = net_read_coord();
			g_walljump_delay_other_plane = net_read_coord();
			g_walljump_force = net_read_coord();
			g_walljump_velocity_xy_factor = net_read_coord();
			g_walljump_velocity_z_factor = net_read_coord();
			g_walljump_velocity_reflection = net_read_coord();
			g_walljump_other_plane_cos = net_read_coord();
		}
		if (g_dodging || g_dodging_frozen) {
			g_dodging_horiz_speed = net_read_coord();
			g_dodging_up_speed = net_read_coord();
			g_dodging_delay = net_read_coord();
			g_dodging_frozen_delay = net_read_coord();
			g_dodging_frozen_factor = net_read_coord();
		}
		if (g_sideview) {
			g_sideview_up = net_read_short();
		}
		if (g_topview) {
			g_topview_angles_x = net_read_short();
			g_topview_angles_y = net_read_short();
		}
		if (g_climb) {
			g_climb_height = net_read_coord();
			g_climb_speed = net_read_coord();
		}
		if (g_doublejump)
			g_doublejump_speed = net_read_coord();
	}
	if (f & 2) {
		self.crouch_mins_x = net_read_coord();
		self.crouch_mins_y = net_read_coord();
		self.crouch_mins_z = net_read_coord();
		self.crouch_maxs_x = net_read_coord();
		self.crouch_maxs_y = net_read_coord();
		self.crouch_maxs_z = net_read_coord();
		self.stand_mins_x = net_read_coord();
		self.stand_mins_y = net_read_coord();
		self.stand_mins_z = net_read_coord();
		self.stand_maxs_x = net_read_coord();
		self.stand_maxs_y = net_read_coord();
		self.stand_maxs_z = net_read_coord();
		self.crouch_view_ofs_x = net_read_coord();
		self.crouch_view_ofs_y = net_read_coord();
		self.crouch_view_ofs_z = net_read_coord();
		self.stand_view_ofs_x = net_read_coord();
		self.stand_view_ofs_y = net_read_coord();
		self.stand_view_ofs_z = net_read_coord();
	}
	if (f & 4) {
		physics_start_origin_x = net_read_coord();
		physics_start_origin_y = net_read_coord();
		physics_start_origin_z = net_read_coord();
		physics_velocity_frame_begin = self.pmove_velocity;
		self.pmove_velocity_x = net_read_coord();
		self.pmove_velocity_y = net_read_coord();
		self.pmove_velocity_z = net_read_coord();
		physics_start_flags = net_read_coord();
		physics_velocity_frame_end = self.pmove_velocity;
		physics_frametime = server_ticrate;
		physics_is_player = f & 8;
		self.solid = (physics_is_player ? VM_SOLID_SLIDEBOX : VM_SOLID_NOT);
		physics_ladder = f & 32;
		physics_ladder_iswater = f & 64;
		physics_start_crouch = f & 256;
		if (physics_ladder && physics_ladder_iswater) {
			physics_ladder_speed = net_read_coord();
			physics_ladder_watertype = net_read_coord();
			physics_ladder_top = net_read_coord();
		}
		if (f & 128) {
			physics_start_ladder_normal = net_read_vector();
		} else
			physics_start_ladder_normal = '0 0 0';

		if (f & 512) {
			physics_maxspeedmod = net_read_coord();
			physics_jump_velocity_factor = net_read_coord();
		} else {
			physics_maxspeedmod = 1;
			physics_jump_velocity_factor = 1;
		}
		if (f & 1024)
			physics_movetype = net_read_byte();
		else
			physics_movetype = VM_MOVETYPE_QCWALK;

		if (physics_flags & FLAG_SWIM) //noclip
			self.dphitcontentsmask = 0;
		else
			self.dphitcontentsmask = physics_player_content;

		if (f & 2048)
			physics_gravity_factor = net_read_coord();
		else
			physics_gravity_factor = 1;

		if (f & 4096) {
			physics_start_teleport_time = net_read_coord();
			physics_was_teleported = TRUE;
		} else
			physics_start_teleport_time = -1;

		if (f & 8192) {
			physics_lastwj = net_read_coord();
		} else
			physics_lastwj = 0;

		if (g_dodging) {
			physics_last_dodging = 0;
			physics_last_FORWARD_KEY_time = 0;
			physics_last_BACKWARD_KEY_time = 0;
			physics_last_LEFT_KEY_time = 0;
			physics_last_RIGHT_KEY_time = 0;
		}
		if (f2 & 4) {
			float dodging_flags = net_read_byte();
			if (dodging_flags & 1) physics_last_dodging = net_read_coord();
			if (dodging_flags & 2) physics_last_FORWARD_KEY_time = net_read_coord();
			if (dodging_flags & 4) physics_last_BACKWARD_KEY_time = net_read_coord();
			if (dodging_flags & 8) physics_last_LEFT_KEY_time = net_read_coord();
			if (dodging_flags & 16) physics_last_RIGHT_KEY_time = net_read_coord();
		}
		if (f2 & 8) {
			physics_start_frametime_accumulator = net_read_coord();
		}
		if (f2 & 16)
			physics_start_nofriction_time = net_read_coord();
		else
			physics_start_nofriction_time = 0;

		if (f & 32768) {
			physics_ground_oldangles = physics_ground_angles;
			physics_ground_oldorigin = physics_ground_origin;
			physics_ground_oldtime = physics_ground_time;
			float ground_ent = net_read_coord();
			physics_ground_origin = net_read_vector();
			float tb = net_read_byte();
			physics_ground_angles = net_read_vector();
			physics_ground_time = time;
			if (physics_ground_lastent != ground_ent || physics_ground_teleport_bit != tb) {
				physics_ground_oldangles = physics_ground_angles;
				physics_ground_oldorigin = physics_ground_origin;
				physics_ground_oldtime = physics_ground_time;
				physics_ground_lastent = ground_ent;
				physics_ground_teleport_bit = tb;
			}
			vector r1, r2, v;
			makevectors(physics_ground_angles);
			v = (self.origin + '0 0 0.5' * (self.maxs_z + self.mins_z)) - physics_ground_origin;
			r1_x = v_forward * v;
			r1_y = v_right * v;
			r1_z = v_up * v;
			makevectors(physics_ground_oldangles);
			r2 = v_forward * r1_x + v_right * r1_y + v_up * r1_z;
			physics_ground_rotation = r2 - v;
		} else {
			physics_ground_lastent = 0;
		}
		if (f2 & 1) {
			physics_skimming_start = net_read_coord();
		} else {
			physics_skimming_start = 0;
		}
		if (f2 & 2) {
			physics_cpmdoublejump_time_start = net_read_coord();
		} else {
			physics_cpmdoublejump_time_start = 0;
		}
		if (view_spectatee_status) physics_flags = ((f & 16) ? FLAG_ONGROUND : 0);
	}
}
