`timescale 1ns/1ps

// Fixed-width wrapper for the 4 x 4 combinational array.
module multiplier (
    input  logic [3:0] i_X, i_Y,
    output logic [7:0] o_P,
    input  logic       clk, rst_n
);
    logic [3:0] x_q, y_q;
    logic [7:0] product;

    multiplier_comb array_core (.i_X(x_q), .i_Y(y_q), .o_P(product));

    // On each clock edge, return the product of the previous input pair.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x_q <= '0;
            y_q <= '0;
            o_P <= '0;
        end else begin
            x_q <= i_X;
            y_q <= i_Y;
            o_P <= product;
        end
    end
endmodule
