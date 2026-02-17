CC = gcc
CFLAGS = -O2 -w

all:	gusdasm gusasm gusemu 


gusemu:	gusemu.c opcodes.h
	$(CC) $(CFLAGS) -o $@ gusemu.c

gusdasm:	gusdasm.c opcodes.h
	$(CC) $(CFLAGS) -o $@ gusdasm.c

gusasm:	gusasm.c opcodes.h
	$(CC) $(CFLAGS) -o $@ gusasm.c
	
clean:
	rm -f *.o *~
	touch *.c

