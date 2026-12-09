`timescale 1ns/1ps
package tmr_pkg_rtl;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd8;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd7
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rtl
import tmr_pkg_rtl::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awready;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= (load_q    & ~be)      | (s_wdata      & be);
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= known ? RESP_OKAY : RESP_SLVERR;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |(irq_stat_q & irq_en_q);
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
package tmr_pkg_rev_1459678;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd8;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd7
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rev_1459678
import tmr_pkg_rev_1459678::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awready;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= s_wdata;
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= known ? RESP_OKAY : RESP_SLVERR;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |(irq_stat_q & irq_en_q);
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
package tmr_pkg_rev_3fa318c;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd12;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd7
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rev_3fa318c
import tmr_pkg_rev_3fa318c::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awready;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= (load_q    & ~be)      | (s_wdata      & be);
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= known ? RESP_OKAY : RESP_SLVERR;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |(irq_stat_q & irq_en_q);
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
package tmr_pkg_rev_62c7078;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd8;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd3
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rev_62c7078
import tmr_pkg_rev_62c7078::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awready;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= (load_q    & ~be)      | (s_wdata      & be);
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= known ? RESP_OKAY : RESP_SLVERR;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |(irq_stat_q & irq_en_q);
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
package tmr_pkg_rev_7b9d8c5;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd8;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd7
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rev_7b9d8c5
import tmr_pkg_rev_7b9d8c5::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awvalid & s_wvalid & ~s_bvalid;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= (load_q    & ~be)      | (s_wdata      & be);
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= known ? RESP_OKAY : RESP_SLVERR;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |(irq_stat_q & irq_en_q);
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
package tmr_pkg_rev_7d205c8;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd8;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd7
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rev_7d205c8
import tmr_pkg_rev_7d205c8::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awready;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= (load_q    & ~be)      | (s_wdata      & be);
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= known ? RESP_OKAY : RESP_SLVERR;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |irq_stat_q;
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
package tmr_pkg_rev_b6ed755;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd8;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd7
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rev_b6ed755
import tmr_pkg_rev_b6ed755::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awready;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= (load_q    & ~be)      | (s_wdata      & be);
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= RESP_OKAY;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |(irq_stat_q & irq_en_q);
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
package tmr_pkg_rev_c68f228;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd8;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd7
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rev_c68f228
import tmr_pkg_rev_c68f228::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awready;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= (load_q    & ~be)      | (s_wdata      & be);
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && !s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= known ? RESP_OKAY : RESP_SLVERR;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |(irq_stat_q & irq_en_q);
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
package tmr_pkg_rev_fc8426c;
localparam logic [7:0] OFF_CTRL     = 8'h00;
localparam logic [7:0] OFF_LOAD     = 8'h04;
localparam logic [7:0] OFF_COUNT    = OFF_LOAD + 8'd4;
localparam logic [7:0] OFF_PRESCALE = 8'h0C;
localparam logic [7:0] OFF_STATUS   = 8'h10;
localparam logic [7:0] OFF_IRQ_EN   = 8'h14;
localparam logic [7:0] OFF_IRQ_STAT = 8'h18;
localparam logic [7:0] OFF_SCRATCH  = 8'h1C;
localparam logic [7:0] OFF_ID       = OFF_SCRATCH + 8'd4;
localparam logic [7:0] OFF_VERSION  = OFF_SCRATCH + 8'd8;
localparam int unsigned VER_MAJOR = 1;
localparam int unsigned VER_MINOR = 2;
typedef enum logic [1:0] {RESP_OKAY = 2'b00, RESP_EXOKAY = 2'b01, RESP_SLVERR = 2'b10, RESP_DECERR = 2'b11} axi_resp_e;
endpackage
`timescale 1ns/1ps
`ifndef TMR_DEFINES_SVH
`define TMR_DEFINES_SVH
`define TMR_LOAD_RST      32'h0000_FFFF
`define TMR_PRESCALE_RST  8'd7
`define TMR_ID_VALUE      32'h544D_5201
`endif
module tmr_lite_rev_fc8426c
import tmr_pkg_rev_fc8426c::*;
(
input  logic        clk,
input  logic        rst_n,
input  logic [7:0]  s_awaddr,
input  logic        s_awvalid,
output logic        s_awready,
input  logic [31:0] s_wdata,
input  logic [3:0]  s_wstrb,
input  logic        s_wvalid,
output logic        s_wready,
output logic [1:0]  s_bresp,
output logic        s_bvalid,
input  logic        s_bready,
input  logic [7:0]  s_araddr,
input  logic        s_arvalid,
output logic        s_arready,
output logic [31:0] s_rdata,
output logic [1:0]  s_rresp,
output logic        s_rvalid,
input  logic        s_rready,
output logic [31:0] reg_ctrl,
output logic [31:0] reg_load,
input  logic [31:0] hw_count,
input  logic        hw_count_we,
output logic [31:0] reg_prescale,
input  logic [31:0] hw_status,
input  logic        hw_status_we,
output logic [31:0] reg_irq_en,
input  logic [31:0] hw_set_irq_stat,
output logic [31:0] reg_scratch,
output logic        irq
);
logic [2:0]  ctrl_q;
logic [31:0] load_q, count_q, scratch_q;
logic [7:0]  div_q;
logic [1:0]  status_q, irq_en_q, irq_stat_q;
logic        we;
logic [31:0] be;
logic        known;
assign s_awready = s_awvalid & s_wvalid & ~s_bvalid;
assign s_wready  = s_awready;
assign we        = s_awvalid & s_wvalid & s_awready;
always_comb begin
for (int b = 0; b < 4; b++)
be[8*b +: 8] = {8{s_wstrb[b]}};
end
always_comb begin
unique case (s_awaddr)
OFF_CTRL, OFF_LOAD, OFF_COUNT, OFF_PRESCALE, OFF_STATUS,
OFF_IRQ_EN, OFF_IRQ_STAT, OFF_SCRATCH, OFF_ID, OFF_VERSION: known = 1'b1;
default: known = 1'b0;
endcase
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
ctrl_q    <= '0;
load_q    <= `TMR_LOAD_RST;
div_q     <= `TMR_PRESCALE_RST;
irq_en_q  <= '0;
scratch_q <= '0;
end else if (we) begin
case (s_awaddr)
OFF_CTRL     : ctrl_q    <= (ctrl_q    & ~be[2:0]) | (s_wdata[2:0] & be[2:0]);
OFF_LOAD     : load_q    <= (load_q    & ~be)      | (s_wdata      & be);
OFF_PRESCALE : div_q     <= (div_q     & ~be[7:0]) | (s_wdata[7:0] & be[7:0]);
OFF_IRQ_EN   : irq_en_q  <= (irq_en_q  & ~be[1:0]) | (s_wdata[1:0] & be[1:0]);
OFF_SCRATCH  : scratch_q <= (scratch_q & ~be)      | (s_wdata      & be);
default      : ;
endcase
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)           count_q <= '0;
else if (hw_count_we) count_q <= hw_count;
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)            status_q <= 2'b01;
else if (hw_status_we) status_q <= hw_status[1:0];
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n)
irq_stat_q <= '0;
else begin
for (int i = 0; i < 2; i++) begin
if (hw_set_irq_stat[i])
irq_stat_q[i] <= 1'b1;
else if (we && s_awaddr == OFF_IRQ_STAT && s_wstrb[0] && s_wdata[i])
irq_stat_q[i] <= 1'b0;
end
end
end
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_bvalid <= 1'b0;
s_bresp  <= RESP_OKAY;
end else if (we) begin
s_bvalid <= 1'b1;
s_bresp  <= known ? RESP_OKAY : RESP_SLVERR;
end else if (s_bready) begin
s_bvalid <= 1'b0;
end
end
assign s_arready = ~s_rvalid;
always_ff @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
s_rvalid <= 1'b0;
s_rdata  <= '0;
s_rresp  <= RESP_OKAY;
end else if (s_arvalid && s_arready) begin
s_rvalid <= 1'b1;
s_rresp  <= RESP_OKAY;
s_rdata  <= '0;
unique case (s_araddr)
OFF_CTRL     : s_rdata[2:0] <= ctrl_q;
OFF_LOAD     : s_rdata      <= load_q;
OFF_COUNT    : s_rdata      <= count_q;
OFF_PRESCALE : s_rdata[7:0] <= div_q;
OFF_STATUS   : s_rdata[1:0] <= status_q;
OFF_IRQ_EN   : s_rdata[1:0] <= irq_en_q;
OFF_IRQ_STAT : s_rdata[1:0] <= irq_stat_q;
OFF_SCRATCH  : s_rdata      <= scratch_q;
OFF_ID       : s_rdata      <= `TMR_ID_VALUE;
OFF_VERSION  : s_rdata      <= {VER_MAJOR[15:0], VER_MINOR[15:0]};
default      : s_rresp      <= RESP_SLVERR;
endcase
end else if (s_rready) begin
s_rvalid <= 1'b0;
end
end
assign reg_ctrl     = {29'd0, ctrl_q};
assign reg_load     = load_q;
assign reg_prescale = {24'd0, div_q};
assign reg_irq_en   = {30'd0, irq_en_q};
assign reg_scratch  = scratch_q;
assign irq          = |(irq_stat_q & irq_en_q);
endmodule
`undef TMR_DEFINES_SVH
`undef TMR_LOAD_RST
`undef TMR_PRESCALE_RST
`undef TMR_ID_VALUE
