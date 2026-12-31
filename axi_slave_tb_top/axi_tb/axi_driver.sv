//declare AXI Agent 

`ifndef AXI_DRIVER_SV
`define AXI_DRIVER_SV

class axi_driver extends uvm_driver#(axi_seq_item);

//register with UVM factory
  `uvm_component_utils(axi_driver)
  
 //declare indivual channel transaction
  axi_seq_item  aw_queue[$];
  axi_seq_item  w_queue[$];
  axi_seq_item  b_queue[bit [7:0]][$]; //with same ID response will work as a fifo & diff will excute outstanding
  
  //set number of outstanding transactions
  int unsigned max_outstanding=10;
  bit item_process=0;
  int unsigned currnet_trns=0;
  
  axi_agent_cfg agt_cfg;
  virtual axi_if vif;
 //new constructor
  function new(string name="axi_driver",uvm_component parent =null);
    super.new(name,parent);
  endfunction:new
  
  //declared build phase get the config for interface
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    //if (!uvm_config_db #(axi_agent_cfg)::get(this,"","cfg",agt_cfg))begin
    //  `uvm_fatal("CFG_ISSUE_DRV","In Driver config is not get check is set ?");
    
    //end
    //vif=agt_cfg.vif;
    if(!uvm_config_db #(virtual axi_if) :: get(this,"","vif",vif)) begin 
      `uvm_fatal("CFG_ISSUE_DRV","In Driver config is not get check is set ?");
    end
    
  endfunction:build_phase
  

  //run pahse
  task run_phase(uvm_phase phase);
  
    //initial all signals drive zero value
    reset_all_signals();
    wait(vif.Areset_n===1'b1); 
    @(vif.drv_cb); //once release reset after wait for posedge clk event
    `uvm_info(get_type_name(),"AXI Areset initial processed 0 to 1 ",UVM_LOW);
    
    forever begin 
      aw_queue.delete();
      w_queue.delete();
      b_queue.delete();
      item_process=0;

      fork  
      //drive all 3-channel parallel
        get_items();    
        AW_channel();
        W_channel();
        B_channel();
        
        //check reset- active low getting during run time in Mid-Transaction
        begin 
          wait(vif.Areset_n !==1'b1);
          `uvm_warning("IN_DRIVER","RESET asseret -1 to 0 in Mid-Transaction");
        end
      
      join_any
      disable fork; 
        
       if (!vif.Areset_n) begin
        if (item_process) begin
          seq_item_port.item_done();
          item_process = 0;
        end
        currnet_trns = 0;
        reset_all_signals();
        wait (vif.Areset_n === 1'b1);
        @(vif.drv_cb);
        end
      end
  endtask:run_phase
 
 
  task reset_all_signals();
    begin
     //WRITE ADRESSS Channel
     //output AWVALID, AWID,AWADDR,AWBURST,AWLEN,AWSIZE;
     //input AWREADY;
     vif.drv_cb.AWVALID <= '0;
     vif.drv_cb.AWID    <= '0;
     vif.drv_cb.AWADDR  <= '0;
     vif.drv_cb.AWBURST <= '0;
     vif.drv_cb.AWLEN   <= '0;
     vif.drv_cb.AWSIZE  <= '0;
      
     //Write DATA Channel
     //output   WDATA,WVALID,WLAST,WSTRB;
     //input    WREADY;
     vif.drv_cb.WDATA  <= '0;
     vif.drv_cb.WVALID <= '0;
     vif.drv_cb.WLAST  <= '0;
     vif.drv_cb.WSTRB  <= '0;
 
      //Write Response Channel
      //output   BREADY;
      //input    BVALID,BRESP,BID;  
      vif.drv_cb.BREADY <= '0;
      
    end
    
  endtask:reset_all_signals

  task get_items();
 
    axi_seq_item req, req_copy;
    // AW & W channel data transction get from seqr
    forever begin
    wait((currnet_trns <  max_outstanding)&& !item_process) ;
    seq_item_port.get_next_item(req); // get items request send to seqr
    if(!$cast(req_copy,req.clone())) begin 
    `uvm_fatal("CAST_ERR_IN_DRV","req clone is casting is failed in Driver");
    end
    item_process=1; // for send response in driver through sequencer
    currnet_trns++;
    `uvm_info("CLONE_CHK",$sformatf("ORIG AWID=%0h wdata=%0p | CLONE AWID=%0h wdata=%0p",req.awid, req.wdata, req_copy.awid, req_copy.wdata),UVM_LOW); 
    `uvm_info(get_full_name(),$sformatf("Item_process:%0b, currnet_trns:%0d ",item_process,currnet_trns), UVM_LOW);
    `uvm_info(get_full_name(),$sformatf("AWID:%0h AWADDR:%0h AWLEN=%0d AWSIZE=%0d ",req.awid,req.awaddr,req.awlen,req.awsize), UVM_LOW);
    aw_queue.push_front(req_copy); //store all AW-channel transcation 
    w_queue.push_front(req_copy);  //store all W-channel transcation
    b_queue[req.awid].push_front(req_copy);//store all B-channel transcation
   
    end
  endtask:get_items
   
  //Write Data Address transaction
  task AW_channel();
 
     axi_seq_item aw_seq;
     //always get new AW transcation from queue and convert pin-level 
     //and send to DUT
     forever begin
       wait (aw_queue.size() >0);
       aw_seq=aw_queue.pop_back();// get from queue of aw_seq queue    
       //data will drive pin-level  
       vif.drv_cb.AWVALID <= 1'b1;
       vif.drv_cb.AWID    <= aw_seq.awid;
       vif.drv_cb.AWADDR  <= aw_seq.awaddr;
       vif.drv_cb.AWBURST <= aw_seq.awburst;
       vif.drv_cb.AWLEN   <= aw_seq.awlen;
       vif.drv_cb.AWSIZE  <= aw_seq.awsize;
        
       //wait for AWREADY assert 1 
       do begin
       @(vif.drv_cb);
       end while(!vif.drv_cb.AWREADY);  
       
       //once transaction is processed item_process will getted for next trans
       if(item_process==1)begin
       seq_item_port.item_done(); //send response to seqr
       item_process=0;
       end	   
       
       //to set vaild getted when not one trans in queue
       if(aw_queue.size()==0) begin
       vif.drv_cb.AWVALID <= 1'b0;
       end 
     end
 endtask :AW_channel
  
  //Write Data transaction
   task W_channel();
     axi_seq_item w_seq;
     forever begin
      //wait for data in queue
      wait(w_queue.size()>0)
      //get transaction from queue
      w_seq=w_queue.pop_back();
     //data will drive
     foreach(w_seq.wdata[i]) begin 
       
       vif.drv_cb.WVALID <= 1'b1;
       vif.drv_cb.WDATA  <= w_seq.wdata[i];
       vif.drv_cb.WSTRB  <= w_seq.wstrb[i];
       if(i==w_seq.wdata.size()-1) begin
       vif.drv_cb.WLAST <= 1'b1;
       end else begin
       vif.drv_cb.WLAST <= 1'b0;  
       end
        
      do begin
        @(vif.drv_cb);
      end while (!vif.drv_cb.WREADY);
     end
     
     if(w_queue.size()==0) begin
     vif.drv_cb.WVALID <= 1'b0;
     vif.drv_cb.WLAST  <= 1'b0;
     end  
    end
  endtask :W_channel
  
  task B_channel();
    axi_seq_item b_seq;
    bit [7:0]    bid_val;
    forever begin
      wait (currnet_trns > 0);
      vif.drv_cb.BREADY <= 1'b1;

      do begin
        @(vif.drv_cb);
      end while (vif.drv_cb.BVALID == 0);

      bid_val = vif.drv_cb.BID;
      if (b_queue.exists(bid_val) && b_queue[bid_val].size() > 0) begin
        b_seq       = b_queue[bid_val].pop_back();
        b_seq.bid   = bid_val;
        b_seq.bresp = vif.drv_cb.BRESP;
        currnet_trns--;
      end else begin
        `uvm_error("DRV_BID_ERR",
                   $sformatf("Unexpected BID=0x%0h with no matching AWID", bid_val));
      end

      if (currnet_trns == 0) begin
        vif.drv_cb.BREADY <= 1'b0;
      end
    end
  endtask : B_channel 
  endclass:axi_driver




`endif
