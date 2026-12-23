// Code your testbench here
// or browse Examples
 
  `include "../axi_slave_interface/axi_if.sv"
  `include "axi_pkg.sv"
module tb_top;
 
//import uvm pkg & macros
  import uvm_pkg::*;
  `include "uvm_macros.svh"
 // import axi_pkg::*;
  
  //define clock & reset
  bit clk;     //clock time -1GHZ
  bit reset_n; // Reset is active low 
  
 
  //define interface instance
  axi_if  vif (.ACLK(clk), 
     .Areset_n(reset_n)
    );

  
  //DUT connection
    axi_ram #(
      .DATA_WIDTH(32),
      .ADDR_WIDTH(16),
      .STRB_WIDTH(4),
      .ID_WIDTH(8),
      .PIPELINE_OUTPUT(0)
  ) dut_inst (
      .rst           (vif.Areset_n),
      .clk           (vif.ACLK),
      .s_axi_awid    (vif.AWID),
      .s_axi_awaddr  (vif.AWADDR),
      .s_axi_awlen   (vif.AWLEN),
      .s_axi_awsize  (vif.AWSIZE),
      .s_axi_awburst (vif.AWBURST),
      .s_axi_awlock  (vif.AWLOCK),
      .s_axi_awcache (vif.AWCACHE),
      .s_axi_awprot  (vif.AWPROT),
      .s_axi_awready (vif.AWREADY),
      .s_axi_awvalid (vif.AWVALID),
      
      .s_axi_wdata   (vif.WDATA),
      .s_axi_wstrb   (vif.WSTRB),
      .s_axi_wlast   (vif.WLAST),
      .s_axi_wvalid  (vif.WVALID),
      .s_axi_wready  (vif.WREADY),
      
      .s_axi_bid     (vif.BID),
      .s_axi_bresp   (vif.BRESP),
      .s_axi_bvalid  (vif.BVALID),
      .s_axi_bready  (vif.BREADY),
      
      .s_axi_arid    (vif.ARID),
      .s_axi_araddr  (vif.ARADDR),
      .s_axi_arlen   (vif.ARLEN),
      .s_axi_arsize  (vif.ARSIZE),
      .s_axi_arburst (vif.ARBURST),
      .s_axi_arlock  (vif.ARLOCK),
      .s_axi_arcache (vif.ARCACHE),
      .s_axi_arprot  (vif.ARPROT),
      .s_axi_arvalid (vif.ARVALID),
      .s_axi_arready (vif.ARREADY),
      
      .s_axi_rid     (vif.RID),
      .s_axi_rdata   (vif.RDATA),
      .s_axi_rresp   (vif.RRESP),
      .s_axi_rlast   (vif.RLAST),
      .s_axi_rvalid  (vif.RVALID),
      .s_axi_rready  (vif.RREADY)
  );
 
  
  
  // clock set up
  initial begin 
  clk=1'b0;
    forever begin 
    #5ns clk=!clk;
    end
  end
  
  //reset trigger & release
  initial begin 
    reset_n=1'b0;
    @(posedge clk);
    reset_n=1'b1;
    repeat(5) begin 
      @(posedge clk);
    end
    reset_n=1'b0;
    @(posedge clk);
    reset_n=1'b1;
  
  end
  
  initial begin
  //set config  for interface 
    uvm_config_db #(virtual axi_if)::set(null,"uvm_test_top*","vif",vif);
  
 
    //run test to start test 
    run_test();
    
  end
  initial begin
  $dumpfile("dump.vcd");
  $dumpvars(0, tb_top);
end
 initial begin
    #25000ns;
    $display("[%0t] WATCHDOG: Forcing clean finish so log & VCD download", $time);
    $finish;
  end
endmodule
