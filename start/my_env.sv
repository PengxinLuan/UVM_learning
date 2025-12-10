class my_env extends uvm_env;

    my_agent i_agt;
    my_agent o_agt;
    my_model mdl;
    uvm_tlm_analysis_fifo #(my_transaction) agt_mdl_fifo;
    // my_driver drv;
    // my_monitor i_mon;
    // my_monitor o_mon;
    function new(string name = "my_env", uvm_component parent);
    super.new(name,parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // drv = my_driver::type_id::create("drv", this);
        // i_mon = my_monitor::type_id::create("i_mon",this);//monitor for input interface
        // o_mon = my_monitor::type_id::create("o_mon",this);//monitor for output interface
        i_agt = my_agent::type_id::create("i_agt", this);
        o_agt = my_agent::type_id::create("o_agt", this);
        mdl = my_model::type_id::create("mdl", this);
        agt_mdl_fifo = new("agt_mdl_fifo", this);

        uvm_config_db#(uvm_active_passive_enum)::set(this,"i_agt", "is_active", UVM_ACTIVE);
        uvm_config_db#(uvm_active_passive_enum)::set(this,"o_agt", "is_active", UVM_PASSIVE);
        // i_agt.is_active = UVM_ACTIVE;
        // o_agt.is_active = UVM_PASSIVE;
    endfunction

    function void my_env::connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        i_agt.ap.connect(agt_mdl_fifo.analysis_export);
        mdl.port.connect(agt_mdl_fifo.blocking_get_export);
    endfunction
    `uvm_component_utils(my_env)
endclass
//  module top_tb;
//     initial begin
//         uvm_config_db#(virtual my_if)::set(null,"uvm_test_top.my_drv","vif",input_if);
//     end
//  endmodule
