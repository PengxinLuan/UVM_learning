`include "uvm_macros.svh"
import uvm_pkg::*;
`include "my_if.sv"

class my_driver extends uvm_component;
    
    virtual my_if vif;
    int my_var;

    `uvm_component_utils(my_driver)
    function  new(string name = "my_driver", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info("my_driver","Constructor is called",UVM_LOW);
    endfunction
    extern virtual task main_phase(uvm_phase phase);

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("my_driver","build_phase is called", UVM_LOW);
         if(!uvm_config_db#(virtual my_if)::get(this,"","vif",vif))
          `uvm_fatal("my_driver", "virtual interface must be set for vif!!!")
         if(!uvm_config_db#(int)::get(this,"","var",my_var))
            `uvm_fatal("my_driver", "var is not set!!!")
    endfunction
endclass

task my_driver::main_phase(uvm_phase phase);
    phase.raise_objection(this);
    `uvm_info("my_driver","main_phase is called",UVM_LOW);
    my_transaction tr;
    for (int i = 0;i<2; i++) begin
        tr = new("tr");
        assert(tr.randomize() with {pload.size == 200;});
        drive_one_pkt(tr);
    end
endtask

task my_driver::drive_one_pkt(my_transaction tr);
    bit[47:0] tmp_data;
    bit[7:0] data_q[$];
    //push dmac to data_q
    tmp_data = tr.dmac;
    for(int i = 0;i<6;i++)begin
        data_q.push_back(tmp_data[7:0]);//push least significant byte to queue 
        tmp_data = (tmp_data >>8);
    end
    //push smac to data_q
    tmp_data = tr.smac;
    for(int i = 0;i<6;i++)begin
        data_q.push_back(tmp_data[7:0]);//push least significant byte to queue 
        tmp_data = (tmp_data >>8);
    end
    //push ether_type to data_q
    tmp_data = tr.ether_type;
    for(int i = 0;i<2;i++)begin
        data_q.push_back(tmp_data[7:0]);//push least significant byte to queue 
        tmp_data = (tmp_data >>8);
    end
    //push pload to data_q 
    for(int i = 0; i< tr.pload.size(); i++) begin
        data_q.push_back(tr.pload[i]);
    end
    //push crc to data_q
    tmp_data = tr.crc;
    for(int i = 0;i<4;i++)begin
        data_q.push_back(tmp_data[7:0]);//push least significant byte to queue 
        tmp_data = (tmp_data >>8);
    end
    `uvm_info("my_driver","begin to drive packet",UVM_LOW);
    repeat(3)@(posedge vif.clk);

    while(data_q.size()>0) begin
        @(posedge vif.clk);
         vif.valid <= 1'b1;
        vif.data <= data_q.pop_front(); 
    end
    @(posedge vif.clk);
        vif.valid <= 1'b0;
    `uvm_info("my_driver","finish driving packet",UVM_LOW);
endtask


    vif.data <= 8'b0;
    vif.valid <= 1'b0;
    while(!vif.rst_n)
        @(posedge vif.clk);
    for(int i = 0; i<256; i++)begin 
        @(posedge vif.clk);
        vif.data <= $urandom_range(0,255);
        vif.valid <= 1'b1;
        `uvm_info("my_driver","data is derived",UVM_LOW);
    end
        @(posedge vif.clk);
        vif.valid <= 1'b0;
    phase.drop_objection(this);
endtask

task my_driver::drive_one_pkt(my_transaction tr);
    bit[47:0] tmp_data;
    bit[7:0] data_q[$];