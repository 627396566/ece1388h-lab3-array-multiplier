`timescale 1ns/1ps

// This array implements the fixed 4-bit case.
module multiplier_comb (
    input  wire [3:0] i_X, i_Y,
    output wire [7:0] o_P
);

// Generate four rows of partial products.
wire [3:0] pp0;
wire [3:0] pp1;
wire [3:0] pp2;
wire [3:0] pp3;

assign pp0 = {4{i_X[0]}} & i_Y;
assign pp1 = {4{i_X[1]}} & i_Y;
assign pp2 = {4{i_X[2]}} & i_Y;
assign pp3 = {4{i_X[3]}} & i_Y;

// First carry-save row: combine overlapping partial products.
wire [3:0] s1;
wire [2:0] c1;

half_adder u_ha10 (
    .a(pp0[1]), .b(pp1[0]),
    .sum(s1[0]), .carry(c1[0])
);

half_adder u_ha11 (
    .a(pp0[2]), .b(pp1[1]),
    .sum(s1[1]), .carry(c1[1])
);

half_adder u_ha12 (
    .a(pp0[3]), .b(pp1[2]),
    .sum(s1[2]), .carry(c1[2])
);

// The highest bit has no overlapping input in this row.
assign s1[3] = pp1[3];

// Second carry-save row: include pp2.
wire [3:0] s2;
wire [2:0] c2;

full_adder u_fa20 (
    .a(pp2[0]), .b(s1[1]), .cin(c1[0]),
    .sum(s2[0]), .carry(c2[0])
);

full_adder u_fa21 (
    .a(pp2[1]), .b(s1[2]), .cin(c1[1]),
    .sum(s2[1]), .carry(c2[1])
);

full_adder u_fa22 (
    .a(pp2[2]), .b(s1[3]), .cin(c1[2]),
    .sum(s2[2]), .carry(c2[2])
);

// Pass the highest partial-product bit to the next row.
assign s2[3] = pp2[3];

// Third carry-save row: include pp3.
wire [3:0] s3;
wire [2:0] c3;

full_adder u_fa30 (
    .a(pp3[0]), .b(s2[1]), .cin(c2[0]),
    .sum(s3[0]), .carry(c3[0])
);

full_adder u_fa31 (
    .a(pp3[1]), .b(s2[2]), .cin(c2[1]),
    .sum(s3[1]), .carry(c3[1])
);

full_adder u_fa32 (
    .a(pp3[2]), .b(s2[3]), .cin(c2[2]),
    .sum(s3[2]), .carry(c3[2])
);

assign s3[3] = pp3[3];

// The lower four product bits are already resolved.
assign o_P[0] = pp0[0];
assign o_P[1] = s1[0];
assign o_P[2] = s2[0];
assign o_P[3] = s3[0];

// Final ripple-carry adder.
wire carry4;
wire carry5;

half_adder u_ha40 (
    .a(s3[1]), .b(c3[0]),
    .sum(o_P[4]), .carry(carry4)
);

full_adder u_fa50 (
    .a(s3[2]), .b(c3[1]), .cin(carry4),
    .sum(o_P[5]), .carry(carry5)
);

full_adder u_fa60 (
    .a(s3[3]), .b(c3[2]), .cin(carry5),
    .sum(o_P[6]), .carry(o_P[7])
);

endmodule

// Half adder: add two bits of the same weight.
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule


// Full adder: add three bits of the same weight.
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire carry
);
    assign sum   = a ^ b ^ cin;
    assign carry = (a & b) | (a & cin) | (b & cin);
endmodule
