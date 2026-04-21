.POSIX:

include config.mk

BUILD_DIR = build
BIN = $(BUILD_DIR)/st

SRC = st.c x.c boxdraw.c hb.c
OBJ = $(patsubst %.c, $(BUILD_DIR)/%.o, $(SRC))

all: options $(BIN)

options:
	@echo st build options:
	@echo "CFLAGS  = $(STCFLAGS)"
	@echo "LDFLAGS = $(STLDFLAGS)"
	@echo "CC      = $(CC)"

# ---- compile objects into build/ ----
$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(BUILD_DIR)
	$(CC) $(STCFLAGS) -c $< -o $@

# ---- dependencies ----
$(BUILD_DIR)/st.o: config.h st.h win.h
$(BUILD_DIR)/x.o: arg.h config.h st.h win.h hb.h
$(BUILD_DIR)/hb.o: st.h
$(BUILD_DIR)/boxdraw.o: config.h st.h boxdraw_data.h

$(OBJ): config.h config.mk

$(BIN): $(OBJ)
	@mkdir -p $(BUILD_DIR)
	$(CC) -o $@ $^ $(STLDFLAGS)

clean:
	rm -rf $(BUILD_DIR) st-$(VERSION).tar.gz *.rej *.orig

dist: clean
	mkdir -p st-$(VERSION)
		config.h st.info st.1 arg.h st.h win.h $(SRC)\
		st-$(VERSION)
	tar -cf - st-$(VERSION) | gzip > st-$(VERSION).tar.gz
	rm -rf st-$(VERSION)

install: $(BIN)
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	cp -f $(BIN) $(DESTDIR)$(PREFIX)/bin/st
	cp -f st-copyout $(DESTDIR)$(PREFIX)/bin
	cp -f st-urlhandler $(DESTDIR)$(PREFIX)/bin
	chmod 755 $(DESTDIR)$(PREFIX)/bin/st
	chmod 755 $(DESTDIR)$(PREFIX)/bin/st-copyout
	chmod 755 $(DESTDIR)$(PREFIX)/bin/st-urlhandler
	mkdir -p $(DESTDIR)$(MANPREFIX)/man1
	sed "s/VERSION/$(VERSION)/g" < st.1 > $(DESTDIR)$(MANPREFIX)/man1/st.1
	chmod 644 $(DESTDIR)$(MANPREFIX)/man1/st.1
	tic -sx st.info
	@echo Please see the README file regarding the terminfo entry of st.

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/st
	rm -f $(DESTDIR)$(PREFIX)/bin/st-copyout
	rm -f $(DESTDIR)$(PREFIX)/bin/st-urlhandler
	rm -f $(DESTDIR)$(MANPREFIX)/man1/st.1

.PHONY: all options clean dist install uninstall