/*
 * dumpdb.c -- export the NetBSD Adventure database as the reference program itself
 * holds it after init(), for the OS/400 port's data builder.
 *
 * Links with the reference sources (everything except main.c).  Every message is
 * captured by calling the reference's own speak()/pspeak() with blklin off, so the
 * text is exactly what the C program prints (the port adds speak()'s leading blank
 * line itself).  Tables are the post-init() arrays, so the port starts from the
 * same state, vocabulary hash table included.
 *
 * Output, one item per line:
 *   TEXT kind id skip hex     kind L(ong) S(hort) R(andom) M(agic) C(lass) P(object)
 *   TRAV loc conditions tloc tverb
 *   VOC slot value word
 *   ARR name index value
 *   VAR name value
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "hdr.h"
#include "extern.h"

static void
hexout(FILE *t)
{
	int c;

	rewind(t);
	while ((c = getc(t)) != EOF)
		fprintf(stderr, "%02x", c);
}

static FILE *
cap_begin(int *saved)
{
	FILE *t = tmpfile();

	fflush(stdout);
	*saved = dup(1);
	dup2(fileno(t), 1);
	return t;
}

static void
cap_end(FILE *t, int saved)
{
	fflush(stdout);
	dup2(saved, 1);
	close(saved);
	hexout(t);
	fclose(t);
	fputc('\n', stderr);
}

static void
text(char kind, int id, int skip, const struct text *m)
{
	int saved;
	FILE *t;

	fprintf(stderr, "TEXT %c %d %d ", kind, id, skip);
	t = cap_begin(&saved);
	if (kind == 'P')
		pspeak(id, skip);
	else
		speak(m);
	cap_end(t, saved);
}

#define ARR(name, n) do { int i_; for (i_ = 0; i_ < (n); i_++) \
	fprintf(stderr, "ARR %s %d %d\n", #name, i_, name[i_]); } while (0)
#define VAR(name) fprintf(stderr, "VAR %s %d\n", #name, name)

int
main()
{
	int i, j;
	struct travlist *t;

	init();
	blklin = FALSE;
	for (i = 1; i < LOCSIZ; i++) {
		text('L', i, 0, &ltext[i]);
		if (stext[i].seekadr != 0)
			text('S', i, 0, &stext[i]);
	}
	for (i = 1; i < RTXSIZ; i++)
		text('R', i, 0, &rtext[i]);
	for (i = 1; i < MAGSIZ; i++)
		text('M', i, 0, &mtext[i]);
	for (i = 1; i < clsses; i++)
		text('C', i, 0, &ctext[i]);
	for (i = 1; i <= 100; i++)
		if (ptext[i].txtlen != 0)
			for (j = -1; j <= 9; j++)
				text('P', i, j, 0);
	for (i = 1; i < LOCSIZ; i++)
		for (t = travel[i]; t != 0; t = t->next)
			fprintf(stderr, "TRAV %d %d %d %d\n", i, t->conditions, t->tloc, t->tverb);
	for (i = 0; i < HTSIZE; i++)
		if (voc[i].val != 0) {
			char w[MAXSTR], *s = voc[i].atab;
			for (j = 0; (w[j] = s[j] ^ '=') != 0; j++);
			fprintf(stderr, "VOC %d %d %s\n", i, voc[i].val, w);
		}
	for (i = 0; i <= 100; i++)
		fprintf(stderr, "ARR ptxt %d %d\n", i, ptext[i].txtlen != 0);
	for (i = 0; i < LOCSIZ; i++)
		fprintf(stderr, "ARR stxt %d %d\n", i, stext[i].seekadr != 0);
	for (i = 0; i < 20; i++)
		for (j = 0; j < 5; j++)
			fprintf(stderr, "ARR hints %d %d\n", i * 5 + j, hints[i][j]);
	ARR(place, 101); ARR(prop, 101); ARR(fixed, 101); ARR(plac, 101); ARR(fixd, 101);
	ARR(atloc, LOCSIZ); ARR(links, 201); ARR(cond, LOCSIZ); ARR(abb, LOCSIZ);
	ARR(actspk, 35); ARR(cval, CLSMAX); ARR(dloc, 7); ARR(odloc, 7); ARR(dseen, 7);
	ARR(hinted, 20); ARR(hintlc, 20); ARR(setbit, 16);
	VAR(clsses); VAR(hntmax); VAR(maxtrs); VAR(tally); VAR(tally2); VAR(maxdie);
	VAR(chloc); VAR(chloc2); VAR(dflag); VAR(daltlc); VAR(abbnum); VAR(clock1);
	VAR(clock2); VAR(latncy);
	VAR(keys); VAR(lamp); VAR(grate); VAR(cage); VAR(rod); VAR(rod2); VAR(steps);
	VAR(bird); VAR(door); VAR(pillow); VAR(snake); VAR(fissur); VAR(tablet); VAR(clam);
	VAR(oyster); VAR(magzin); VAR(dwarf); VAR(knife); VAR(food); VAR(bottle); VAR(water);
	VAR(oil); VAR(plant); VAR(plant2); VAR(axe); VAR(mirror); VAR(dragon); VAR(chasm);
	VAR(troll); VAR(troll2); VAR(bear); VAR(messag); VAR(vend); VAR(batter); VAR(nugget);
	VAR(coins); VAR(chest); VAR(eggs); VAR(tridnt); VAR(vase); VAR(emrald); VAR(pyram);
	VAR(pearl); VAR(rug); VAR(chain); VAR(back); VAR(look); VAR(cave); VAR(null);
	VAR(entrnc); VAR(dprssn); VAR(enter); VAR(pour); VAR(say); VAR(lock); VAR(throw);
	VAR(find); VAR(invent);
	return 0;
}
