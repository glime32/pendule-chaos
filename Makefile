CC ?= cc
CFLAGS ?= -O3 -march=native -Wall -Wextra -std=c11
PREFIX ?= /usr/local

pendule: pendule.c
	$(CC) $(CFLAGS) $(CPPFLAGS) $(LDFLAGS) -o $@ $< -lm -lpthread

install: pendule
	install -Dm755 pendule $(DESTDIR)$(PREFIX)/bin/pendule

check: pendule
	./pendule --verifier 2 1

clean:
	rm -f pendule

.PHONY: install check clean
