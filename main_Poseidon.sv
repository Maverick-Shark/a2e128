//--------------------------------------------------------------------
// DEFENDER recreated
// by Jesús Arias
//--------------------------------------------------------------------
// This file includes stuff specific for the ICE40HX FPGA familly
// and the SIMRETRO board
// Also, "main" is the top module of the whole design

// Top module. (signals assigned to actual pins in file "pines.pcf")


`define ExternalSD

module poseidon_top (
	input         CLOCK_27,
`ifdef USE_CLOCK_50
	input         CLOCK_50,
`endif

	output        LED,
	output [VGA_BITS-1:0] VGA_R,
	output [VGA_BITS-1:0] VGA_G,
	output [VGA_BITS-1:0] VGA_B,
	output        VGA_HS,
	output        VGA_VS,

`ifdef USE_HDMI
	output        HDMI_RST,
	output  [7:0] HDMI_R,
	output  [7:0] HDMI_G,
	output  [7:0] HDMI_B,
	output        HDMI_HS,
	output        HDMI_VS,
	output        HDMI_PCLK,
	output        HDMI_DE,
	output        HDMI_SDA,
	output        HDMI_SCL,
`endif

	input         SPI_SCK,
	inout         SPI_DO,
	input         SPI_DI,
	input         SPI_SS2,    // data_io
	input         SPI_SS3,    // OSD
	input         CONF_DATA0, // SPI_SS for user_io

`ifdef USE_QSPI
	input         QSCK,
	input         QCSn,
	inout   [3:0] QDAT,
`endif
`ifndef NO_DIRECT_UPLOAD
	input         SPI_SS4,
`endif

	output [12:0] SDRAM_A,
	inout  [15:0] SDRAM_DQ,
	output        SDRAM_DQML,
	output        SDRAM_DQMH,
	output        SDRAM_nWE,
	output        SDRAM_nCAS,
	output        SDRAM_nRAS,
	output        SDRAM_nCS,
	output  [1:0] SDRAM_BA,
	output        SDRAM_CLK,
	output        SDRAM_CKE,

`ifdef DUAL_SDRAM
	output [12:0] SDRAM2_A,
	inout  [15:0] SDRAM2_DQ,
	output        SDRAM2_DQML,
	output        SDRAM2_DQMH,
	output        SDRAM2_nWE,
	output        SDRAM2_nCAS,
	output        SDRAM2_nRAS,
	output        SDRAM2_nCS,
	output  [1:0] SDRAM2_BA,
	output        SDRAM2_CLK,
	output        SDRAM2_CKE,
`endif

	output        AUDIO_L,
	output        AUDIO_R,
`ifdef I2S_AUDIO
	output        I2S_BCK,
	output        I2S_LRCK,
	output        I2S_DATA,
`endif
`ifdef USE_AUDIO_IN
	input         AUDIO_IN,
`endif

`ifdef ExternalSD
	// External SD adapter in Expansion Bus
	output        SD_CS_n,
    output        SD_CLK,
    output        SD_MOSI,
    input         SD_MISO,
`endif    

	input         UART_RX,
	output        UART_TX
);


`ifdef VGA_8BIT
localparam VGA_BITS = 8;
`else
localparam VGA_BITS = 6;
`endif

`ifdef BIG_OSD
localparam bit BIG_OSD = 1;
localparam SEP = "-;";
`else
localparam bit BIG_OSD = 0;
localparam SEP = "";
`endif

`ifdef NO_DIRECT_UPLOAD
localparam bit DIRECT_UPLOAD = 0;
wire SPI_SS4 = 1;
`else
localparam bit DIRECT_UPLOAD = 1;
`endif

`ifdef USE_QSPI
localparam bit QSPI = 1;
assign QDAT = 4'hZ;
`else
localparam bit QSPI = 0;
`endif

`ifdef USE_HDMI
localparam bit HDMI = 1;
assign HDMI_RST = 1'b1;
`else
localparam bit HDMI = 0;
`endif




//endmodule

//module main(
//	input  CLKIN, 		// Input clock from crystal oscillator (16MHz)
//	output HSYN, 		// Horizontal sync. for VGA
//	output VSYN, 		// Vertical sync. for VGA
//	output [3:0]R,		// Red component for VGA DAC
//	output [3:0]G,		// Green component for VGA DAC
//	output [3:0]B,		// Blue component for VGA DAC
//	inout  [15:0]XD,	// external RAM bidirectinal data bus
//	output [15:0]XA,	// external RAM address bus
//	output XWE,			// external RAM Write Enable (active low)
//	output XOE,			// external RAM Output Enable (active low)
//	output XBHE,		// external RAM Byte High Enable (active low)
//	output XBLE,		// external RAM Byte Low Enable (active low)
//	output JY0,		// CLK   for game controller
//	output JY1,		// Latch for game controller
//	output JY4,		// Vcc   for game controller
//	input  JY2,		// Data input from game controller
//   input  JY3,			// Other joystick port inputs
//  input  JY5,
//    input  JY6,

//	output [3:0]PINOUT,	// Includes SCK, MOSI, and /SS (SPI)
	// SPI
//	output SCK,
//	output MOSI,
//	input  MISO,	
//	output FSS,		// Flash SS
//	output SSS,		// SD SS
	
//	output PWM,		// Audio
	
//	output DEB0,
//	output DEB1,
	
//	input RXD,
//	output TXD
//);




`include "build_id.v"



localparam CONF_STR = {
	"APPLE2E;;",
	"S0U,VHDIMG,Mount SD;",
	"O34,Scanlines,Off,25%,50%,75%;",
	"O5,Blend,Off,On;",
	`SEP
	"T0,Reset;",
	"V,v1.00.",`BUILD_DATE
};

wire [63:0] status;
//wire        ioctl_downl;

wire  [1:0] scanlines = status[4:3];
wire        blend = status[5];
//wire        joyswap = status[6];
//wire        userport = status[7];
//wire        pausetzx = status[1];
//wire        invtapein = status[8];

//assign 		LED = ~ioctl_downl & (tzxplayer_pause | tape_motor_led);
//assign 		LED = ~ioctl_downl;
assign 		SDRAM_CKE = 1;


// Clock generation
//wire sdclk, clk_112, clk_28, clk_28n = ~clk_28, clk_14, clk_7, pll_locked;

// User IO
wire  [1:0] buttons;
wire  [1:0] switches;
//wire [15:0] joy0;
//wire [15:0] joy1;
wire        scandoublerD;
wire        ypbpr;
wire        no_csync;
wire [63:0] rtc;
wire [15:0] audio;
wire        key_strobe;
wire        key_pressed;
wire        key_extended;
wire  [7:0] key_code;
wire signed [8:0] mouse_x;
wire signed [8:0] mouse_y;
wire signed [3:0] mouse_z;
wire  [7:0] mouse_flags;
wire        mouse_strobe;

// conections between user_io (implementing the SPI communication 
// to the io controller) and the legacy SD Card wrapper
wire        sd_busy;
wire [31:0] sd_lba;
wire  [1:0] sd_rd;
wire  [1:0] sd_wr;
wire        sd_ack;
wire        sd_conf;
wire        sd_sdhc;
wire  [7:0] sd_dout;
wire        sd_dout_strobe;
wire  [7:0] sd_din;
wire  [8:0] sd_buff_addr;
wire        sd_ack_conf;
wire  [1:0] img_mounted;
wire [63:0] img_size;

`ifdef USE_HDMI
wire        i2c_start;
wire        i2c_read;
wire  [6:0] i2c_addr;
wire  [7:0] i2c_subaddr;
wire  [7:0] i2c_dout;
wire  [7:0] i2c_din;
wire        i2c_ack;
wire        i2c_end;
`endif



//wire clk,pll_lock;
wire clk49, clk98, clk_sys, pll_locked, clk140;


pll	pll (
	.inclk0 ( CLOCK_27 ), 	// In  50Mhz
	.c0 ( clk49 ),				// Out 49Mhz
	.c1 ( clk98 ),
	.locked ( pll_locked )
	);

assign clk_sys = clk49;//clk98;
wire clocksd = clk98;


wire ps2clk;
wire ps2data;

//ck_sys -> PS2DIV
//98 -> 3600
//49 -> 1800

user_io #(.STRLEN(($size(CONF_STR)>>3)), .ROM_DIRECT_UPLOAD(DIRECT_UPLOAD), .FEATURES(32'h0 | (BIG_OSD << 13) | (HDMI << 14)), .PS2DIV(1800)) user_io (
	.clk_sys        ( clk_sys        ),
	.clk_sd         ( clocksd         ),
	.conf_str       ( CONF_STR       ),
	.SPI_CLK        ( SPI_SCK        ),
	.SPI_SS_IO      ( CONF_DATA0     ),
	.SPI_MISO       ( SPI_DO         ),
	.SPI_MOSI       ( SPI_DI         ),
	.buttons        ( buttons        ),
	.switches       ( switches       ),
	.scandoubler_disable(scandoublerD),
	.ypbpr          ( ypbpr          ),
	.no_csync       ( no_csync       ),
	.core_mod       (                ),
	.rtc            ( rtc            ),
	.key_strobe     ( key_strobe     ),
	.key_pressed    ( key_pressed    ),
	.key_extended   ( key_extended   ),
	.key_code       ( key_code       ),
	.ps2_kbd_clk    ( ps2clk         ),
	.ps2_kbd_data   ( ps2data        ),
	//.mouse_x        ( mouse_x        ),
	//.mouse_y        ( mouse_y        ),
	//.mouse_z        ( mouse_z        ),
	//.mouse_flags    ( mouse_flags    ),
	//.mouse_strobe   ( mouse_strobe   ),
	//.joystick_0     ( joy0           ),
	//.joystick_1     ( joy1           ),
	.status         ( status         ),
`ifdef USE_HDMI
	.i2c_start      ( i2c_start      ),
	.i2c_read       ( i2c_read       ),
	.i2c_addr       ( i2c_addr       ),
	.i2c_subaddr    ( i2c_subaddr    ),
	.i2c_dout       ( i2c_dout       ),
	.i2c_din        ( i2c_din        ),
	.i2c_ack        ( i2c_ack        ),
	.i2c_end        ( i2c_end        ),
`endif
   // interface to embedded legacy sd card wrapper
	.sd_lba     	  ( sd_lba         ),
	.sd_rd      	  ( sd_rd          ),
	.sd_wr      	  ( sd_wr          ),
	.sd_ack     	  ( sd_ack         ),
	.sd_conf    	  ( sd_conf        ),
	.sd_sdhc    	  ( sd_sdhc        ),
	.sd_dout    	  ( sd_dout        ),
	.sd_dout_strobe ( sd_dout_strobe ),
	.sd_din     	  ( sd_din         ),
	.sd_buff_addr   ( sd_buff_addr   ),
	.sd_ack_conf    ( sd_ack_conf    ),

	.img_mounted    ( img_mounted    ),
	.img_size       ( img_size       )
	);

// SD Card

wire sd_cs_n_int;
wire sd_sck_int;
wire sd_mosi_int;
wire sd_miso_int;

`ifdef ExternalSD

assign SD_CS_n = sd_cs_n_int;
assign SD_CLK = sd_sck_int;
assign SD_MOSI = sd_mosi_int;
assign sd_miso_int = SD_MISO;

`else
 wire resetSD;

//vSD MIS @49: No carga ni la MBR
//vSD MIXM65 @49+reset: No carga ni la MBR
//vSD MIXM65 @98+reset: No carga ni la MBR
//sd_card sd_card (
////sd_wrap sd_card (	
	// connection to io controller
//	.clk_sys      ( clocksd        ),
////	.clk_spi      ( clocksd        ),
//	.sd_lba       ( sd_lba         ),
//	.sd_rd        ( sd_rd[0]       ),
//	.sd_wr        ( sd_wr[0]       ),
//	.sd_ack       ( sd_ack         ),
//	.sd_ack_conf  ( sd_ack_conf    ),
//	.sd_conf      ( sd_conf        ),
//	.sd_sdhc      ( sd_sdhc        ),
//	.sd_buff_dout ( sd_dout        ),
//	.sd_buff_wr   ( sd_dout_strobe ),
//	.sd_buff_din  ( sd_din         ),
//	.sd_buff_addr ( sd_buff_addr   ),
//	.img_mounted  ( img_mounted[0] ),
//	.img_size     ( img_size       ),
//	.allow_sdhc   ( 1'b1           ),
//	.sd_busy      ( sd_busy        ),

	// connection to local CPU
//	.sd_cs        ( sd_cs_n_int ),
//	.sd_sck_a       ( sd_sck_int  ),
//	.sd_sdi       ( sd_mosi_int),
//	.sd_sdo       ( sd_miso_int )
//	,	.reset(resetSD)
//);



sd_card_MistMister_210407 #(.WIDE(0), .OCTAL(0)) vSd
(
	.clk_sys        (clk_sys),
	.reset          (resetSD),

	.img_mounted    (img_mounted[0]),
	.img_size       (img_size),
	.sd_lba         (sd_lba),
	.sd_rd          (sd_rd[0]),
	.sd_wr          (sd_wr[0]),
	.sd_ack         (sd_ack),
	.sd_buff_addr   (sd_buff_addr),
	.sd_buff_dout   (sd_dout),
	.sd_buff_din    (sd_din),
	.sd_buff_wr     (sd_dout_strobe),

	// SPI interface
	.clk_spi        (clocksd),

    .ss             (sd_cs_n_int),
    .sck            (sd_sck_int),
    .mosi           (sd_mosi_int),
    .miso           (sd_miso_int),
    
    //Mist
    .sd_ack_conf	(sd_ack_conf),
    .sd_conf		(sd_conf),
    .sd_sdhc		(sd_sdhc),
   
	.allow_sdhc     (1'b1   ) 
);

`endif


wire			vsync;
wire			hsync;
wire  [3:0]	vgared;
wire  [3:0]	vgagreen;
wire  [3:0]	vgablue;

// Video out
mist_video #(.COLOR_DEPTH(6), .SD_HCNT_WIDTH(10), .OUT_COLOR_DEPTH(VGA_BITS), .BIG_OSD(BIG_OSD)) mist_video(
	.clk_sys        ( clk_sys           ),
	.SPI_SCK        ( SPI_SCK          ),
	.SPI_SS3        ( SPI_SS3          ),
	.SPI_DI         ( SPI_DI           ),
	.R              ( {vgared, 2'b0}     ),
	.G              ( {vgagreen, 2'b0}     ),
	.B              ( {vgablue, 2'b0}     ),
	.HSync          ( hsync 		     ),
	.VSync          ( vsync     		  ),
	.VGA_R          ( VGA_R            ),
	.VGA_G          ( VGA_G            ),
	.VGA_B          ( VGA_B            ),
	.VGA_VS         ( VGA_VS           ),
	.VGA_HS         ( VGA_HS           ),
	.ce_divider     ( 3'b001             ),
	.rotate         ( 2'b00            ),
	.blend          ( blend            ),
	.scandoubler_disable( scandoublerD ),
	.scanlines      ( scanlines        ),
	.ypbpr          ( ypbpr            ),
	.no_csync       ( no_csync         )
	);




	
	
	
wire [15:0]xdi;	// internal data input bus
wire [15:0]xdo;	// internal data output bus
wire [15:0]XA;	// external RAM address bus
wire XWE;			// external RAM Write Enable (active low)
wire XOE;			// external RAM Output Enable (active low)
wire XBHE,XBLE;


//wire sck,sckin;


// Internal RESET: 31 VSYN (~0.5sec)
wire reset;
reg [4:0]cnt=5'b11111;
assign reset=(cnt!=0);
always @(posedge vsync) cnt<=reset ? cnt-1: cnt;


//wire  [1:0] buttons;

// Reset
//wire        reset;
//reg [27:0] reset_cnt = 28'hfffffff;

//always @(posedge CLOCK_27, negedge pll_locked) begin
//	if (!pll_locked) begin
////		reset <= 1'b1;
//		reset_cnt <= 28'h000ffff;//reset_cnt <= 28'hfffffff;
//	end else begin
//		if (status[0] | buttons[1])
//			reset_cnt <= 28'h000ffff;
//		else if (reset_cnt != 28'b0)
//			reset_cnt <= reset_cnt - 28'b1;
//
////		reset <= (reset_cnt != 28'b0);
//	end
//end
//assign reset= (reset_cnt != 28'b0);


SYSTEM sys1(.txd(UART_TX), .rxd(UART_RX), 
        .clk4x(clk49), .reset(reset),
	    .hsyn(hsync), .vsyn(vsync), .video({vgared, vgagreen, vgablue}), //.video({VGA_R[5:2], VGA_G[5:2],VGA_B[5:2]}),
		.xwe(XWE), .xoe(XOE), .xdo(xdo), .xdi(xdi), .xa(XA), .xbhe(XBHE), .xble(XBLE),
//		.sck(SCK), .miso(MISO), .mosi(MOSI), .ss1(SSBF),// .ss2(SSBSD), 
		.pwmout(PWM), .kclk(ps2clk), .kdat(ps2data),
		.sck2(sd_sck_int), .mosi2(sd_mosi_int), .ssb2(sd_cs_n_int), .miso2(sd_miso_int) //Solo FLoppytron/SD
,.reset_out(resetSD)		//,.debug(JP)
);




Ram	Ram_inst (
	.address ( XA ),
	.byteena ( {~XBHE,~XBLE} ),
	.clock ( clk_sys ), //clk49 ),
	.data ( xdo ),
	.rden ( ~XOE ),
	.wren ( ~XWE ),
	.q ( xdi )
	);



	
endmodule


