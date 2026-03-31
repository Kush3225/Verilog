module top_module(
    input clk,
    input reset,
    input ena,
    output reg pm,
    output reg [7:0] hh,
    output reg [7:0] mm,
    output reg [7:0] ss); 
    
    wire enas, enam1, enam2, enah;
    
    bcd_counter s1(clk, reset, ena,    ss[3:0]);
    short_counter s2(clk, reset, enas, ss[7:4]);
    
    bcd_counter m1(clk, reset, enam1,   mm[3:0]);
    short_counter m2(clk, reset, enam2, mm[7:4]);
    
    hour_hand h(clk, reset, enah, hh[7:0]);
    
    assign enas  = ena & (ss[3:0] == 4'd9);
    assign enam1 = ena & (ss[3:0] == 4'd9) & (ss[7:4] == 4'd5);
    assign enam2 = ena & (ss[3:0] == 4'd9) & (ss[7:4] == 4'd5) & (mm[3:0] == 4'd9);
    assign enah  = ena & (ss[3:0] == 4'd9) & (ss[7:4] == 4'd5) & (mm[3:0] == 4'd9) & (mm[7:4] == 4'd5);
    
    always @(posedge clk) begin
        if (reset) pm <= 0;
        else if (enah && hh == 8'h11) pm <= ~pm;
    end
    
endmodule

module bcd_counter(
    input clk,
    input reset, 
    input ena, 
    output reg [3:0] digit);
    
    always @(posedge clk) begin
        if (reset)
            digit <= 4'd0;
        else if (ena) begin
            if (digit == 4'd9)
                digit <= 4'd0;
            else
                digit <= digit + 1'b1;
        end
    end
endmodule

module short_counter(
    input clk,
    input reset,
    input ena,
    output reg [3:0] digit);
    
    always @(posedge clk) begin
        if (reset)
            digit <= 4'd0;
        else if (ena) begin
            if (digit == 4'd5)
                digit <= 4'd0;
            else
                digit <= digit + 1'b1;
        end
    end
endmodule

module hour_hand(
    input clk,
    input reset,
    input ena,
    output reg [7:0] digits);
    
    always @(posedge clk) begin
        if (reset)
            digits <= 8'h12;
        else if (ena) begin
            if (digits == 8'h09)
                digits <= 8'h10;
            else if (digits == 8'h12)
                digits <= 8'h01;
            else
                digits <= digits + 1'b1;
        end
    end
endmodule