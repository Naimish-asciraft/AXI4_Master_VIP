//declare AXI uvm package 
//Have to add all AXI- components & objects
`ifndef AXI_PACKAGE_SV
`define  AXI_PACKAGE_SV

package axi_pkg;

import uvm_pkg::*;
`include "uvm_macros.svh"

parameter  DATA_WIDTH=32;
parameter ADDR_WIDTH=16;
parameter ID_WIDTH=8;



//incldue all uvm comp & objects base hierarchy
`include "axi_tb/axi_seq_item.sv"

`include "axi_sequence/axi_base_sequence.sv"

`include "axi_tb/axi_agent_cfg.sv"
`include "axi_tb/axi_sequencer.sv"
`include "axi_tb/axi_driver.sv"
`include "axi_tb/axi_monitor.sv"
`include "axi_tb/axi_agent.sv"
`include "axi_tb/axi_env.sv"
`include "axi_test/axi_base_test.sv"


endpackage:axi_pkg


`endif
