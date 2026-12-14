`timescale 1ns/1ps
module tb;
  reg clk = 0; always #5 clk = ~clk;
  reg rst_n = 0;
  wire [3:0] arid, awid, wid;
  wire [31:0] araddr, awaddr, wdata, debug0_wb_pc, debug0_wb_rf_wdata, debug0_wb_inst;
  wire [7:0] arlen, awlen;
  wire [2:0] arsize, awsize, arprot, awprot;
  wire [1:0] arburst, awburst, arlock, awlock;
  wire [3:0] arcache, awcache, wstrb, debug0_wb_rf_wen;
  wire [4:0] debug0_wb_rf_wnum;
  wire arvalid, rready, awvalid, wlast, wvalid, bready;
  reg arready = 1, rvalid = 0, rlast = 0, awready = 1, wready = 1, bvalid = 0;
  reg [3:0] rid = 0, bid = 0;
  reg [1:0] rresp = 0, bresp = 0;
  reg [31:0] rdata = 0;

  core_top dut(
    .aclk(clk), .aresetn(rst_n), .intrpt(8'd0),
    .arid(arid), .araddr(araddr), .arlen(arlen), .arsize(arsize), .arburst(arburst),
    .arlock(arlock), .arcache(arcache), .arprot(arprot), .arvalid(arvalid), .arready(arready),
    .rid(rid), .rdata(rdata), .rresp(rresp), .rlast(rlast), .rvalid(rvalid), .rready(rready),
    .awid(awid), .awaddr(awaddr), .awlen(awlen), .awsize(awsize), .awburst(awburst),
    .awlock(awlock), .awcache(awcache), .awprot(awprot), .awvalid(awvalid), .awready(awready),
    .wid(wid), .wdata(wdata), .wstrb(wstrb), .wlast(wlast), .wvalid(wvalid), .wready(wready),
    .bid(bid), .bresp(bresp), .bvalid(bvalid), .bready(bready),
    .break_point(1'b0), .infor_flag(1'b0), .reg_num(5'd0),
    .ws_valid(), .rf_rdata(),
    .debug0_wb_pc(debug0_wb_pc), .debug0_wb_rf_wen(debug0_wb_rf_wen),
    .debug0_wb_rf_wnum(debug0_wb_rf_wnum), .debug0_wb_rf_wdata(debug0_wb_rf_wdata),
    .debug0_wb_inst(debug0_wb_inst)
  );

  function [31:0] rom(input [31:0] addr);
    begin
      case (addr[5:2])
        4'd0: rom = 32'h03848c04; // ori r4, r0, 0x123
        4'd1: rom = 32'h02804085; // addi.w r5, r4, 0x10 -> 0x133
        default: rom = 32'h50000000; // b 0
      endcase
    end
  endfunction

  reg [7:0] burst_rem = 0;
  reg [31:0] cur_addr = 0;
  reg [3:0] cur_id = 0;
  always @(posedge clk) begin
    if (!rst_n) begin
      rvalid <= 0; rlast <= 0; burst_rem <= 0;
    end else begin
      if (rvalid && rready) begin
        if (rlast) begin
          rvalid <= 0; rlast <= 0;
        end else begin
          cur_addr <= cur_addr + 32'd4;
          rdata <= rom(cur_addr + 32'd4);
          burst_rem <= burst_rem - 8'd1;
          rlast <= (burst_rem == 8'd1);
        end
      end else if (arvalid && arready) begin
        cur_id <= arid;
        rid <= arid;
        cur_addr <= araddr;
        rdata <= rom(araddr);
        rvalid <= 1'b1;
        burst_rem <= arlen;
        rlast <= (arlen == 8'd0);
      end
    end
  end

  reg saw_r4 = 0, saw_r5 = 0;
  always @(posedge clk) begin
    if (rst_n && (debug0_wb_rf_wen != 4'd0)) begin
      if (debug0_wb_rf_wnum == 5'd4 && debug0_wb_rf_wdata == 32'h123) saw_r4 <= 1'b1;
      if (debug0_wb_rf_wnum == 5'd5 && debug0_wb_rf_wdata == 32'h133) saw_r5 <= 1'b1;
    end
  end

  initial begin
    repeat (10) @(posedge clk);
    rst_n = 1;
    repeat (500) begin
      @(posedge clk);
      if (saw_r4 && saw_r5) begin
        $display("LA500_SMOKE_OK");
        $finish;
      end
    end
    $fatal(1, "LA500_SMOKE_TIMEOUT saw_r4=%b saw_r5=%b", saw_r4, saw_r5);
  end
endmodule
