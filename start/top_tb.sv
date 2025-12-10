`timescale 1ns/1ps
`include "uvm_macros.svh"
`include "my_if.sv"

import uvm_pkg::*;
`include "my_driver.sv"

module top_tb;

    logic clk;
    logic rst_n;
    // logic [7:0] rxd;
    // logic rx_dv;
    // logic [7:0] txd;
    // logic tx_en;

    my_if input_if(clk,rst_n);
    my_if output_if(clk,rst_n);

    dut my_dut(
        .clk   (clk),
        .rst_n (rst_n),
        .rxd   (input_if.data),
        .rx_dv (input_if.valid),
        .txd   (output_if.data),
        .tx_en (output_if.valid)
    );

    initial begin
        clk = 0;
        forever begin 
            #100 clk = ~clk;
        end
    end
    initial begin
        rst_n = 0;
        #1000;
        rst_n = 1;
    end

    initial begin
       
        run_test("my_env");
    end
    initial begin
        uvm_config_db#(virtual my_if)::set(null,"uvm_test_top.i_agt.drv","vif",input_if);
        uvm_config_db#(int)::set(null,"uvm_test_top","var",100);
        uvm_config_db#(virtual my_if)::set(null,"uvm_test_top.i_agt.mon","vif",input_if);
        uvm_config_db#(virtual my_if)::set(null,"uvm_test_top.o_agt.mon","vif",output_if);
    end
endmodule