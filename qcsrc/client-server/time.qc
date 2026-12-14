string(float tics) time_mmsssss {
	float minutes;
	string s;
	tics = floor(tics + 0.5);
	minutes = floor((tics / TIME_FACTOR) / 60);
	tics -= minutes * 60 * TIME_FACTOR;
	s = ftos(tics * 1000 / TIME_FACTOR + 100000);
	return strcat(ftos(minutes), ":", str_sub(s, 1, 2), ".", str_sub(s, 3, 3));
}
