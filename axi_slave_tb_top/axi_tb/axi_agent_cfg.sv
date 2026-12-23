//declare AXI Agent Config 
// to control all config falvours

`ifndef AXI_AGENT_CONFIG_SV
`define  AXI_AGENT_CONFIG_SV

class axi_agent_cfg extends uvm_object;


//register with uvm factory
  `uvm_object_utils(axi_agent_cfg)
  
  uvm_active_passive_enum is_active=UVM_ACTIVE;

  //declare interface instance
  virtual axi_if vif;

  //new constructor
  function new (string name="axi_agent_cfg");
    super.new(name);
  endfunction:new
  
endclass:axi_agent_cfg



`endif