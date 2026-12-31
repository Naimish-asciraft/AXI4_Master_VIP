`ifndef AXI_BASE_SEQUENCE_SV
`define AXI_BASE_SEQUENCE_SV

class axi_base_seq extends uvm_sequence#(axi_seq_item);

  // uvm factory register
  `uvm_object_utils(axi_base_seq)
  
  rand bit[1:0] burst_type;
  rand bit [5:0] nu_trans;
  
  //new constructor
  function new(string name= "axi_base_seq");
    super.new(name);
  endfunction:new
    
  //initialed sequence
  task body();
    
    axi_seq_item req;
    req=axi_seq_item::type_id::create("req"); 
    repeat(nu_trans) begin
    start_item(req);
    
    if(!req.randomize() with {awburst==burst_type; awaddr%4==0; }) begin 
     `uvm_fatal("SEQ_RANDMIZE", "AXI Base Seq inside sequence randomize failed");
     
   end
     `uvm_info(get_type_name(),"AXI Seq -Transaction:",UVM_LOW);
    req.print();
    finish_item(req);
   end
  endtask:body

endclass:axi_base_seq

`endif
