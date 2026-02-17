module sd_wrap (
    input         clk_sys,
    input         clk_spi,
    // link to user_io for io controller
    output [31:0] sd_lba, //reg
    output     sd_rd, //reg
    output     sd_wr, //reg
    input         sd_ack,
    input         sd_ack_conf, //(TODO) Required in vSD mist, not in mister version.
    output        sd_conf,  //(TODO)
    output        sd_sdhc, //(TODO) Really not the same

    input         img_mounted,
    input  [63:0] img_size,

    output reg    sd_busy = 0, //(TODO) Not required on user_io
    // data coming in from io controller
    input   [7:0] sd_buff_dout,
    input         sd_buff_wr,

    // data going out to io controller
    output  [7:0] sd_buff_din,

    input   [8:0] sd_buff_addr,

    // configuration input
    // in case of a VHD file, this will determine the SD Card type returned to the SPI master
    // in case of a pass-through, the firmware will display a warning if SDHC is not allowed,
    // but the card inserted is SDHC
    input         allow_sdhc, //(TODO) Really not the same

    input         sd_cs,
    input         sd_sck,
    input         sd_sdi,
    output     sd_sdo, //reg
    
    input         reset
);

//assign sd_sdhc = allow_sdhc;


sd_card_Mister #(.WIDE(0), .OCTAL(0)) vSd
(
	.clk_sys        (clk_sys),
	.reset          (reset),

	.img_mounted    (img_mounted),
	.img_size       (img_size),
	.sd_lba         (sd_lba),
	.sd_rd          (sd_rd),
	.sd_wr          (sd_wr),
	.sd_ack         (sd_ack),
	.sd_buff_addr   (sd_buff_addr),
	.sd_buff_dout   (sd_buff_dout),
	.sd_buff_din    (sd_buff_din),
	.sd_buff_wr     (sd_buff_wr),

//	.sdhc     		(1'b1), //(TODO) Deprecated

	// SPI interface
	.clk_spi        (clk_spi), //(TODO)  By now, perhaps better <> clk_sys

    .ss             (sd_cs),
    .sck            (sd_sck),
    .mosi           (sd_sdi),
    .miso           (sd_sdo),
    
    //Mist
    .sd_ack_conf	(sd_ack_conf),
    .sd_conf		(sd_conf),
    .sd_sdhc		(sd_sdhc),
    
	.allow_sdhc     (allow_sdhc) //(TODO) Really not the same
);

endmodule