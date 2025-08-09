module MuxFF #( parameter RSTTYPE = "SYNC", parameter WIDTH = 18)
(
    input wire [WIDTH-1:0]  in,
    input wire clk,
    input wire CE,
    input wire rst,
    input wire enable,
    output wire [WIDTH-1:0] out
);
reg [WIDTH-1:0]  out_reg;
generate
    if(RSTTYPE == "SYNC")
    begin
        always @(posedge clk) 
        begin
            if(rst)
                out_reg <= {WIDTH{1'b0}};
            else if(CE)
                out_reg <= in;   
        end
    assign out = (enable == 1'b1) ? out_reg : in ;
    end
    if (RSTTYPE == "ASYNC")
    begin
        always @(posedge clk or posedge rst) 
        begin
            if(rst)
                out_reg <= {WIDTH{1'b0}};
            else if (CE)
                out_reg <= in;   
        end
    assign out = (enable == 1'b1) ? out_reg : in ;
    end
endgenerate
endmodule