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

module tb;
  tmr_if b();
  tmr_lite dut(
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
  int errors=0, checks=0;
  initial b.clk=0;
  always #5 b.clk=~b.clk;
  initial #50000 $fatal(1,"Timeout");

  task automatic check(input string label,input logic [31:0] got,exp);
    checks++;
    if(got===exp) $display("PASS %0d %s",checks,label);
    if(got!==exp) begin
      errors++;
      $display("FAIL %s t=%0d ns got=%08h expected=%08h",label,$time,got,exp);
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
    if($time<300 || tag=="LOAD partial" || tag=="W1C IRQ_STAT")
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
    `include "gen/tests.svh"
`endif
    `include "tb/reference.svh"
`ifndef ONLY_A
    wr("HOLE",'h40,1,15,2); rd("HOLE",'h40,0,2);
    pulse_irq(1); check("IRQ masked",{31'b0,b.irq},0);
    wr("IRQ_EN",20,1,15,0); check("IRQ enabled",{31'b0,b.irq},1);
    wr("IRQ_STAT",24,0,15,0); rd("W1C zero",24,1,0);
    b.hw_set_irq_stat=1; wr("IRQ_STAT",24,1,15,0); rd("HW priority",24,1,0);
    wr("IRQ_STAT",24,1,15,0); rd("IRQ_STAT final",24,0,0);
    check("IRQ cleared",{31'b0,b.irq},0);
`endif
    $display("RESULT checks=%0d errors=%0d",checks,errors);
    if(errors) $fatal(1,"Mismatch");
    $finish;
  end
endmodule
