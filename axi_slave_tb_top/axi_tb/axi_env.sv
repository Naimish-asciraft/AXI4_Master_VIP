//declare AXI Agent 

`ifndef AXI_ENV_SV
`define AXI_ENV_SV

class axi_env extends uvm_env;

//register with UVM factory
  `uvm_component_utils(axi_env)
  

  axi_agent axi_agt;
  
//new constructor
  function new(string name="axi_env",uvm_component parent =null);
    super.new(name,parent);
  endfunction:new
  
  // create a build phase 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
   
    axi_agt=axi_agent::type_id::create("axi_agt",this);
  endfunction:build_phase

endclass:axi_env

`endif