//AXI-4 interface signals

`ifndef AXI_INTERFACE
`define AXI_INTERFACE

// import UVM_PKG
import uvm_pkg::*;
`include "uvm_macros.svh"


interface axi_if (input bit ACLK, Areset_n);

   parameter DATA_WIDTH=32;
   parameter ADDR_WIDTH=16;
   parameter ID_WIDTH=8;
 
//**************************************************//  
// AXI-WRITE ADDRESS Channel signals  
 logic AWVALID;
 logic AWREADY ;
 logic [ID_WIDTH-1:0] AWID; 
 logic [ADDR_WIDTH-1:0] AWADDR;
 logic [2:0] AWSIZE;
 logic [1:0] AWBURST;
 logic [7:0] AWLEN;
 logic AWLOCK ;
 logic [3:0] AWCACHE ;
 logic [2:0] AWPROT ;
 
// AXI-WRITE DATA Channel signals  
 logic WVALID;
 logic WREADY ;
 logic [DATA_WIDTH-1:0] WDATA;
 logic [(DATA_WIDTH/8)-1:0] WSTRB;
 logic WLAST;

 // AXI-WRITE RESPONSE Channel signals  
 logic BVALID;
 logic BREADY ;
 logic [ID_WIDTH-1:0] BID;
  logic [1:0] BRESP;

   
//**************************************************//  
// AXI-READ ADDRESS Channel signals  
 logic ARVALID;
 logic ARREADY ;
 logic [ID_WIDTH-1:0] ARID; 
 logic [ADDR_WIDTH-1:0] ARADDR;
 logic [2:0] ARSIZE;
 logic [1:0] ARBURST;
 logic [7:0] ARLEN;
 logic ARLOCK ;
 logic [3:0] ARCACHE ;
 logic [2:0] ARPROT ;
 
// AXI-READ DATA Channel signals  
 logic RVALID;
 logic RREADY ;
 logic [DATA_WIDTH-1:0] RDATA;
 logic RLAST;
 logic [ID_WIDTH-1:0] RID;
 logic [1:0] RRESP;


 
 // Declare Clocking block for master driver
 clocking drv_cb @(posedge ACLK);
 
 //Declare defalut skew
 default input #1step output #1ns;
 
 //WRITE ADRESSS Channel
 output AWVALID, AWID,AWADDR,AWBURST,AWLEN,AWSIZE;
 input AWREADY;
 
 //Write DATA Channel
 output   WDATA,WVALID,WLAST,WSTRB;
 input    WREADY;
 
 //Write Response Channel
 output   BREADY;
 input    BVALID,BRESP,BID;
 
 endclocking:drv_cb
 
 //Declare clocking block for passive monitor
 clocking mon_cb @(posedge ACLK);
 default input #1step;
 
  //WRITE ADRESSS Channel
 input AWVALID, AWID,AWADDR,AWBURST,AWLEN,AWSIZE;
 input AWREADY;
 
 //Write DATA Channel
 input   WDATA,WVALID,WLAST,WSTRB;
 input    WREADY;
 
 //Write Response Channel
 input   BREADY;
 input    BVALID,BRESP,BID;
 
 endclocking:mon_cb
 
 // Define modport for Driver & Monitor 
//  modport drv_mp (clocking drv_cb, input ACLK,Areset_n);
// modport mon_mp (clocking mon_cb, input ACLK,Areset_n);  

 
endinterface:axi_if

`endif
