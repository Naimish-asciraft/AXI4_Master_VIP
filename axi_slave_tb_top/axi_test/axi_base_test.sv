//Create base test 
`ifndef AXI_BASE_TEST_SV
`define AXI_BASE_TEST_SV

class axi_base_test extends uvm_test;
//register with UVM factory
  `uvm_component_utils(axi_base_test)
  

 axi_env axi_env_h;
 axi_agent_cfg axi_agt_cfg;
  axi_base_seq seq;
//new constructor
  function new(string name="axi_base_test",uvm_component parent =null);
    super.new(name,parent);
  endfunction:new
  
  // create a build phase 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
   
    axi_agt_cfg=axi_agent_cfg::type_id::create("axi_agt_cfg");
    axi_agt_cfg.is_active=UVM_ACTIVE;
    
    //set uvm_config_db #(virtual axi_if)::set(null,"*","vif",vif) in tb_top
    if(!uvm_config_db#(virtual axi_if) ::get (this,"","vif",axi_agt_cfg.vif)) begin 
      `uvm_fatal("CFG_ISSUE_BASE_TEST","Config is not get check set ");
    end
    
       uvm_config_db#(axi_agent_cfg) ::set(this,"axi_env_h.axi_agt*","cfg",axi_agt_cfg);
       axi_env_h=axi_env::type_id::create("axi_env_h",this);
       
  endfunction:build_phase
  
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction:end_of_elaboration_phase
  
  task run_phase(uvm_phase phase); 
  
    phase.raise_objection(this);
    seq=axi_base_seq::type_id::create("seq");
    seq.start(axi_env_h.axi_agt.axi_seqr);
    #10000ns;
    phase.drop_objection(this);
  endtask:run_phase
  
endclass:axi_base_test

`endif




