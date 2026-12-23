//declare AXI Agent 

`ifndef AXI_MONITOR_SV
`define AXI_MONITOR_SV

class axi_monitor extends uvm_monitor;

  //register with UVM factory
  `uvm_component_utils(axi_monitor)
  
  //declare virtual interface
    virtual axi_if vif;
  
  // declare uvm_analysis port
  uvm_analysis_port#(axi_seq_item) item_port;
  
//new constructor
  function new(string name="axi_monitor",uvm_component parent =null);
    super.new(name,parent);
  endfunction:new
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    // set in top up to agent(!uvm_config_db #(axi_agent_cfg)::get(this,"","cfg",axi_agt_cfg)) 
    // uvm_config_db #(virtual axi_if)::set(this,"*","vif",axi_agt_cfg.vif);
    if(!uvm_config_db #(virtual axi_if) :: get(this,"","vif",vif)) begin 
      `uvm_fatal("CFG_ISSUE_MON","Config is not getted in AXI Montior check setted ?");
    end
    
  endfunction:build_phase
  
  task run_phase(uvm_phase phase);
  
    wait(vif.Areset_n==1'b1);
    //this.wdata   = rhs_.wdata;
    //this.wstrb   = rhs_.wstrb; 
   // this.bid     = rhs_.bid;
   // this.bresp   = rhs_.bresp;
  
    forever begin
     axi_seq_item item; 
      item=axi_seq_item::type_id::create("axi_item");
      fork 
        //1.AW - Channel data sample 
        begin 
          @(vif.mon_cb);
          while (vif.mon_cb.AWVALID && vif.mon_cb.AWREADY) begin
          item.awid    =  vif.mon_cb.AWID ;
          item.awaddr  =  vif.mon_cb.AWADDR;
          item.awsize  =  vif.mon_cb.AWSIZE;
          item.awburst =  vif.mon_cb.AWBURST;
          item.awlen   =  vif.mon_cb.AWLEN;
          end
        end
        //2.W - channel data sample
        //item.wdata.push_back(vif.mon_cb);
        //3.B
        //4.check Reset during actual transaction
      join
    end
    
    
    
  endtask:run_phase

endclass:axi_monitor

`endif