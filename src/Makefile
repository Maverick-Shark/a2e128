#----------------------------------------
#-- Establecer nombre del componente
#----------------------------------------
DEPSIM = system.v cpu6502.v video.v keyboard.v wozmachine.v floppygus6150.v sound.v
DEPSINT= system.v cpu6502.v video.v keyboard.v wozmachine.v floppygus6150.v sound.v pll.v 

#-------------------------------------------------------
#-- Objetivo por defecto: hacer simulacion y sintesis
#-------------------------------------------------------
all: sim
	
#----------------------------------------------
#-- make sim
#----------------------------------------------
#-- Objetivo para hacer la simulacion del
#-- banco de pruebas
#----------------------------------------------
sim: tb.vcd 
	#-- Ver visualmente la simulacion con gtkwave
	gtkwave tb.vcd tb.gtkw &


burnrom:	../cpc/roms/OS_464.ROM ../cpc/roms/BASIC_1.0.ROM ../zx/zxrom.bin roms.bin
	cat ../zx/zxrom.bin ../cpc/roms/OS_464.ROM ../cpc/roms/BASIC_1.0.ROM roms.bin >_tmp_.bin
	../../lpc11loader/iceload -a 8128k -p _tmp_.bin
	rm _tmp_.bin
	
#-----------------------------------------------
#-  make sint
#-----------------------------------------------
#-  Objetivo para realizar la sintetis completa
#- y dejar el diseno listo para su grabacion en
#- la FPGA
#-----------------------------------------------

sint: main.bin
	../../lpc11loader/iceload -e 1 -c $<

burn: main.bin
	../../lpc11loader/iceload -p $<

term:
	../../lpc11loader/iceload -e 1 -t

#-------------------------------------------------------
#-- Fuentes de la ROM
#-------------------------------------------------------	
romGUS.hex:	romGUS6150.asm Makefile plainhex
	util6/gus6asm -l romGUS.lst -o _tmp_.hex $<
	./plainhex _tmp_.hex $@

iqcolor.hex:	mkcolor
	./mkcolor
	
mkcolor:	mkcolor.c
	gcc -w -O2 -o $@ $<

plainhex:	plainhex.c
	gcc -w -O2 -o $@ $<

	
#-------------------------------
#-- Compilacion y simulacion
#-------------------------------
tb.vcd: tb.v $(DEPSIM) iqcolor.hex romGUS.hex
	
	#-- Compilar
	iverilog tb.v system.v -o tb.out -DSIMULATION -DSIM -DGUS16
	
	#-- Simular
	./tb.out
	

#------------------------------
#-- Sintesis completa
#------------------------------
rand.hex:	Makefile
	icebram -g 16 4096 > rand.hex
	

main.bin: main.asc romGUS.hex rand.hex Makefile
	icebram rand.hex romGUS.hex < main.asc > final.asc
	icepack final.asc main.bin


main.json:	main.v system.v $(DEPSINT) rand.hex iqcolor.hex Makefile
	#-- Sintesis 
	yosys -p "synth_ice40 -relut" -o main.json main.v system.v pll.v -DGUS16 >sint.log

main.asc: pines.pcf main.json Makefile
	#-- Place & route
	nextpnr-ice40 --hx4k --pcf pines.pcf --json main.json --asc main.asc --package tq144 2>pnr.log

#-- Limpiar todo
clean:
	rm -f rand.hex *.bin *.asc *.txt *.blif *.out *.vcd *.json *.log *.o65 *~
	
#system.v cpu6502.v video.v keyboard.v wozmachine.v pll.v
#empaquetar 
pack:
	tar czvf - -h --directory=.. a2e128/system.v a2e128/cpu6502.v a2e128/video.v \
		a2e128/keyboard.v a2e128/wozmachine.v a2e128/pll.v  \
	 	a2e128/pines.pcf a2e128/character.hex a2e128/FlashROM.hex a2e128/prom6.hex a2e128/boot.hex \
	 	a2e128/main.v a2e128/tb.v a2e128/tb.gtkw a2e128/tovhex.c a2e128/keyrom.c a2e128/Makefile \
	 	a2e128/iqcolor.hex a2e128/mkcolor.c a2e128/sound.v \
	 	a2e128/floppyton.v a2e128/romFLOPPY.asm a2e128/romFLOPPY.hex \
	 	a2e128/floppygus5.v a2e128/cpuV5.v a2e128/romGUS5.asm a2e128/util \
	 	a2e128/floppygus6.v a2e128/cpuV6.v a2e128/romGUS6.asm a2e128/util6 \
	 	a2e128/floppygus6150.v a2e128/romGUS6150.asm a2e128/font150.hex \
	 	a2e128/plainhex.c a2e128/Makefile.Z80 \
	 	a2e128/tv80_alu.v a2e128/tv80_core.v a2e128/tv80_mcode.v a2e128/tv80_reg.v a2e128/tv80s.v \
		a2e128/disktools/rawdsk.c  a2e128/disktools/woz2raw.c a2e128/disktools/chkraw.c \
		>a2e128.tgz

.PHONY: all clean


