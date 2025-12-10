interface my_if(
    input logic clk,
    input logic rst_n
);
    logic [7:0] data;
    logic       valid;
endinterface: my_if
