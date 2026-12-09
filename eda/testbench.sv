`timescale 1ns/1ps
interface tmr_if;
  logic clk, rst_n, s_awvalid,s_awready,s_wvalid,s_wready,s_bvalid,s_bready;
  logic s_arvalid,s_arready,s_rvalid,s_rready,hw_count_we,hw_status_we,irq;
  logic [7:0] s_awaddr,s_araddr;
  logic [3:0] s_wstrb;
  logic [1:0] s_bresp,s_rresp;
  logic [31:0] s_wdata,s_rdata,hw_count,hw_status,hw_set_irq_stat;
  logic [31:0] reg_ctrl,reg_load,reg_prescale,reg_irq_en,reg_scratch;
endinterface

module bench #(parameter INDEX=0);
  tmr_if b();
  generate
if (INDEX==0) begin : u_rtl
  tmr_lite_rtl dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
if (INDEX==1) begin : u_rev_1459678
  tmr_lite_rev_1459678 dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
if (INDEX==2) begin : u_rev_3fa318c
  tmr_lite_rev_3fa318c dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
if (INDEX==3) begin : u_rev_62c7078
  tmr_lite_rev_62c7078 dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
if (INDEX==4) begin : u_rev_7b9d8c5
  tmr_lite_rev_7b9d8c5 dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
if (INDEX==5) begin : u_rev_7d205c8
  tmr_lite_rev_7d205c8 dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
if (INDEX==6) begin : u_rev_b6ed755
  tmr_lite_rev_b6ed755 dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
if (INDEX==7) begin : u_rev_c68f228
  tmr_lite_rev_c68f228 dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
if (INDEX==8) begin : u_rev_fc8426c
  tmr_lite_rev_fc8426c dut(
    .clk(b.clk),
    .rst_n(b.rst_n),
    .s_awaddr(b.s_awaddr),
    .s_awvalid(b.s_awvalid),
    .s_awready(b.s_awready),
    .s_wdata(b.s_wdata),
    .s_wstrb(b.s_wstrb),
    .s_wvalid(b.s_wvalid),
    .s_wready(b.s_wready),
    .s_bresp(b.s_bresp),
    .s_bvalid(b.s_bvalid),
    .s_bready(b.s_bready),
    .s_araddr(b.s_araddr),
    .s_arvalid(b.s_arvalid),
    .s_arready(b.s_arready),
    .s_rdata(b.s_rdata),
    .s_rresp(b.s_rresp),
    .s_rvalid(b.s_rvalid),
    .s_rready(b.s_rready),
    .reg_ctrl(b.reg_ctrl),
    .reg_load(b.reg_load),
    .hw_count(b.hw_count),
    .hw_count_we(b.hw_count_we),
    .reg_prescale(b.reg_prescale),
    .hw_status(b.hw_status),
    .hw_status_we(b.hw_status_we),
    .reg_irq_en(b.reg_irq_en),
    .hw_set_irq_stat(b.hw_set_irq_stat),
    .reg_scratch(b.reg_scratch),
    .irq(b.irq)
  );
end
  endgenerate
  bit done=0;
  int errors=0, checks=0;
  initial b.clk=0;
  always #5 b.clk=~b.clk;
  initial #50000 $fatal(1,"Timeout");

  task automatic check(input string label,input logic [31:0] got,exp);
    checks++;
    if(1==0 && got===exp) $display("PASS %0d %s",checks,label);
    if(got!==exp) begin
      errors++;
      $display("FAIL %m %s t=%0d ns got=%08h expected=%08h",label,$time,got,exp);
    end
  endtask
  // Start on falling edges. Sample after the intervening rising edge.
  task automatic wr(input string tag,input logic [7:0] addr,input logic [31:0] data,
                    input logic [3:0] strb,input logic [1:0] resp);
    b.s_awaddr=addr; b.s_wdata=data; b.s_wstrb=strb;
    b.s_awvalid=1; b.s_wvalid=1;
    #1; check({tag," AW/W ready"},{30'b0,b.s_awready,b.s_wready},3);
    @(negedge b.clk);
    b.s_awvalid=0; b.s_wvalid=0; b.hw_set_irq_stat=0;
    check({tag," B"},{29'b0,b.s_bvalid,b.s_bresp},{29'b0,1'b1,resp});
    @(negedge b.clk);
  endtask
  task automatic rd(input string tag,input logic [7:0] addr,input logic [31:0] exp,input logic [1:0] resp);
    b.s_araddr=addr; b.s_arvalid=1;
    #1; check({tag," AR ready"},{31'b0,b.s_arready},1);
    @(negedge b.clk); b.s_arvalid=0;
    check({tag," R"},{29'b0,b.s_rvalid,b.s_rresp},{29'b0,1'b1,resp});
    check(tag,b.s_rdata,exp);
    if(INDEX==0 && ($time<300 || tag=="LOAD partial" || tag=="W1C IRQ_STAT"))
      $display("READ %s t=%0d ns addr=%02h data=%08h resp=%b",tag,$time,addr,b.s_rdata,b.s_rresp);
    @(negedge b.clk);
  endtask
  task automatic pulse_irq(input logic [31:0] bits);
    b.hw_set_irq_stat=bits; @(negedge b.clk); b.hw_set_irq_stat=0;
  endtask
  initial begin
`ifdef WAVES
    $dumpfile("dump.vcd"); $dumpvars(0,tb);
`endif
    b.rst_n=0; b.s_awvalid=0; b.s_wvalid=0; b.s_arvalid=0;
    b.s_awaddr=0; b.s_araddr=0; b.s_wdata=0; b.s_wstrb=0;
    b.s_bready=1; b.s_rready=1; b.hw_count=0; b.hw_status=0;
    b.hw_count_we=0; b.hw_status_we=0; b.hw_set_irq_stat=0;
    repeat(2) @(negedge b.clk); b.rst_n=1;
`ifndef ONLY_A
    rd("RESET CTRL",0,32'h00000000,0);
rd("RESET LOAD",4,32'h0000ffff,0);
rd("RESET COUNT",8,32'h00000000,0);
rd("RESET PRESCALE",12,32'h00000007,0);
rd("RESET STATUS",16,32'h00000001,0);
rd("RESET IRQ_EN",20,32'h00000000,0);
rd("RESET IRQ_STAT",24,32'h00000000,0);
rd("RESET SCRATCH",28,32'h00000000,0);
rd("RESET ID",32,32'h544d5201,0);
rd("RESET VERSION",36,32'h00010002,0);
wr("CTRL",0,32'h00000001,15,0); rd("WALK CTRL",0,32'h00000001,0);
wr("CTRL",0,32'h00000002,15,0); rd("WALK CTRL",0,32'h00000002,0);
wr("CTRL",0,32'h00000004,15,0); rd("WALK CTRL",0,32'h00000004,0);
wr("CTRL",0,0,15,0); rd("ZERO CTRL",0,0,0);
wr("LOAD",4,32'h00000001,15,0); rd("WALK LOAD",4,32'h00000001,0);
wr("LOAD",4,32'h00000002,15,0); rd("WALK LOAD",4,32'h00000002,0);
wr("LOAD",4,32'h00000004,15,0); rd("WALK LOAD",4,32'h00000004,0);
wr("LOAD",4,32'h00000008,15,0); rd("WALK LOAD",4,32'h00000008,0);
wr("LOAD",4,32'h00000010,15,0); rd("WALK LOAD",4,32'h00000010,0);
wr("LOAD",4,32'h00000020,15,0); rd("WALK LOAD",4,32'h00000020,0);
wr("LOAD",4,32'h00000040,15,0); rd("WALK LOAD",4,32'h00000040,0);
wr("LOAD",4,32'h00000080,15,0); rd("WALK LOAD",4,32'h00000080,0);
wr("LOAD",4,32'h00000100,15,0); rd("WALK LOAD",4,32'h00000100,0);
wr("LOAD",4,32'h00000200,15,0); rd("WALK LOAD",4,32'h00000200,0);
wr("LOAD",4,32'h00000400,15,0); rd("WALK LOAD",4,32'h00000400,0);
wr("LOAD",4,32'h00000800,15,0); rd("WALK LOAD",4,32'h00000800,0);
wr("LOAD",4,32'h00001000,15,0); rd("WALK LOAD",4,32'h00001000,0);
wr("LOAD",4,32'h00002000,15,0); rd("WALK LOAD",4,32'h00002000,0);
wr("LOAD",4,32'h00004000,15,0); rd("WALK LOAD",4,32'h00004000,0);
wr("LOAD",4,32'h00008000,15,0); rd("WALK LOAD",4,32'h00008000,0);
wr("LOAD",4,32'h00010000,15,0); rd("WALK LOAD",4,32'h00010000,0);
wr("LOAD",4,32'h00020000,15,0); rd("WALK LOAD",4,32'h00020000,0);
wr("LOAD",4,32'h00040000,15,0); rd("WALK LOAD",4,32'h00040000,0);
wr("LOAD",4,32'h00080000,15,0); rd("WALK LOAD",4,32'h00080000,0);
wr("LOAD",4,32'h00100000,15,0); rd("WALK LOAD",4,32'h00100000,0);
wr("LOAD",4,32'h00200000,15,0); rd("WALK LOAD",4,32'h00200000,0);
wr("LOAD",4,32'h00400000,15,0); rd("WALK LOAD",4,32'h00400000,0);
wr("LOAD",4,32'h00800000,15,0); rd("WALK LOAD",4,32'h00800000,0);
wr("LOAD",4,32'h01000000,15,0); rd("WALK LOAD",4,32'h01000000,0);
wr("LOAD",4,32'h02000000,15,0); rd("WALK LOAD",4,32'h02000000,0);
wr("LOAD",4,32'h04000000,15,0); rd("WALK LOAD",4,32'h04000000,0);
wr("LOAD",4,32'h08000000,15,0); rd("WALK LOAD",4,32'h08000000,0);
wr("LOAD",4,32'h10000000,15,0); rd("WALK LOAD",4,32'h10000000,0);
wr("LOAD",4,32'h20000000,15,0); rd("WALK LOAD",4,32'h20000000,0);
wr("LOAD",4,32'h40000000,15,0); rd("WALK LOAD",4,32'h40000000,0);
wr("LOAD",4,32'h80000000,15,0); rd("WALK LOAD",4,32'h80000000,0);
wr("LOAD",4,0,15,0); rd("ZERO LOAD",4,0,0);
wr("COUNT",8,32'hffffffff,15,0); rd("RO COUNT",8,32'h00000000,0);
wr("PRESCALE",12,32'h00000001,15,0); rd("WALK PRESCALE",12,32'h00000001,0);
wr("PRESCALE",12,32'h00000002,15,0); rd("WALK PRESCALE",12,32'h00000002,0);
wr("PRESCALE",12,32'h00000004,15,0); rd("WALK PRESCALE",12,32'h00000004,0);
wr("PRESCALE",12,32'h00000008,15,0); rd("WALK PRESCALE",12,32'h00000008,0);
wr("PRESCALE",12,32'h00000010,15,0); rd("WALK PRESCALE",12,32'h00000010,0);
wr("PRESCALE",12,32'h00000020,15,0); rd("WALK PRESCALE",12,32'h00000020,0);
wr("PRESCALE",12,32'h00000040,15,0); rd("WALK PRESCALE",12,32'h00000040,0);
wr("PRESCALE",12,32'h00000080,15,0); rd("WALK PRESCALE",12,32'h00000080,0);
wr("PRESCALE",12,0,15,0); rd("ZERO PRESCALE",12,0,0);
wr("STATUS",16,32'hfffffffe,15,0); rd("RO STATUS",16,32'h00000001,0);
wr("IRQ_EN",20,32'h00000001,15,0); rd("WALK IRQ_EN",20,32'h00000001,0);
wr("IRQ_EN",20,32'h00000002,15,0); rd("WALK IRQ_EN",20,32'h00000002,0);
wr("IRQ_EN",20,0,15,0); rd("ZERO IRQ_EN",20,0,0);
pulse_irq(3);
wr("IRQ_STAT",24,1,15,0); rd("W1C IRQ_STAT",24,2,0);
wr("IRQ_STAT",24,2,15,0); rd("CLEAR IRQ_STAT",24,0,0);
wr("SCRATCH",28,32'h00000001,15,0); rd("WALK SCRATCH",28,32'h00000001,0);
wr("SCRATCH",28,32'h00000002,15,0); rd("WALK SCRATCH",28,32'h00000002,0);
wr("SCRATCH",28,32'h00000004,15,0); rd("WALK SCRATCH",28,32'h00000004,0);
wr("SCRATCH",28,32'h00000008,15,0); rd("WALK SCRATCH",28,32'h00000008,0);
wr("SCRATCH",28,32'h00000010,15,0); rd("WALK SCRATCH",28,32'h00000010,0);
wr("SCRATCH",28,32'h00000020,15,0); rd("WALK SCRATCH",28,32'h00000020,0);
wr("SCRATCH",28,32'h00000040,15,0); rd("WALK SCRATCH",28,32'h00000040,0);
wr("SCRATCH",28,32'h00000080,15,0); rd("WALK SCRATCH",28,32'h00000080,0);
wr("SCRATCH",28,32'h00000100,15,0); rd("WALK SCRATCH",28,32'h00000100,0);
wr("SCRATCH",28,32'h00000200,15,0); rd("WALK SCRATCH",28,32'h00000200,0);
wr("SCRATCH",28,32'h00000400,15,0); rd("WALK SCRATCH",28,32'h00000400,0);
wr("SCRATCH",28,32'h00000800,15,0); rd("WALK SCRATCH",28,32'h00000800,0);
wr("SCRATCH",28,32'h00001000,15,0); rd("WALK SCRATCH",28,32'h00001000,0);
wr("SCRATCH",28,32'h00002000,15,0); rd("WALK SCRATCH",28,32'h00002000,0);
wr("SCRATCH",28,32'h00004000,15,0); rd("WALK SCRATCH",28,32'h00004000,0);
wr("SCRATCH",28,32'h00008000,15,0); rd("WALK SCRATCH",28,32'h00008000,0);
wr("SCRATCH",28,32'h00010000,15,0); rd("WALK SCRATCH",28,32'h00010000,0);
wr("SCRATCH",28,32'h00020000,15,0); rd("WALK SCRATCH",28,32'h00020000,0);
wr("SCRATCH",28,32'h00040000,15,0); rd("WALK SCRATCH",28,32'h00040000,0);
wr("SCRATCH",28,32'h00080000,15,0); rd("WALK SCRATCH",28,32'h00080000,0);
wr("SCRATCH",28,32'h00100000,15,0); rd("WALK SCRATCH",28,32'h00100000,0);
wr("SCRATCH",28,32'h00200000,15,0); rd("WALK SCRATCH",28,32'h00200000,0);
wr("SCRATCH",28,32'h00400000,15,0); rd("WALK SCRATCH",28,32'h00400000,0);
wr("SCRATCH",28,32'h00800000,15,0); rd("WALK SCRATCH",28,32'h00800000,0);
wr("SCRATCH",28,32'h01000000,15,0); rd("WALK SCRATCH",28,32'h01000000,0);
wr("SCRATCH",28,32'h02000000,15,0); rd("WALK SCRATCH",28,32'h02000000,0);
wr("SCRATCH",28,32'h04000000,15,0); rd("WALK SCRATCH",28,32'h04000000,0);
wr("SCRATCH",28,32'h08000000,15,0); rd("WALK SCRATCH",28,32'h08000000,0);
wr("SCRATCH",28,32'h10000000,15,0); rd("WALK SCRATCH",28,32'h10000000,0);
wr("SCRATCH",28,32'h20000000,15,0); rd("WALK SCRATCH",28,32'h20000000,0);
wr("SCRATCH",28,32'h40000000,15,0); rd("WALK SCRATCH",28,32'h40000000,0);
wr("SCRATCH",28,32'h80000000,15,0); rd("WALK SCRATCH",28,32'h80000000,0);
wr("SCRATCH",28,0,15,0); rd("ZERO SCRATCH",28,0,0);
wr("ID",32,32'habb2adfe,15,0); rd("RO ID",32,32'h544d5201,0);
wr("VERSION",36,32'hfffefffd,15,0); rd("RO VERSION",36,32'h00010002,0);

`endif
        // Hand-written reference tests
    wr("CTRL",0,'1,15,0); rd("CTRL reserved",0,7,0);
    wr("LOAD",4,32'h11223344,15,0);
    wr("LOAD",4,32'hAABBCCDD,5,0); rd("LOAD partial",4,32'h11BB33DD,0);
    wr("LOAD",4,0,0,0); rd("LOAD hold",4,32'h11BB33DD,0);

`ifndef ONLY_A
    wr("HOLE",'h40,1,15,2); rd("HOLE",'h40,0,2);
    pulse_irq(1); check("IRQ masked",{31'b0,b.irq},0);
    wr("IRQ_EN",20,1,15,0); check("IRQ enabled",{31'b0,b.irq},1);
    wr("IRQ_STAT",24,0,15,0); rd("W1C zero",24,1,0);
    b.hw_set_irq_stat=1; wr("IRQ_STAT",24,1,15,0); rd("HW priority",24,1,0);
    wr("IRQ_STAT",24,1,15,0); rd("IRQ_STAT final",24,0,0);
    check("IRQ cleared",{31'b0,b.irq},0);
`endif
    $display("RESULT %m checks=%0d errors=%0d",checks,errors);
    done=1;
  end
endmodule

module tb;
  bench #(0) rtl();
  bench #(1) rev_1459678();
  bench #(2) rev_3fa318c();
  bench #(3) rev_62c7078();
  bench #(4) rev_7b9d8c5();
  bench #(5) rev_7d205c8();
  bench #(6) rev_b6ed755();
  bench #(7) rev_c68f228();
  bench #(8) rev_fc8426c();
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0,rtl.b);
    wait (rtl.done && rev_1459678.done && rev_3fa318c.done && rev_62c7078.done && rev_7b9d8c5.done && rev_7d205c8.done && rev_b6ed755.done && rev_c68f228.done && rev_fc8426c.done);
    if(rtl.errors) $fatal(1,"Clean reference failed");
    $finish;
  end
endmodule
