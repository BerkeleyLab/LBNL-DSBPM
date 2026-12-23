//
// Send FA data to neighbours
//
module cellCommAuroraCore #(
    parameter MMCM_MULT            = 28,
    parameter MMCM_DIVIDE          = 1,
    parameter MMCM_CLK_PERIOD      = 20.480,
    parameter MMCM_OUT0_DIVIDE     = 28,
    parameter MMCM_OUT1_DIVIDE     = 14,
    parameter MMCM_OUT2_DIVIDE     = 20,
    parameter MMCM_OUT3_DIVIDE     = 8,
    parameter FPGA_FAMILY          = "ultrascaleplus",
    parameter AURORA_LINK_SPEED    = "8.000",
    parameter CCW_MGT_DEBUG        = "false",
    parameter CCW_CONVERSION_DEBUG = "false",
    parameter CW_MGT_DEBUG         = "false",
    parameter CW_CONVERSION_DEBUG  = "false") (
    input  wire                    sysClk,
    input  wire             [31:0] sysGpioData,

    input  wire                    sysCCWCsrStrobe,
    output wire             [31:0] sysCCWCsr,

    input  wire                    sysCWCsrStrobe,
    output wire             [31:0] sysCWCsr,

    input  wire                    initClk,

    input  wire                    GT_REFCLK,

    output wire                    CCW_TX_N,
    output wire                    CCW_TX_P,
    input  wire                    CCW_RX_N,
    input  wire                    CCW_RX_P,

    output wire                    CW_TX_N,
    output wire                    CW_TX_P,
    input  wire                    CW_RX_N,
    input  wire                    CW_RX_P,

    // CCW AXIS
    output wire                    ccwAxisUserClk,
    output wire                    ccwAxisUserReset,

    output wire                    ccwChannelUp,

    input  wire                    ccwAxisTxTvalid,
    input  wire                    ccwAxisTxTlast,
    input  wire             [31:0] ccwAxisTxTdata,
    output wire                    ccwAxisTxTready,

    output wire                    ccwAxisRxTvalid,
    output wire                    ccwAxisRxTlast,
    output wire             [31:0] ccwAxisRxTdata,
    output wire                    ccwAxisRxCRCvalid,
    output wire                    ccwAxisRxCRCpass,

    output wire                    ccwTxOutClk,
    output wire                    ccwTxOutClkClr,

    // CW AXIS
    output wire                    cwAxisUserClk,
    output wire                    cwAxisUserReset,

    output wire                    cwChannelUp,

    input  wire                    cwAxisTxTvalid,
    input  wire                    cwAxisTxTlast,
    input  wire             [31:0] cwAxisTxTdata,
    output wire                    cwAxisTxTready,

    output wire                    cwAxisRxTvalid,
    output wire                    cwAxisRxTlast,
    output wire             [31:0] cwAxisRxTdata,
    output wire                    cwAxisRxCRCvalid,
    output wire                    cwAxisRxCRCpass,

    output reg              [31:0] ccwCRCfaults = 0,
    output reg              [31:0] cwCRCfaults = 0);

///////////////////////////////////////////////////////////////////////////////
//                                 CCW link                                  //
///////////////////////////////////////////////////////////////////////////////

//
// CCW Aurora block
//

wire ccwAuUserClk;
wire ccwAuUserClk2x;
wire ccwAuSyncClk;
wire ccwAuUserReset;
wire ccwAuUser2xReset;
wire ccwMmcmLocked;

wire ccwMgtHardErr;
wire ccwMgtSoftErr;
wire ccwMgtLaneUp;
wire ccwMgtChannelUp;
wire ccwMgtTxResetDone;
wire ccwMgtRxResetDone;
wire ccwMgtMmcmNotLocked;

wire [7:0] ccwAxisRxTuser;

wire qpllrefclklost;
wire qpllclk;
wire qpllrefclk;
wire qplllock;

auroraLink #(
    .MMCM_MULT(MMCM_MULT),
    .MMCM_DIVIDE(MMCM_DIVIDE),
    .MMCM_CLK_PERIOD(MMCM_CLK_PERIOD),
    .MMCM_OUT0_DIVIDE(MMCM_OUT0_DIVIDE),
    .MMCM_OUT1_DIVIDE(MMCM_OUT1_DIVIDE),
    .MMCM_OUT2_DIVIDE(MMCM_OUT2_DIVIDE),
    .MMCM_OUT3_DIVIDE(MMCM_OUT3_DIVIDE),
    .FPGA_FAMILY(FPGA_FAMILY),
    .MGT_DEBUG(CCW_MGT_DEBUG),
    .AURORA_LINK_SPEED(AURORA_LINK_SPEED),
    .CONVERSION_DEBUG(CCW_CONVERSION_DEBUG),
    .USE_INTERNAL_MMCM("true"),
    .WITH_GT_COMMON("true")
) auroraCellCommCCW (
    .sysClk(sysClk),
    .GPIO_OUT(sysGpioData),
    .mgtCSR(sysCCWCsr),
    .mgtCSRstrobe(sysCCWCsrStrobe),

    .initClk(initClk),

    .refClk(GT_REFCLK),
    .MGT_TX_P(CCW_TX_P),
    .MGT_TX_N(CCW_TX_N),
    .MGT_RX_P(CCW_RX_P),
    .MGT_RX_N(CCW_RX_N),

    // Clocks in case of USE_INTERNAL_MMCM = "true"
    .auUserClkOut(ccwAuUserClk),
    .auUserClk2xOut(ccwAuUserClk2x),
    .auSyncClkOut(ccwAuSyncClk),

    .auUserResetOut(ccwAuUserReset),
    .auUser2xResetOut(ccwAuUser2xReset),
    .mmcmLockedOut(ccwMmcmLocked),

    // Use these if WITH_GT_COMMON == true and AURORA_LINK_SPEED > 6.6
    .qpllrefclklost_out(qpllrefclklost),
    .qpllclk_out(qpllclk),
    .qpllrefclk_out(qpllrefclk),
    .qplllock_out(qplllock),

    .axiRxTdata(ccwAxisRxTdata),
    .axiRxTkeep(),
    .axiRxTuser(ccwAxisRxTuser),
    .axiRxTlast(ccwAxisRxTlast),
    .axiRxTvalid(ccwAxisRxTvalid),

    .axiTxTdata(ccwAxisTxTdata),
    .axiTxTready(ccwAxisTxTready),
    .axiTxTlast(ccwAxisTxTlast),
    .axiTxTvalid(ccwAxisTxTvalid),

    // Status from aurora core
    .mgtHardErr(ccwMgtHardErr),
    .mgtSoftErr(ccwMgtSoftErr),
    .mgtLaneUp(ccwMgtLaneUp),
    .mgtChannelUp(ccwMgtChannelUp),
    .mgtTxResetDone(ccwMgtTxResetDone),
    .mgtRxResetDone(ccwMgtRxResetDone),
    .mgtMmcmNotLocked(ccwMgtMmcmNotLocked),

    .txOutClk(ccwTxOutClk),
    .txOutClkClr(ccwTxOutClkClr)
);

// The out user clocks are actually the 2x version (32-bit interface)
assign ccwAxisUserClk = ccwAuUserClk2x;
assign ccwAxisUserReset = ccwAuUser2xReset;
assign ccwChannelUp = ccwMgtChannelUp;
assign ccwAxisRxCRCpass = ccwAxisRxTuser[0];
assign ccwAxisRxCRCvalid = ccwAxisRxTuser[1];

always @(posedge ccwAxisUserClk) begin
    if (ccwAxisRxCRCvalid && !ccwAxisRxCRCpass) ccwCRCfaults <= ccwCRCfaults + 1;
end

///////////////////////////////////////////////////////////////////////////////
//                                 CW link                                  //
///////////////////////////////////////////////////////////////////////////////

//
// CW Aurora block
//

wire cwAuUserClk = ccwAuUserClk;
wire cwAuUserClk2x = ccwAuUserClk2x;
wire cwAuSyncClk = ccwAuSyncClk;
wire cwMmcmLocked = ccwMmcmLocked;

wire cwAuUserReset;
wire cwAuUser2xReset;

wire cwMgtHardErr;
wire cwMgtSoftErr;
wire cwMgtLaneUp;
wire cwMgtChannelUp;
wire cwMgtTxResetDone;
wire cwMgtRxResetDone;
wire cwMgtMmcmNotLocked;

wire [7:0] cwAxisRxTuser;

auroraLink #(
    .FPGA_FAMILY(FPGA_FAMILY),
    .MGT_DEBUG(CW_MGT_DEBUG),
    .CONVERSION_DEBUG(CW_CONVERSION_DEBUG),
    .AURORA_LINK_SPEED(AURORA_LINK_SPEED),
    .USE_INTERNAL_MMCM("false"),
    .WITH_GT_COMMON("false")
) auroraCellCommCW (
    .sysClk(sysClk),
    .GPIO_OUT(sysGpioData),
    .mgtCSR(sysCWCsr),
    .mgtCSRstrobe(sysCWCsrStrobe),

    .initClk(initClk),

    .refClk(GT_REFCLK),
    .MGT_TX_P(CW_TX_P),
    .MGT_TX_N(CW_TX_N),
    .MGT_RX_P(CW_RX_P),
    .MGT_RX_N(CW_RX_N),

    // Clocks in case of USE_INTERNAL_MMCM = "false"
    .auUserClkIn(cwAuUserClk),
    .auUserClk2xIn(cwAuUserClk2x),
    .auSyncClkIn(cwAuSyncClk),
    .mmcmLockedIn(cwMmcmLocked),

    .auUserResetOut(cwAuUserReset),
    .auUser2xResetOut(cwAuUser2xReset),

    // Use these if WITH_GT_COMMON == true and AURORA_LINK_SPEED > 6.6
    .qpllrefclklost_in(qpllrefclklost),
    .qpllclk_in(qpllclk),
    .qpllrefclk_in(qpllrefclk),
    .qplllock_in(qplllock),

    .axiRxTdata(cwAxisRxTdata),
    .axiRxTkeep(),
    .axiRxTuser(cwAxisRxTuser),
    .axiRxTlast(cwAxisRxTlast),
    .axiRxTvalid(cwAxisRxTvalid),

    .axiTxTdata(cwAxisTxTdata),
    .axiTxTready(cwAxisTxTready),
    .axiTxTlast(cwAxisTxTlast),
    .axiTxTvalid(cwAxisTxTvalid),

    // Status from aurora core
    .mgtHardErr(cwMgtHardErr),
    .mgtSoftErr(cwMgtSoftErr),
    .mgtLaneUp(cwMgtLaneUp),
    .mgtChannelUp(cwMgtChannelUp),
    .mgtTxResetDone(cwMgtTxResetDone),
    .mgtRxResetDone(cwMgtRxResetDone),
    .mgtMmcmNotLocked(cwMgtMmcmNotLocked)
);

assign cwAxisUserClk = cwAuUserClk2x;
assign cwAxisUserReset = cwAuUser2xReset;
assign cwChannelUp = cwMgtChannelUp;
assign cwAxisRxCRCpass = cwAxisRxTuser[0];
assign cwAxisRxCRCvalid = cwAxisRxTuser[1];

always @(posedge cwAxisUserClk) begin
    if (cwAxisRxCRCvalid && !cwAxisRxCRCpass) cwCRCfaults <= cwCRCfaults + 1;
end

endmodule
