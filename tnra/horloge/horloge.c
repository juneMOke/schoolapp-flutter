/* Décale l'heure civile d'un programme, sans toucher à ses minuteries.
 * Pour l'app Flutter : libfaketime bloque les minuteries de Dart.
 *   gcc -shared -fPIC -O2 -o horloge.so horloge.c
 *   LD_PRELOAD=.../horloge.so TNRA_DECALAGE_FICHIER=/chemin app
 * Le fichier tient le décalage en secondes (ex. -5616000), relu chaque
 * seconde ; le remplacer d'un coup (mv), jamais le réécrire en place. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <fcntl.h>
#include <stdlib.h>
#include <sys/time.h>
#include <time.h>
#include <unistd.h>
typedef int (*reel_t)(clockid_t, struct timespec *);
static int reel(clockid_t c, struct timespec *t) {
  static reel_t r;
  if (!r) r = (reel_t)dlsym(RTLD_NEXT, "clock_gettime");
  return r(c, t);
}
static long decalage(void) {
  static long valeur;
  static time_t lu = -1;
  struct timespec m;
  reel(CLOCK_MONOTONIC, &m);
  if (m.tv_sec == lu) return valeur;
  lu = m.tv_sec;
  const char *f = getenv("TNRA_DECALAGE_FICHIER");
  int d = f ? open(f, O_RDONLY | O_CLOEXEC) : -1;
  if (d >= 0) {
    char b[32];
    ssize_t n = read(d, b, sizeof b - 1);
    close(d);
    if (n > 0) { b[n] = 0; valeur = atol(b); }
  }
  return valeur;
}
int clock_gettime(clockid_t c, struct timespec *t) {
  int k = reel(c, t);
  if (!k && (c == CLOCK_REALTIME || c == CLOCK_REALTIME_COARSE)) t->tv_sec += decalage();
  return k;
}
int gettimeofday(struct timeval *restrict t, void *restrict z) {
  struct timespec s;
  int k = clock_gettime(CLOCK_REALTIME, &s);
  if (t) { t->tv_sec = s.tv_sec; t->tv_usec = s.tv_nsec / 1000; }
  return k;
}
time_t time(time_t *p) {
  struct timespec s;
  clock_gettime(CLOCK_REALTIME, &s);
  if (p) *p = s.tv_sec;
  return s.tv_sec;
}
