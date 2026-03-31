
module Top_module (
    input clk, 
    input [15:0]data_in,
    input start,
    output done
);

    wire LdA, LdB, LdP, decB, clrP, eqz;

    Control_Path CP(clk, eqz, start, LdA, LdB, LdP, clrP, decB, done);
    data_path DP(LdA, LdB, LdP, clrP, data_in, decB, clk, eqz);
    
endmodule


module data_path ( 
    input LdA, 
    input LdB,
    input LdP,
    input clrP,
    input [15:0]data_in,
    input decB,
    input clk,
    output eqz
);

    wire [15:0]X, Y,  Z, Bout;

    regA A(data_in, LdA, clk, X);
    regP P(Z, LdP, clrP, clk, Y);
    regB B(data_in, LdB, decB, clk, Bout);
    Comparator comp(Bout, eqz);
    FA Adder(X, Y,  Z);
    
endmodule

module Control_Path (
    input clk,
    input eqz,
    input start, 
    output LdA,
    output LdB,
    output LdP,
    output clrP,
    output decB,
    output done
);

    reg [2:0]state, next_state;
    parameter S0 = 3'b000, S1 = 3'b001, S2 = 3'b010, S3 = 3'b011, S4 = 3'b100;

    always @(*)
        begin

            case(state)
            S0 : next_state = start ? S1 : S0;
            S1 : next_state = S2;
            S2 : next_state = S3;
            S3 : next_state = eqz ? S4 : S3;
            S4 : next_state = S0;
            default : next_state = S0;
            endcase
        
        end
    
    always @(posedge clk) 
        begin
            
            state <= next_state;

        end

    assign LdA = state == S1;
    assign clrP = state == S1;
    assign LdB = state == S2;
    assign LdP = (state == S3 && !eqz);
    assign decB = (state == S3) && !eqz;
    assign done = state == S4;


endmodule

module regA (
    input [15:0]din,
    input load,
    input clk,
    output reg [15:0]dout
);
    
    always @(posedge clk)
        begin
            if (load) dout <= din;
        end

endmodule

module regP (
    input [15:0]din,
    input load,
    input clear,
    input clk,
    output reg [15:0]dout
);

    always @(posedge clk)
        begin
            if (clear) dout <= 16'b0;
            else if (load) dout <= din;
        end
    
endmodule

module regB (
    input [15:0]din,
    input load,
    input downcount,
    input clk,
    output reg [15:0]out
);
    
    always @(posedge clk)
        begin
            if (load) out <= din;
            else if (downcount) out <= out - 1;
        end

endmodule

module Comparator (
    input [15:0]din,
    output out
);

    assign out = (din == 0);
    
endmodule

module FA (
    input [15:0]in1,
    input [15:0]in2,
    output [15:0]sum
);
    
    assign sum = in1 + in2 ;

endmodule

module tb;
    reg clk, start;
    reg [15:0] data_in;
    wire done;
    
    Top_module uut(clk, data_in, start, done);
    
    initial clk = 0;
    always begin
        #5 clk = ~clk;
        $display("State= %b, At time = %t", uut.CP.state, $time); 
    end
    
    initial begin       
        // 3 x 4 = 12
        data_in = 16'd3;
        start = 1;
        #20;
        start = 0;
        #10;
        data_in = 16'd4;
        #10;
        wait(done);
        $display("Result = %d", uut.DP.P.dout);
        $finish;
    end
endmodule
