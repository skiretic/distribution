// SPDX-License-Identifier: GPL-2.0
/*
 * rp4-keys: read the Retroid Pocket 4 Pro's Vol+/Vol-/Power keys in the
 * initramfs (boot chooser, devices/MT6893/device.init).  Static, no libs.
 *
 *   rp4-keys            print the keys held now (EVIOCGKEY state read on
 *                       every /dev/input/event* that has one of them), e.g.
 *                       "VOLUMEDOWN" or "VOLUMEUP POWER"; empty line = none.
 *                       Exit 0, or 2 if no input device could be read.
 *   rp4-keys --wait N   wait at most N ms (1..60000) for a new press of one
 *                       of the keys and print its name.  Exit 0 = key,
 *                       1 = timeout, 2 = no device / error.  Key repeats
 *                       and releases are ignored.
 *   rp4-keys --list     print each device that has one of the keys (debug).
 *
 * Never blocks forever: poll() runs against a CLOCK_MONOTONIC deadline and
 * alarm() kills the process (SIGALRM, exit 142 in sh) 2 s after the
 * deadline whatever happens.
 */
#include <errno.h>
#include <fcntl.h>
#include <linux/input.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define MAXDEV 32
#define NLONGS(x) (((x) + 8 * sizeof(long) - 1) / (8 * sizeof(long)))
#define TESTBIT(b, a) (((a)[(b) / (8 * sizeof(long))] >> ((b) % (8 * sizeof(long)))) & 1)

static const struct { int code; const char *name; } keys[] = {
	{ KEY_VOLUMEUP, "VOLUMEUP" },
	{ KEY_VOLUMEDOWN, "VOLUMEDOWN" },
	{ KEY_POWER, "POWER" },
};
#define NKEYS (sizeof(keys) / sizeof(keys[0]))

static int fds[MAXDEV];
static char paths[MAXDEV][32];
static int nfd;

static const char *key_name(int code)
{
	for (unsigned i = 0; i < NKEYS; i++)
		if (keys[i].code == code)
			return keys[i].name;
	return NULL;
}

/* open every event device that reports at least one of our keys */
static void open_devices(void)
{
	for (int i = 0; i < 64 && nfd < MAXDEV; i++) {
		unsigned long bits[NLONGS(KEY_CNT)];
		char p[32];
		int fd, has = 0;

		snprintf(p, sizeof(p), "/dev/input/event%d", i);
		fd = open(p, O_RDONLY | O_NONBLOCK | O_CLOEXEC);
		if (fd < 0)
			continue;
		memset(bits, 0, sizeof(bits));
		if (ioctl(fd, EVIOCGBIT(EV_KEY, sizeof(bits)), bits) >= 0)
			for (unsigned k = 0; k < NKEYS; k++)
				has |= TESTBIT(keys[k].code, bits);
		if (!has) {
			close(fd);
			continue;
		}
		fds[nfd] = fd;
		snprintf(paths[nfd], sizeof(paths[nfd]), "%s", p);
		nfd++;
	}
}

static long long now_ms(void)
{
	struct timespec ts;

	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (long long)ts.tv_sec * 1000 + ts.tv_nsec / 1000000;
}

static int do_state(void)
{
	unsigned long st[NLONGS(KEY_CNT)];
	int held[NKEYS] = { 0 }, ok = 0, first = 1;

	for (int d = 0; d < nfd; d++) {
		memset(st, 0, sizeof(st));
		if (ioctl(fds[d], EVIOCGKEY(sizeof(st)), st) < 0)
			continue;
		ok = 1;
		for (unsigned k = 0; k < NKEYS; k++)
			held[k] |= TESTBIT(keys[k].code, st);
	}
	for (unsigned k = 0; k < NKEYS; k++)
		if (held[k]) {
			printf("%s%s", first ? "" : " ", keys[k].name);
			first = 0;
		}
	printf("\n");
	return ok ? 0 : 2;
}

static int do_wait(long ms)
{
	struct pollfd pf[MAXDEV];
	long long end = now_ms() + ms;

	for (int d = 0; d < nfd; d++) {
		pf[d].fd = fds[d];
		pf[d].events = POLLIN;
	}
	for (;;) {
		long long left = end - now_ms();
		int r;

		if (left <= 0)
			return 1;
		r = poll(pf, nfd, (int)left);
		if (r < 0) {
			if (errno == EINTR)
				continue;
			return 2;
		}
		if (r == 0)
			return 1;
		for (int d = 0; d < nfd; d++) {
			struct input_event ev[16];
			ssize_t n;

			if (!(pf[d].revents & POLLIN)) {
				if (pf[d].revents & (POLLERR | POLLHUP | POLLNVAL))
					pf[d].fd = -1;
				continue;
			}
			n = read(fds[d], ev, sizeof(ev));
			for (ssize_t i = 0; i < n / (ssize_t)sizeof(ev[0]); i++) {
				const char *name;

				if (ev[i].type != EV_KEY || ev[i].value != 1)
					continue;
				name = key_name(ev[i].code);
				if (name) {
					printf("%s\n", name);
					return 0;
				}
			}
		}
	}
}

static int do_list(void)
{
	for (int d = 0; d < nfd; d++) {
		unsigned long bits[NLONGS(KEY_CNT)];
		char name[64] = "?";

		ioctl(fds[d], EVIOCGNAME(sizeof(name) - 1), name);
		memset(bits, 0, sizeof(bits));
		ioctl(fds[d], EVIOCGBIT(EV_KEY, sizeof(bits)), bits);
		printf("%s \"%s\":", paths[d], name);
		for (unsigned k = 0; k < NKEYS; k++)
			if (TESTBIT(keys[k].code, bits))
				printf(" %s", keys[k].name);
		printf("\n");
	}
	return nfd ? 0 : 2;
}

int main(int argc, char **argv)
{
	long ms = 0;

	if (argc == 3 && !strcmp(argv[1], "--wait")) {
		char *e;

		ms = strtol(argv[2], &e, 10);
		if (*e || ms < 1 || ms > 60000) {
			fprintf(stderr, "rp4-keys: --wait takes 1..60000 ms\n");
			return 2;
		}
	} else if (argc == 2 && !strcmp(argv[1], "--list")) {
		;
	} else if (argc != 1) {
		fprintf(stderr, "usage: rp4-keys [--wait MS | --list]\n");
		return 2;
	}
	alarm((unsigned)(ms / 1000) + 2);
	open_devices();
	if (!nfd) {
		if (argc == 1)
			printf("\n");
		fprintf(stderr, "rp4-keys: no input device with Vol+/Vol-/Power\n");
		return 2;
	}
	if (argc == 1)
		return do_state();
	if (ms)
		return do_wait(ms);
	return do_list();
}
