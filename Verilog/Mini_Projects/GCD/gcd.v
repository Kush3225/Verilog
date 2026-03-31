module topmodule (
    input clk,
    input [15:0]data_in,
    input start,
    output done
);

    wire LdA, LdB, sel_0, sel_1, sel_2;
    wire less_than, great_than, equal;

    data_path DP(
        .clk(clk),
        .data_in(data_in),
        .LdA(LdA), 
        .LdB(LdB),
        .sel_0(sel_0),
        .sel_1(sel_1),
        .sel_2(sel_2),
        .less_than(less_than),
        .great_than(great_than),
        .equal(equal)
    );

    control_path  CP(
        .clk(clk),
        .start(start),
        .LdA(LdA), 
        .LdB(LdB),
        .sel_0(sel_0),
        .sel_1(sel_1),
        .sel_2(sel_2),
        .less_than(less_than),
        .great_than(great_than),
        .equal(equal),
        .done(done)
    );
    
endmodule

module data_path (
    input clk,
    input [15:0] data_in,
    input LdA,
    input LdB,
    input sel_0,
    input sel_1,
    input sel_2,
    output less_than,
    output great_than,
    output equal
);
    wire [15:0] data;
    wire [15:0] A_out, B_out;
    wire [15:0] X, Y, Z;

    mux2to1 M0(
        .select(sel_0),
        .in0(data_in),
        .in1(Z),
        .out(data)
    );

    load_reg A(
        .clk(clk),
        .data_in(data),
        .load(LdA),
        .data_out(A_out)
    );

    load_reg B(
        .clk(clk),
        .data_in(data),
        .load(LdB),
        .data_out(B_out)
    );

    mux2to1 M1(
        .select(sel_1),
        .in0(A_out),
        .in1(B_out),
        .out(X)
    );

    mux2to1 M2(
        .select(sel_2),
        .in0(A_out),
        .in1(B_out),
        .out(Y)
    );

    Comparator comp(
        .in1(X),
        .in2(Y),
        .less_than(less_than),
        .great_than(great_than),
        .equal(equal)
    );

    subtractor sub(
        .in1(X),
        .in2(Y),
        .out(Z)
    );

endmodule  

module control_path (
    input clk,
    input start,
    input less_than,
    input great_than,
    input equal,
    output sel_0,
    output LdA,
    output LdB,
    output sel_1,
    output sel_2,
    output done
);
    
    parameter S0 = 3'b000, S1 = 3'b001, S2 = 3'b010, S3 = 3'b011, S4 =  3'b100, S5 = 3'b101;
    reg [2:0]state, next_state;

    always @(*) 
        begin
           case (state)
            S0 : next_state = start ? S1 : S0 ;
            S1 : next_state = S2;
            S2 : 
                begin
                    if (less_than) next_state = S3;
                    else  if  (great_than) next_state = S4;
                    else next_state = S5;
                end 
            S3 :
                begin
                    if (less_than) next_state = S3;
                    else  if  (great_than) next_state = S4;
                    else next_state = S5;
                end
            S4 : 
                begin
                    if (less_than) next_state = S3;
                    else  if  (great_than) next_state = S4;
                    else next_state = S5;
                end
            S5 : next_state = S0;
            default: next_state = S0;
           endcase     
        end

    always @(posedge clk) 
        begin
            state <= next_state;
        end

    assign sel_0 = (state == S3) || (state == S4);
    assign LdA = (state == S1);
    assign LdB = (state == S2);
    assign sel_1 = less_than ;
    assign sel_2 = great_than;
    assign done = (state == S5);

endmodule

module load_reg (
    input clk,
    input [15:0]data_in,
    input load,
    output reg[15:0]data_out
);

    always @(posedge clk) 
    begin
        if(load) data_out <= data_in;
    end
    
endmodule

module mux2to1 (
    input select,
    input [15:0]in0,
    input [15:0]in1,
    output [15:0]out
);

    assign out = select ? in1 : in0;

endmodule

module Comparator (
    input [15:0]in1,
    input [15:0]in2,
    output less_than,
    output great_than,
    output equal
);
    
    assign less_than = (in1 < in2);
    assign great_than = (in1 > in2);
    assign equal = in1 == in2;
    
endmodule

module subtractor (
    input [15:0]in1,
    input [15:0]in2,
    output [15:0]out
);

    assign out = in1 - in2;
    
endmodule

//Testbench 

`timescale 1ns/1ps

module tb_topmodule;

    reg clk, start;
    reg [15:0] data_in;
    wire done;

    topmodule DUT(.clk(clk), .data_in(data_in), .start(start), .done(done));

    always #5 clk = ~clk;

    initial begin
        clk = 0; start = 0; data_in = 0;

        // Test 1: GCD(48, 18) = 6
        data_in = 16'd48; start = 1;
        @(negedge clk); start = 0;
        data_in = 16'd18;
        wait(done); $display("Test 1 done (GCD should be 6)");
        @(negedge clk);

        // Test 2: GCD(100, 75) = 25
        data_in = 16'd100; start = 1;
        @(negedge clk); start = 0;
        data_in = 16'd75;
        wait(done); $display("Test 2 done (GCD should be 25)");
        @(negedge clk);

        // Test 3: A == B → GCD(7, 7) = 7
        data_in = 16'd7; start = 1;
        @(negedge clk); start = 0;
        data_in = 16'd7;
        wait(done); $display("Test 3 done (GCD should be 7)");
        @(negedge clk);

        $finish;
    end

endmodule


