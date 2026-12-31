//define axi seq item

`ifndef AXI_SEQUENCE_ITEM_SV
`define AXI_SEQUENCE_ITEM_SV

class axi_seq_item extends uvm_sequence_item;
  
  //register sequence item to UVM factory
  `uvm_object_utils(axi_seq_item)
  
 //logic AWVALID;
 //logic AWREADY ;
 
  //***********************************
  // AXI-Write Address channel
  //***********************************
  rand bit [ID_WIDTH-1:0] awid;
  rand bit [ADDR_WIDTH-1:0] awaddr;
  rand bit [2:0] awsize;
  rand bit [1:0] awburst;
  rand bit [7:0] awlen;
 

 //logic WVALID;
 //logic WLAST;
  //***********************************
  // AXI-Write Data channel
  //***********************************
  rand bit [DATA_WIDTH-1:0] wdata[];
  rand bit [(DATA_WIDTH/8)-1:0] wstrb[]; 
  
 
 //logic BVALID;
 //logic BREADY 
   //***********************************
  // AXI-Write Response channel
  //***********************************
  bit [ID_WIDTH-1:0] bid;
  bit [1:0] bresp;
  
  //constraint 
  // to select awsize
  constraint awsize_range {
    (1<<awsize) == (DATA_WIDTH/8);
  }
 
  //Burst range
  constraint burst_range{
    awburst inside {[0:2]};
  }
  
  //len range
  constraint len_range{
    solve awburst before awlen;
    //fix Burst type
    if(awburst==2'b00) awlen <= 8'd15;
    
  }
  
  //data & strob size 
  constraint data_size{
    solve awlen before wdata, wstrb;
    wdata.size()==awlen+1;
    wstrb.size()==awlen+1;
    
    foreach(wstrb[i])
      soft wstrb[i]=={(DATA_WIDTH/8){1'b1}};
  }
  
  //define constructor
  function new (string name="axi_seq_item");
    super.new(name);
  endfunction:new
  
  //copy method
  function void do_copy(uvm_object rhs);
  
    axi_seq_item rhs_;
    
    if(!$cast(rhs_,rhs)) begin 
      `uvm_fatal("DO_COPY","IN AXI Seq Item Do Copy casting failed");
    end
    super.do_copy(rhs);
    this.awid    = rhs_.awid ;
    this.awaddr  = rhs_.awaddr;
    this.awsize  = rhs_.awsize;
    this.awburst = rhs_.awburst;
    this.awlen   = rhs_.awlen;
    this.wdata   = rhs_.wdata;
    this.wstrb   = rhs_.wstrb; 
    this.bid     = rhs_.bid;
    this.bresp   = rhs_.bresp;
  
  endfunction:do_copy
  
  //compare method
  function bit do_compare(uvm_object rhs, uvm_comparer comparer);
  
  axi_seq_item rhs_;
   bit status=1; 
    if(!$cast(rhs_,rhs)) begin 
      `uvm_fatal ("DO_COMPARE","IN AXI Seq Item Do Compare casting failed");
       return 0;
    end
     
    status &= super.do_compare(rhs,comparer);
    
    
    status &= comparer.compare_field("awid", this.awid, rhs_.awid, $bits(awid));
    status &= comparer.compare_field("awaddr", this.awaddr, rhs_.awaddr, $bits(awaddr));
    status &= comparer.compare_field("awsize", this.awsize, rhs_.awsize, $bits(awsize));
    status &= comparer.compare_field("awburst", this.awburst, rhs_.awburst, $bits(awburst));
    status &= comparer.compare_field("awlen", this.awlen, rhs_.awlen, $bits(awlen));
    status &= comparer.compare_field("bid", this.bid, rhs_.bid, $bits(bid));
    status &= comparer.compare_field("bresp", this.bresp, rhs_.bresp, $bits(bresp));
    
    if(this.wdata.size() != rhs_.wdata.size()) begin
    
      `uvm_error ("DO_COMPARE", $sformatf("wdata size mismatch : LHS:%0d RHS:%0d",this.wdata.size(),rhs_.wdata.size()));
       status = 0;
    end else begin
      foreach(this.wdata[i])
        status &= comparer.compare_field($sformatf("wdata[%0d]",i), this.wdata[i], rhs_.wdata[i], $bits(wdata[i]));       
    end
    
    if(this.wstrb.size() != rhs_.wstrb.size()) begin
    
      `uvm_error ("DO_COMPARE", $sformatf("wstrb size mismatch : LHS:%0d RHS:%0d",this.wstrb.size(),rhs_.wstrb.size()));
       status = 0;
    end else begin
      foreach(this.wstrb[i])
        status &= comparer.compare_field($sformatf("wstrb[%0d]",i), this.wstrb[i], rhs_.wstrb[i], $bits(wstrb[i]));       
    end
    
    return status;
  endfunction:do_compare
  
 // convert2string 
  function string convert2string;
   string s_temp;
    
    s_temp= $sformatf("\nAWID:%0h AWADDR:%0h AWSIZE:%h AWLEN:%0h AWBURST:%0h\n ",awid,awaddr,awsize,awlen,awburst);
    
    foreach(wdata[i]) begin
      s_temp= {s_temp,$sformatf("\n wdata:%0h", wdata[i])};
    end
    
    foreach(wstrb[i]) begin
      s_temp= {s_temp,$sformatf("\n wstrb:%0h",wstrb[i])};
    end
    s_temp= {s_temp,$sformatf("\n BID:%0h BRESP:%0h",bid,bresp)};
    
    return s_temp;
  endfunction:convert2string
  
  
  function void do_print(uvm_printer printer=null);
    uvm_table_printer table_printer=new(); 
    if(printer==null)
    //printer=uvm_default_printer; 
    printer=table_printer; 
      
    super.do_print(printer);
    printer.print_string("AXI_TXN", convert2string());
  endfunction

  function void post_randomize();
   wdata = new[awlen + 1];
  foreach (wdata[i]) begin
    wdata[i] = $urandom();
  end
  // wstrb bhi isi tarah resize kar sakte hain agar dynamic hai
  wstrb = new[awlen + 1];
  foreach (wstrb[i]) begin
    wstrb[i] = 4'hF;
  end   
 `uvm_info("WDATA VALUE",$sformatf("\n wdata:%0p", wdata),UVM_LOW); 
  endfunction

    
endclass:axi_seq_item




`endif
