//declare AXI Agent 

`ifndef AXI_AGENT_SV
`define AXI_AGENT_SV

class axi_agent extends uvm_agent;

//register with UVM factory
  `uvm_component_utils(axi_agent)
  
  
//declare required components list
  axi_agent_cfg axi_agt_cfg;
  axi_driver   axi_drv;
  axi_monitor  axi_mon;
  axi_sequencer axi_seqr;
  
//new constructor
  function new(string name="axi_agent",uvm_component parent =null);
    super.new(name,parent);
  endfunction:new
  
 // create a build phase 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
   
    if(!uvm_config_db #(axi_agent_cfg)::get(this,"","cfg",axi_agt_cfg)) begin
      `uvm_fatal("CONFIG_ISSUE","IN AXI Agent config is not get check is this setted ?");
    end
       
    uvm_config_db #(virtual axi_if)::set(this,"*","vif",axi_agt_cfg.vif);
       //AXI-MONITOR
       //axi_mon=axi_monitor::type_id::create("axi_mon",this);
       
       //AXI-DRIVER & SEQR base on agent type - active or passive
       if(axi_agt_cfg.is_active==UVM_ACTIVE) begin
       axi_drv=axi_driver::type_id::create("axi_drv",this);
       axi_seqr=axi_sequencer::type_id::create("axi_seqr",this);
       end
       
  endfunction:build_phase
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
     if(axi_agt_cfg.is_active==UVM_ACTIVE) begin
       axi_drv.seq_item_port.connect(axi_seqr.seq_item_export);
     end
  endfunction:connect_phase
  
  
endclass:axi_agent

`endif