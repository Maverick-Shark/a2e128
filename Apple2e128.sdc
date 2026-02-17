# Clock constraints

create_clock -name "CLOCK_27" -period 20.000 [get_ports {CLOCK_27}]
create_clock -name {SPI_SCK}  -period 41.666 -waveform { 20.8 41.666 } [get_ports {SPI_SCK}]

create_generated_clock -name ckdiv2 -divide_by 2 -source \
     [get_pins {sys1|ckdiv[0]|clk}] [get_pins {sys1|ckdiv[0]|q}]

create_generated_clock -name ckdiv4 -divide_by 4 -source \
     [get_pins {sys1|ckdiv[1]|clk}] [get_pins {sys1|ckdiv[1]|q}]

     
# Automatically constrain PLL and other generated clocks
derive_pll_clocks -create_base_clocks

# Automatically calculate clock uncertainty to jitter and other effects.
derive_clock_uncertainty

# Clock groups
set_clock_groups -asynchronous -group [get_clocks {SPI_SCK}] -group [get_clocks pll|altpll_component|auto_generated|pll1|clk[*]]

set_false_path -to {reset_cnt[*]}
set_false_path -from {reset_cnt[*]}

set_multicycle_path -to {VGA_*[*]} -setup 2
set_multicycle_path -to {VGA_*[*]} -hold 1


#set_false_path -to [get_ports {AUDIO_L}]
#set_false_path -to [get_ports {AUDIO_R}]
set_false_path -to [get_ports {LED}]



