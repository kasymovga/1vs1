string(string s) race_records_html_escape {
	string cache_path = strcat("race_records_html_escape_cache/", uri_escape(s));
	string cache = db_get(db_temp, cache_path);
	if (cache != "") {
		return cache;
	}
	float i, n = strlen(s);
	float c;
	string sc = "";
	for (i = 0; i < n; i++) {
		c = stoc(s, i);
		if (c & 0xE000) {
			c &= ~0xE000;
		}
		if (c == '&')
			sc = strcat(sc, "&amp;");
		else if (c == '<')
			sc = strcat(sc, "&lt;");
		else if (c == '>')
			sc = strcat(sc, "&gt;");
		else if ((c >= 32 && c <= 127) || c > 255)
			sc = strcat(sc, ctos(c));
		else if (c == 1)
			sc = strcat(sc, "&#9588;");
		else if (c == 2)
			sc = strcat(sc, "&#9620;");
		else if (c == 3)
			sc = strcat(sc, "&#9590;");
		else if (c == 4)
			sc = strcat(sc, "&#9601;");
		else if (c == 5)
			sc = strcat(sc, "&#9728;");
		else if (c == 6)
			sc = strcat(sc, "&#134;");
		else if (c == 7)
			sc = strcat(sc, "#");
		else if (c == 8)
			sc = strcat(sc, "#");
		else if (c == 9)
			sc = strcat(sc, "");
		else if (c == 10)
			sc = strcat(sc, "");
		else if (c == 11)
			sc = strcat(sc, "#");
		else if (c == 12)
			sc = strcat(sc, "&#149;");
		else if (c == 13)
			sc = strcat(sc, "&#9657;");
		else if (c == 14)
			sc = strcat(sc, "&#9728;");
		else if (c == 15)
			sc = strcat(sc, "&#9728;");
		else if (c == 16)
			sc = strcat(sc, "[");
		else if (c == 17)
			sc = strcat(sc, "]");
		else if (c == 18)
			sc = strcat(sc, "0");
		else if (c == 19)
			sc = strcat(sc, "1");
		else if (c == 20)
			sc = strcat(sc, "2");
		else if (c == 21)
			sc = strcat(sc, "3");
		else if (c == 22)
			sc = strcat(sc, "4");
		else if (c == 23)
			sc = strcat(sc, "5");
		else if (c == 24)
			sc = strcat(sc, "6");
		else if (c == 25)
			sc = strcat(sc, "7");
		else if (c == 26)
			sc = strcat(sc, "&#183;");
		else if (c == 27)
			sc = strcat(sc, "9");
		else if (c == 28)
			sc = strcat(sc, "&#9728;");
		else if (c == 29)
			sc = strcat(sc, "&lt;");
		else if (c == 30)
			sc = strcat(sc, "=");
		else if (c == 31)
			sc = strcat(sc, "&gt;");
		//32-126 printable ascii codes
		//else if (c == '\\')
		//	sc = strcat(sc, "&#92;");
		else if (c == 127) // backspace
			sc = strcat(sc, "&#9618;");
		else if (c == 128)
			sc = strcat(sc, "&lt;");
		else if (c == 129)
			sc = strcat(sc, "=");
		else if (c == 130)
			sc = strcat(sc, "&gt;");
		else if (c == 131)
			sc = strcat(sc, "#");
		else if (c == 132)
			sc = strcat(sc, "#");
		else if (c == 133)
			sc = strcat(sc, ".");
		else if (c == 134)
			sc = strcat(sc, "#");
		else if (c == 135)
			sc = strcat(sc, "#");
		else if (c == 136)
			sc = strcat(sc, "#");
		else if (c == 137)
			sc = strcat(sc, "#");
		else if (c == 138)
			sc = strcat(sc, "");
		else if (c == 139)
			sc = strcat(sc, "#");
		else if (c == 140)
			sc = strcat(sc, "&iquest;");
		else if (c == 141)
			sc = strcat(sc, "&#9654;");
		else if (c == 142)
			sc = strcat(sc, ".");
		else if (c == 143)
			sc = strcat(sc, ".");
		else if (c == 144)
			sc = strcat(sc, "[");
		else if (c == 145)
			sc = strcat(sc, "]");
		else if (c == 146)
			sc = strcat(sc, "0");
		else if (c == 147)
			sc = strcat(sc, "1");
		else if (c == 148)
			sc = strcat(sc, "2");
		else if (c == 149)
			sc = strcat(sc, "3");
		else if (c == 150)
			sc = strcat(sc, "4");
		else if (c == 151)
			sc = strcat(sc, "5");
		else if (c == 152)
			sc = strcat(sc, "6");
		else if (c == 153)
			sc = strcat(sc, "7");
		else if (c == 154)
			sc = strcat(sc, "8");
		else if (c == 155)
			sc = strcat(sc, "9");
		else if (c == 156)
			sc = strcat(sc, ".");
		else if (c == 157)
			sc = strcat(sc, "&#9592;");
		else if (c == 158)
			sc = strcat(sc, "$#9473;");
		else if (c == 159)
			sc = strcat(sc, "&#9594;");
		else if (c == 160)
			sc = strcat(sc, "");
		else if (c == 161)
			sc = strcat(sc, "!");
		else if (c == 162)
			sc = strcat(sc, "\"");
		else if (c == 163)
			sc = strcat(sc, "#");
		else if (c == 164)
			sc = strcat(sc, "$");
		else if (c == 165)
			sc = strcat(sc, "%");
		else if (c == 166)
			sc = strcat(sc, "&");
		else if (c == 167)
			sc = strcat(sc, "&#39");
		else if (c == 168)
			sc = strcat(sc, "_");
		else if (c == 169)
			sc = strcat(sc, "(");
		else if (c == 170)
			sc = strcat(sc, ")");
		else if (c == 171)
			sc = strcat(sc, "*");
		else if (c == 172)
			sc = strcat(sc, "+");
		else if (c == 173)
			sc = strcat(sc, ",");
		else if (c == 174)
			sc = strcat(sc, "-");
		else if (c == 175)
			sc = strcat(sc, "&#47;");
		else if (c == 176)
			sc = strcat(sc, "0");
		else if (c == 177)
			sc = strcat(sc, "1");
		else if (c == 178)
			sc = strcat(sc, "2");
		else if (c == 179)
			sc = strcat(sc, "3");
		else if (c == 180)
			sc = strcat(sc, "4");
		else if (c == 181)
			sc = strcat(sc, "5");
		else if (c == 182)
			sc = strcat(sc, "6");
		else if (c == 183)
			sc = strcat(sc, "7");
		else if (c == 184)
			sc = strcat(sc, "8");
		else if (c == 185)
			sc = strcat(sc, "9");
		else if (c == 186)
			sc = strcat(sc, ":");
		else if (c == 187)
			sc = strcat(sc, ";");
		else if (c == 188)
			sc = strcat(sc, "&lt;");
		else if (c == 189)
			sc = strcat(sc, "=");
		else if (c == 190)
			sc = strcat(sc, "&gt;");
		else if (c == 191)
			sc = strcat(sc, "?");
		else if (c == 192)
			sc = strcat(sc, "@");
		else if (c == 193)
			sc = strcat(sc, "A");
		else if (c == 194)
			sc = strcat(sc, "B");
		else if (c == 195)
			sc = strcat(sc, "C");
		else if (c == 196)
			sc = strcat(sc, "D");
		else if (c == 197)
			sc = strcat(sc, "E");
		else if (c == 198)
			sc = strcat(sc, "F");
		else if (c == 199)
			sc = strcat(sc, "G");
		else if (c == 200)
			sc = strcat(sc, "H");
		else if (c == 201)
			sc = strcat(sc, "I");
		else if (c == 202)
			sc = strcat(sc, "J");
		else if (c == 203)
			sc = strcat(sc, "K");
		else if (c == 204)
			sc = strcat(sc, "L");
		else if (c == 205)
			sc = strcat(sc, "M");
		else if (c == 206)
			sc = strcat(sc, "N");
		else if (c == 207)
			sc = strcat(sc, "O");
		else if (c == 208)
			sc = strcat(sc, "P");
		else if (c == 209)
			sc = strcat(sc, "Q");
		else if (c == 210)
			sc = strcat(sc, "R");
		else if (c == 211)
			sc = strcat(sc, "S");
		else if (c == 212)
			sc = strcat(sc, "T");
		else if (c == 213)
			sc = strcat(sc, "U");
		else if (c == 214)
			sc = strcat(sc, "V");
		else if (c == 215)
			sc = strcat(sc, "W");
		else if (c == 216)
			sc = strcat(sc, "X");
		else if (c == 217)
			sc = strcat(sc, "Y");
		else if (c == 218)
			sc = strcat(sc, "Z");
		else if (c == 219)
			sc = strcat(sc, "[");
		else if (c == 220)
			sc = strcat(sc, "&#92;");
		else if (c == 221)
			sc = strcat(sc, "]");
		else if (c == 222)
			sc = strcat(sc, "^");
		else if (c == 223)
			sc = strcat(sc, "_");
		else if (c == 224)
			sc = strcat(sc, "`");
		else if (c == 225)
			sc = strcat(sc, "a");
		else if (c == 226)
			sc = strcat(sc, "b");
		else if (c == 227)
			sc = strcat(sc, "c");
		else if (c == 228)
			sc = strcat(sc, "d");
		else if (c == 229)
			sc = strcat(sc, "e");
		else if (c == 230)
			sc = strcat(sc, "f");
		else if (c == 231)
			sc = strcat(sc, "g");
		else if (c == 232)
			sc = strcat(sc, "h");
		else if (c == 233)
			sc = strcat(sc, "i");
		else if (c == 234)
			sc = strcat(sc, "j");
		else if (c == 235)
			sc = strcat(sc, "k");
		else if (c == 236)
			sc = strcat(sc, "l");
		else if (c == 237)
			sc = strcat(sc, "m");
		else if (c == 238)
			sc = strcat(sc, "n");
		else if (c == 239)
			sc = strcat(sc, "o");
		else if (c == 240)
			sc = strcat(sc, "p");
		else if (c == 241)
			sc = strcat(sc, "q");
		else if (c == 242)
			sc = strcat(sc, "r");
		else if (c == 243)
			sc = strcat(sc, "s");
		else if (c == 244)
			sc = strcat(sc, "t");
		else if (c == 245)
			sc = strcat(sc, "u");
		else if (c == 246)
			sc = strcat(sc, "v");
		else if (c == 247)
			sc = strcat(sc, "w");
		else if (c == 248)
			sc = strcat(sc, "x");
		else if (c == 249)
			sc = strcat(sc, "y");
		else if (c == 250)
			sc = strcat(sc, "z");
		else if (c == 251)
			sc = strcat(sc, "{");
		else if (c == 252)
			sc = strcat(sc, "|");
		else if (c == 253)
			sc = strcat(sc, "}");
		else if (c == 254)
			sc = strcat(sc, "~");
		else if (c == 255)
			sc = strcat(sc, "&#9664;");
	}
	s = sc;
	c = strstrofs(s, "^", 0); //look for colorcode symbol
	float spanopened = FALSE;
	string chr, rgb;
	if (c >= 0) {
		sc = "";
		for (; s != "";) {
			sc = strcat(sc, str_sub(s, 0, c));
			s = str_sub(s, c + 1, -1);
			chr = str_sub(s, 0, 1);
			if (chr == "" || chr == "^") { //nothing or secondary ^
				//print("no color code\n");
				sc = strcat(sc, "^");
				s = str_sub(s, 1, -1); //skip character (if presented)
			} else if (strstrofs("0123456789", chr, 0) >= 0) { //simple color code
				//print("simple color code\n");
				s = str_sub(s, 1, -1); //skip character
				rgb = "";
				if (spanopened) sc = strcat(sc, "</span>");
				spanopened = FALSE;
				if (chr == "0") {
					rgb = "444";
				} else if (chr == "1") {
					rgb = "F44";
				} else if (chr == "2") {
					rgb = "4F4";
				} else if (chr == "3") {
					rgb = "BB4";
				} else if (chr == "4") {
					rgb = "44F";
				} else if (chr == "5") {
					rgb = "4DD";
				} else if (chr == "6") {
					rgb = "D4D";
				} else if (chr == "7") {
					//default color
				} else if (chr == "8") {
					rgb = "666";
				} else if (chr == "9") {
					rgb = "888";
				}
				if (rgb != "") {
					sc = strcat(sc, "<span style=\"color: #", rgb, "\">");
					spanopened = TRUE;
				}
			} else if (chr == "x") { //complex color code
				//print("complex color code\n");
				rgb = "";
				chr = str_sub(s, 1, 1);
				if (chr != "" && strstrofs("0123456789abcdefABCDEF", chr, 0) >= 0) {
					rgb = chr;
					chr = str_sub(s, 2, 1);
					if (chr != "" && strstrofs("0123456789abcdefABCDEF", chr, 0) >= 0) {
						rgb = strcat(rgb, chr);
						chr = str_sub(s, 3, 1);
						if (chr != "" && strstrofs("0123456789abcdefABCDEF", chr, 0) >= 0) {
							rgb = strcat(rgb, chr);
							if (spanopened) sc = strcat(sc, "</span>");
							sc = strcat(sc, "<span style=\"color: #", rgb, "\">");
							spanopened = TRUE;
							s = str_sub(s, 4, -1); //skip character
						} else {
							sc = strcat(sc, "^x");
							s = str_sub(s, 1, -1); //skip character
						}
					} else {
						sc = strcat(sc, "^x");
						s = str_sub(s, 1, -1); //skip character
					}
				} else {
					sc = strcat(sc, "^x");
					s = str_sub(s, 1, -1); //skip character
				}
			} else {
				sc = strcat(sc, "^", chr);
				s = str_sub(s, 1, -1); //skip character
			}
			c = strstrofs(s, "^", 0);
			if (c < 0) {
				sc = strcat(sc, s);
				break;
			}
		}
		if (spanopened) sc = strcat(sc, "</span>");
		db_put(db_temp, cache_path, sc);
		return sc;
	}
	db_put(db_temp, cache_path, s);
	return s;
}

string (float t) race_records_time_to_string {
	return strcat(ftos(t), "t8");
}

float (string s) race_records_string_to_time {
	float t;
	if (s == "") return 0;
	if (str_sub(s, -2, 2) == "t8") // 8 ms tics
		t = stof(s);
	else {
		t = ceil((stof(s) * 10) / 8);
	}
	return t;
}

void(float f, string s, string path) race_records_to_html_segment {
	float f2 = fopen(path, FILE_READ);
	if (f2 < 0) {
		fputs(f, s);
		f2 = fopen(path, FILE_WRITE);
		if (f >= 0) {
			fputs(f2, s);
			fclose(f2);
		} else {
			print("Can't open ", path, " for writing\n");
		}
	} else {
		string line;
		while ((line = fgets(f2))) {
			fputs(f, strcat(line, "\n"));
		}
		fclose(f2);
	}
}

void(float f) race_records_to_html_top {
	string s = "<html>\n"
			"<head>\n"
			"<title>CTS record table</title>\n"
			"<style>\n"
			"body {\n"
			"	background-color: black;\n"
			"	color: white;\n"
			"}\n"
			"</style>\n"
			"</head>\n"
			"<body>\n"
			"<script>\n"
			"function sortTable(column) {\n"
			"	var x, y;\n"
			"	var table = document.getElementById(\"recordTable\");\n"
			"	var rows = table.rows;\n"
			"	for (var i = rows.length - 2; i > 0; i--) {\n"
			"		for (var j = i; j < rows.length - 1; j++) {\n"
			"			x = rows[j].getElementsByTagName(\"TD\")[column];\n"
			"			y = rows[j + 1].getElementsByTagName(\"TD\")[column];\n"
			"			if (x.innerHTML.toLowerCase() > y.innerHTML.toLowerCase()) {\n"
			"				rows[j].parentNode.insertBefore(rows[j + 1], rows[j]);\n"
			"			} else {\n"
			"				break;\n"
			"			}\n"
			"		}\n"
			"	}\n"
			"}\n"
			"</script>\n"
			"<table  id='recordTable'>\n"
			"<tr>\n"
			"<th><a href='#' onclick=\"sortTable(0)\">Map</a>\n";
	float i, j;
	for (i = 0; i < 10; i++) {
		j = i * 2 + 1;
		s = strcat(s, "<th><a href='#' onclick=\"sortTable(", ftos(j), ")\">Time #", ftos(i + 1), "</a>");
		s = strcat(s, "<th><a href='#' onclick=\"sortTable(", ftos(j + 1), ")\">Player #", ftos(i + 1), "</a>\n");
	}
	race_records_to_html_segment(f, s, "cts_records_template_top.html");
}

void(float f) race_records_to_html_bottom {
	race_records_to_html_segment(f,
			"</table>\n"
			"</body>\n"
			"</html>\n"
			, "cts_records_template_bottom.html");
}

void(void) race_records_to_html {
	if not(cvar("sv_cts_records_to_html")) return;
	if not(race_records_modified) {
		if (file_exists("cts_records.html")) return; //nothing to do
	}
	float f = fopen("cts_records.html", FILE_WRITE);
	if (f < 0) {
		print("Saving records to html failed: cannot open cts_records.html\n");
		return;
	}
	print("Writing cts_records.html\n");
	map_info_enumerate();
	map_info_filter_game_type(MAP_INFO_TYPE_CTS, map_info_required_flags(), map_info_forbidden_flags(), 1);
	race_records_to_html_top(f);
	string m, n, id, p, s;
	float breaked, t, i, j;
	for (i = 0; i < map_info_count; ++i) {
		m = map_info_glob_item(map_info_filter_list_lookup(i));
		s = strcat(m, race_records_path);
		fputs(f, strcat("<tr><td>", race_records_html_escape(m), "\n"));
		breaked = FALSE;
		for (j = 0; j < 10; j++) {
			n = "";
			p = "";
			if not(breaked) {
				if (j > 0) p = strcat(ftos(j), "/");
				id = db_get(db_server, strcat(s, p, "id"));
				if (id == "") {
					n = db_get(db_server, strcat(s, p, "netname"));
				} else {
					n = db_get(db_server, strcat("raceid2n/", id));
				}
				if (n == "") breaked = TRUE;
			}
			if (breaked) {
				fputs(f, "<td>\n<td>\n");
			} else {
				t = race_records_string_to_time(db_get(db_server, strcat(s, p, "time")));
				fputs(f, strcat("<td>", TIME_ENCODED_TOSTRING(t), "\n"));
				fputs(f, strcat("<td>", race_records_html_escape(n), "\n"));
			}
		}
	}
	race_records_to_html_bottom(f);
	fclose(f);
}

void(void) race_records_load {
	string s = strcat(mapname, race_records_path);
	string n, id;
	float t, sp, d;
	id = db_get(db_server, strcat(s, "id"));
	float modified = FALSE;
	if (id != "") {
		n = db_get(db_server, strcat("raceid2n/", id));
		if (n == "") {
			print("Missed name for id\n");
			n = "<BROKEN>";
		}
	} else
		n = db_get(db_server, strcat(s, "netname"));

	t = race_records_string_to_time(db_get(db_server, strcat(s, "time")));
	sp = stof(db_get(db_server, strcat(s, "speed")));
	d = stof(db_get(db_server, strcat(s, "date")));
	if (t && (n != "" || id != "")) {
		if not(race_records_put(n, id, t, sp, d)) {
			if (id != "") {
				race_records_id_ref_counter_decrease(id);
				modified = TRUE;
			}
			print("Warning: records table line 1 failed\n");
		}
	}
	float i;
	for (i = 1; i < 10; i++) {
		id = db_get(db_server, strcat(s, ftos(i), "/id"));
		if (id != "") {
			n = db_get(db_server, strcat("raceid2n/", id));
			if (n == "") {
				print("Missed name for id\n");
				n = "<BROKEN>";
			}
		} else
			n = db_get(db_server, strcat(s, ftos(i), "/netname"));

		t = race_records_string_to_time(db_get(db_server, strcat(s, ftos(i), "/time")));
		sp = stof(db_get(db_server, strcat(s, ftos(i), "/speed")));
		d = stof(db_get(db_server, strcat(s, ftos(i), "/date")));
		if (t && (n != "" || id != "")) {
			if not(race_records_put(n, id, t, sp, d)) {
				if (id != "") {
					race_records_id_ref_counter_decrease(id);
					modified = TRUE;
				}
				print("Warning: records table line ", ftos(i + 1), " failed\n");
			}
		}
	}
	race_records_modified = modified;
}

void(void) race_records_save {
	float t, sp, d;
	string n, id;
	t = race_records_time[0];
	n = race_records_name[0];
	id = race_records_id[0];
	sp = race_records_speed[0];
	d = race_records_date[0];
	db_put(db_server, strcat(mapname, race_records_path, "time"),  ((t > 0) ? race_records_time_to_string(t) : ""));
	if (id != "") {
		db_put(db_server, strcat(mapname, race_records_path, "id"), id);
		db_put(db_server, strcat(mapname, race_records_path, "netname"), "");
	} else {
		db_put(db_server, strcat(mapname, race_records_path, "id"), "");
		db_put(db_server, strcat(mapname, race_records_path, "netname"), n);
	}
	db_put(db_server, strcat(mapname, race_records_path, "speed"), ((sp > 0) ? ftos(sp) : ""));
	db_put(db_server, strcat(mapname, race_records_path, "date"), ((d > 0) ? ftos(d) : ""));
	float i;
	for (i = 1; i < 10; i++) {
		t = race_records_time[i];
		n = race_records_name[i];
		sp = race_records_speed[i];
		id = race_records_id[i];
		d = race_records_date[i];
		db_put(db_server, strcat(mapname, race_records_path, ftos(i), "/time"), ((t > 0) ? race_records_time_to_string(t) : ""));
		if (id != "") {
			db_put(db_server, strcat(mapname, race_records_path, ftos(i), "/id"), id);
			db_put(db_server, strcat(mapname, race_records_path, ftos(i), "/netname"), "");
		} else {
			db_put(db_server, strcat(mapname, race_records_path, ftos(i), "/id"), "");
			db_put(db_server, strcat(mapname, race_records_path, ftos(i), "/netname"), n);
		}
		db_put(db_server, strcat(mapname, race_records_path, ftos(i), "/speed"), ((sp > 0) ? ftos(sp) : ""));
		db_put(db_server, strcat(mapname, race_records_path, ftos(i), "/date"), ftos(d));
	}
}

void(float i) race_records_delete {
	float j;
	string n, id;
	float t, sp, d;
	n = race_records_name[i];
	id = race_records_id[i];
	if (id != "")
		race_records_id_ref_counter_decrease(id);

	str_unzone_ifneeded(n);
	race_records_name[i] = "";
	str_unzone_ifneeded(id);
	race_records_id[i] = "";
	for (j = i; j < 9; j++) {
		n = race_records_name[j + 1];
		id = race_records_id[j + 1];
		t = race_records_time[j + 1];
		sp = race_records_speed[j + 1];
		d = race_records_date[j + 1];
		race_records_name[j] = n;
		race_records_id[j] = id;
		race_records_time[j] = t;
		race_records_speed[j] = sp;
		race_records_date[j] = d;
	}
	race_records_name[9] = "";
	race_records_id[9] = "";
	race_records_time[9] = 0;
	race_records_speed[9] = 0;
	race_records_date[9] = 0;
	race_records_modified = TRUE;
}

float(entity to, float sf) race_records_send {
	net_write_byte(MSG_ENTITY, NET_CSQC_RACE_RECORDS);
	float i, t, sp;
	string n;
	for (i = 0; i < 10; i++) {
		n = race_records_name[i];
		t = race_records_time[i];
		sp = race_records_speed[i];
		net_write_coord(MSG_ENTITY, t);
		net_write_short(MSG_ENTITY, sp);
		net_write_string(MSG_ENTITY, n);
	}
	return TRUE;
}

void(string m) race_records_clear {
	entity e;
	float i;
	string id;
	bprint(strcat("Clearing records for ", m, "\n"));
	if (m == mapname) {
		for (i = 0; i < 10; i++) {
			id = race_records_id[i];
			if (id != "") race_records_id_ref_counter_decrease(id);
			race_records_id[i] = "";
			race_records_name[i] = "";
			race_records_time[i] = 0;
			race_records_speed[i] = 0;
			race_records_date[i] = 0;
		}
		race_records_sender.SendFlags = 1;
		race_records_modified = TRUE;
	} else {
		db_put(db_server, strcat(m, race_records_path, "time"), "");
		db_put(db_server, strcat(m, race_records_path, "netname"), "");
		id = db_get(db_server, strcat(m, race_records_path, "id"));
		db_put(db_server, strcat(m, race_records_path, "id"), "");
		if (id != "") race_records_id_ref_counter_decrease(id);
		db_put(db_server, strcat(m, race_records_path, "speed"), "");
		for (i = 1; i < 10; i++) {
			db_put(db_server, strcat(m, race_records_path, ftos(i), "/time"), "");
			db_put(db_server, strcat(m, race_records_path, ftos(i), "/netname"), "");
			id = db_get(db_server, strcat(m, race_records_path, ftos(i), "/id"));
			db_put(db_server, strcat(m, race_records_path, ftos(i), "/id"), "");
			if (id != "") race_records_id_ref_counter_decrease(id);
			db_put(db_server, strcat(m, race_records_path, ftos(i), "/speed"), "");
		}
	}
}

float(string k, string suffix) race_records_check_key {
	float slash = strstrofs(k, "/", 0);
	if (slash <= 0) return FALSE;
	if (str_sub(k, slash, 14) != "/cts100record/")
	if (str_sub(k, slash, 15) != "/race100record/")
		return FALSE;

	if (str_sub(k, strlen(k) - strlen(suffix) - 1, -1) != strcat("/", suffix))
		return FALSE;

	return TRUE;
}

string race_records_link_name_to_id_cb_arg1;
string race_records_link_name_to_id_cb_arg2;
void(string k, string v) race_records_link_name_to_id_cb {
	if (v != race_records_link_name_to_id_cb_arg1) return;
	if not(race_records_check_key(k, "netname")) return;
	float slash = strstrofs(k, "/", 0);
	if (slash < 0) return; //impossible but...
	if (str_sub(k, 0, slash) == mapname) return;
	string k_id = strcat(str_sub(k, 0, strlen(k) - 7), "id");
	if (db_get(db_server, k_id) == "") {
		db_put(db_server, k, "");
		db_put(db_server, k_id, race_records_link_name_to_id_cb_arg2);
		race_records_id_ref_counter_increase(race_records_link_name_to_id_cb_arg2,
				race_records_link_name_to_id_cb_arg1);
		print("Link ", race_records_link_name_to_id_cb_arg1, " on ", k, " to id\n");
	}
}

void(string n, string id) race_records_link_name_to_id {
	race_records_link_name_to_id_cb_arg1 = n;
	race_records_link_name_to_id_cb_arg2 = id;
	db_for_each_key_like(db_server, "/netname", n, race_records_link_name_to_id_cb);
	race_records_link_name_to_id_cb_arg1 = NULL;
	race_records_link_name_to_id_cb_arg2 = NULL;
}

void(string k, string v) race_records_list_ids_cb {
	if (str_sub(k, 0, 9) != "raceid2n/") return;
	string id = str_sub(k, 9, -1);
	if not(client_id_is_valid(id)) return;
	string n = db_get(db_server, k);
	print(id, " - ", n, "\n");
}

void(void) race_records_list_ids {
	race_records_save();
	db_for_each_key_like(db_server, "raceid2n/", "", race_records_list_ids_cb);
}

float(string name, string client_id, float checktime, float _speed, float _date) race_records_put {
	float t, i, j, sp, d;
	string n, id;
	float have_id = FALSE;
	if (client_id != "")
		for (i = 0; i < 10; i++) {
			if (race_records_id[i] == client_id)
				have_id = TRUE;
		}
	for (i = 0; i < 10; i++) {
		t = race_records_time[i];
		if (!t || t > checktime) {
			for (j = i; j < 10; j++) {
				n = race_records_name[j];
				id = race_records_id[j];
				if (have_id) {
					if (id == client_id) {
						race_records_delete(j);
						j--;
					}
				} else {
					if (n != "" && n == name && id == "") {
						race_records_delete(j);
						j--;
						if (cvar("sv_cts_records_link_names_to_ids"))
							race_records_link_name_to_id(name, client_id);
					}
				}
			}
			//clearing last position if it's not empty
			race_records_delete(9);
			for (j = 8; j >= i; j--) {
				n = race_records_name[j];
				id = race_records_id[j];
				t = race_records_time[j];
				sp = race_records_speed[j];
				d = race_records_date[j];
				race_records_name[j + 1] = n;
				race_records_id[j + 1] = id;
				race_records_time[j + 1] = t;
				race_records_speed[j + 1] = sp;
				race_records_date[j + 1] = d;
			}
			race_records_name[i] = str_zone_ifneeded(name);
			race_records_id[i] = str_zone_ifneeded(client_id);
			race_records_time[i] = checktime;
			race_records_speed[i] = _speed;
			if (_date >= 0)
				race_records_date[i] = _date;
			else
				race_records_date[i] = stof(strftime(TRUE, "%y%m%d%H%M"));

			race_records_modified = TRUE;
			return i + 1;
		}
		n = race_records_name[i];
		id = race_records_id[i];
		if (have_id) {
			if (id == client_id) return FALSE;
		} else {
			if (n == name && id == "") return FALSE;
		}
	}
	return FALSE;
}

float race_records_validate_counter;
void(string k, string v) race_records_validate_cb2 {
	if not(race_records_check_key(k, "id")) return;
	race_records_validate_counter++;
}

float race_records_validate_fix;
void(string k, string v) race_records_validate_cb1 {
	if (str_sub(k, 0, 12) != "raceid2n_rc/") return;
	string id = str_sub(k, 12, -1);
	race_records_validate_counter = 0;
	db_for_each_key_like(db_server, "/id", id, race_records_validate_cb2);
	string msg = strcat("Validating reference counter for id: ", id, " - ");
	if (race_records_validate_counter != stof(v)) {
		msg = strcat(msg, "FAILED (", ftos(race_records_validate_counter), "/", v, ")");
		if (race_records_validate_fix) {
			msg = strcat(msg, " - FIXED");
			if (race_records_validate_counter)
				db_put(db_server, strcat("raceid2n_rc/", id), ftos(race_records_validate_counter));
			else {
				db_put(db_server, strcat("raceid2n_rc/", id), "");
				db_put(db_server, strcat("raceid2n/", id), "");
			}
		}
	} else
		msg = strcat(msg, "OK (", ftos(race_records_validate_counter), "/", v, ")");

	print(msg, "\n");
}

void(float fix) race_records_validate {
	race_records_save();
	race_records_validate_fix = fix;
	db_for_each_key_like(db_server, "raceid2n_rc/", "", race_records_validate_cb1);
}

string race_records_merge_ids_cb_source;
string race_records_merge_ids_cb_name;
string race_records_merge_ids_cb_destination;
void(string k, string v) race_records_merge_ids_cb {
	if not(race_records_check_key(k, "id")) return;
	if (v == race_records_merge_ids_cb_source) {
		db_put(db_server, k, race_records_merge_ids_cb_destination);
		race_records_id_ref_counter_decrease(v);
		race_records_id_ref_counter_increase(race_records_merge_ids_cb_destination, race_records_merge_ids_cb_name);
	}
}

void(string id1, string id2) race_records_merge_ids {
	race_records_save();
	race_records_merge_ids_cb_source = id1;
	race_records_merge_ids_cb_destination = id2;
	race_records_merge_ids_cb_name = db_get(db_server, strcat("raceid2n/", id2));
	if (race_records_merge_ids_cb_name == "")
		race_records_merge_ids_cb_name = db_get(db_server, strcat("raceid2n/", id1));

	if (race_records_merge_ids_cb_name == "") {
		print("Both ids has no name\n");
		return;
	}
	db_for_each_key_like(db_server, "/id", id1, race_records_merge_ids_cb);
	race_records_merge_ids_cb_source = NULL;
	race_records_merge_ids_cb_destination = NULL;
	race_records_merge_ids_cb_name = NULL;
	float i;
	for (i = 0; i < 10; i++) {
		if (race_records_id[i] == id1) {
			str_unzone_ifneeded(race_records_id[i]);
			race_records_id[i] = str_zone_ifneeded(id2);
			race_records_sender.SendFlags = 1;
		}
	}
}

float(string cmd, float argc) race_records_cmd {
	if (cmd == "help") {
		print("  clear_records [mapname]\n");
		print("  clear_record <position>\n");
		print("  link_id_to_name <position1> [position2]\n");
		print("  show_id <position1>\n");
		print("  list_ids\n");
		print("  merge_ids <sourceid> <desinationid>\n");
		print("  merge_map_records <mapname>\n");
		print("  validate [fixflag]\n");
	} else if (cmd == "validate") {
		if (argc > 2) {
			print("usage: sv_cmd validate [fixflag]\n");
			print("       fixflag must be 0 or 1\n");
			return TRUE;
		}
		race_records_validate((argc > 1 && stof(argv(1))));
		return TRUE;
	} else if (cmd == "clear_records") {
		string m;
		if (argc > 1)
			m = argv(1);
		else
			m = mapname;

		race_records_clear(m);
		return TRUE;
	} else if (cmd == "clear_record") {
		if (argc != 2) {
			print("usage: sv_cmd clear_record <position>\n");
			print("       position must be from 1 to 10\n");
			return TRUE;
		}
		float i = stof(argv(1)) - 1;
		if (i < 0 || i > 9) {
			print("position must be from 1 to 10\n");
			return TRUE;
		}
		race_records_delete(i);
		race_records_sender.SendFlags = 1;
		return TRUE;
	} else if (cmd == "test_html" && argc == 2) {
		print(race_records_html_escape(argv(1)), "\n");
		return TRUE;
	} else if (cmd == "link_id_to_name") {
		if (argc < 2 || argc > 3) {
			print("usage: sv_cmd link_id_to_name <position1> [position2]\n");
			print("       position1 and position2 must be from 1 to 10 and have different values\n");
			return TRUE;
		}
		if (argc == 2) {
			float p = floor(stof(argv(1))) - 1;
			if (p < 0 || p > 9) {
				print("position1 must be from 1 to 10 and have different values\n");
				return TRUE;
			}
			string id = race_records_id[p];
			string name = race_records_name[p];
			if (id == "") {
				print(strcat("record with position ", ftos(p), " don't have id\n"));
				return TRUE;
			}
			race_records_link_name_to_id(name, id);
			return TRUE;
		}
		float p1 = floor(stof(argv(1))) - 1;
		float p2 = floor(stof(argv(2))) - 1;
		if (p1 < 0 || p1 > 9 || p2 < 0 || p2 > 9 || p1 == p2) {
			print("position1 and position2 must be from 1 to 10 and have different values\n");
			return TRUE;
		}
		string id1 = race_records_id[p1];
		string id2 = race_records_id[p2];
		string name1 = race_records_name[p1];
		string name2 = race_records_name[p2];
		if (id1 != "" && id2 != "") {
			print("both records linked to different ids\n");
			return TRUE;
		}
		if (id1 == "" && id2 == "") {
			print("both records not linked to any id\n");
			return TRUE;
		}
		if (id1 != "" && p1 < p2) {
			race_records_link_name_to_id(name2, id1);
			race_records_delete(p2);
			db_put(db_server, strcat("raceid2n/", id1), name1); // restore correct name after race_records_link_name_to_id()
		}
		if (id2 != "" && p2 < p1) {
			race_records_link_name_to_id(name1, id2);
			race_records_delete(p1);
			db_put(db_server, strcat("raceid2n/", id2), name2); // restore correct name after race_records_link_name_to_id()
		}
		if (id1 != "" && p2 < p1) {
			//swaping names and ids
			string tmp;
			tmp = race_records_id[p1];
			race_records_id[p1] = race_records_id[p2];
			race_records_id[p2] = tmp;
			tmp = race_records_name[p1];
			race_records_name[p1] = race_records_name[p2];
			race_records_name[p2] = tmp;
			race_records_link_name_to_id(name2, id1);
			race_records_delete(p1);
			db_put(db_server, strcat("raceid2n/", id1), name1); // restore correct name after race_records_link_name_to_id()
		}
		if (id2 != "" && p1 < p2) {
			//swaping names and ids
			string tmp;
			tmp = race_records_id[p1];
			race_records_id[p1] = race_records_id[p2];
			race_records_id[p2] = tmp;
			tmp = race_records_name[p1];
			race_records_name[p1] = race_records_name[p2];
			race_records_name[p2] = tmp;
			race_records_link_name_to_id(name1, id2);
			race_records_delete(p2);
			db_put(db_server, strcat("raceid2n/", id2), name2); // restore correct name after race_records_link_name_to_id()
		}
		race_records_sender.SendFlags = 1;
		return TRUE;
	} else if (cmd == "show_id") {
		if (argc != 2) {
			print("usage: sv_cmd show_id <position>\n");
			print("       position must be from 1 to 10\n");
			return TRUE;
		}
		float p = floor(stof(argv(1))) - 1;
		if (p < 0 || p > 9) {
			print("position must be from 1 to 10\n");
			return TRUE;
		}
		print(race_records_id[p], "\n");
		return TRUE;
	} else if (cmd == "list_ids") {
		race_records_list_ids();
		return TRUE;
	} else if (cmd == "merge_ids") {
		if (argc != 3) {
			print("usage: sv_cmd merge_ids <sourceid> <destinationid>\n");
			return TRUE;
		}
		string id1 = argv(1);
		string id2 = argv(2);
		if not(client_id_is_valid(id1)) {
			print("'", id1, "' is not valid client id\n");
			return TRUE;
		}
		if not(client_id_is_valid(id2)) {
			print("'", id2, "' is not valid client id\n");
			return TRUE;
		}
		race_records_merge_ids(id1, id2);
		return TRUE;
	} else if (cmd == "merge_map_records") {
		if (argc != 2) {
			print("usage: sv_cmd merge_map_records <mapname>\n");
			return TRUE;
		}
		float i;
		string m = argv(1);
		string id = db_get(db_server, strcat(m, race_records_path, "id"));
		string n = db_get(db_server, strcat(m, race_records_path, "netname"));
		float t = stof(db_get(db_server, strcat(m, race_records_path, "time")));
		float sp = stof(db_get(db_server, strcat(m, race_records_path, "speed")));
		float d = stof(db_get(db_server, strcat(m, race_records_path, "date")));
		if (t == 0 || (id == "" && n == "")) {
			print(m, " have no records, nothing to merge\n");
			return TRUE;
		}
		if (id != "") n = db_get(db_server, strcat("raceid2n/", id));
		if (race_records_put(n, id, t, sp, d) && id != "")
			race_records_id_ref_counter_increase(id, n);

		print("Record merged: ", TIME_ENCODED_TOSTRING(t), " by ", (id == "" ? n : id), "\n");
		string p;
		for (i = 1; i < 10; i++) {
			p = strcat(m, race_records_path, ftos(i), "/");
			id = db_get(db_server, strcat(p, "id"));
			n = db_get(db_server, strcat(p, "netname"));
			t = stof(db_get(db_server, strcat(p, "time")));
			sp = stof(db_get(db_server, strcat(p, "speed")));
			d = stof(db_get(db_server, strcat(p, "date")));
			if (t == 0 || (id == "" && n == "")) break;
			if (id != "") n = db_get(db_server, strcat("raceid2n/", id));
			if (race_records_put(n, id, t, sp, d) && id != "")
				race_records_id_ref_counter_increase(id, n);

			print("Record merged: ", TIME_ENCODED_TOSTRING(t), " by ", (id == "" ? n : id), "\n");
		}
		race_records_sender.SendFlags = 1;
		return TRUE;
	}
	return FALSE;
}

void(string id, string name) race_records_id_ref_counter_increase {
	float c;
	c = stof(db_get(db_server, strcat("raceid2n_rc/", id)));
	db_put(db_server, strcat("raceid2n_rc/", id), ftos(c + 1));
	db_put(db_server, strcat("raceid2n/", id), name);
}

float(string id) race_records_id_ref_counter_decrease {
	float c;
	c = stof(db_get(db_server, strcat("raceid2n_rc/", id))) - 1;
	if (c <= 0) {
		db_put(db_server, strcat("raceid2n_rc/", id), "");
		db_put(db_server, strcat("raceid2n/", id), "");
	} else
		db_put(db_server, strcat("raceid2n_rc/", id), ftos(c));

	return c;
}
