// 3-to-1 multiplexer (select = 0, 1, 2) - used for the final write-back "sel" mux
module mux3 #(parameter WIDTH = 32) (
    input      [WIDTH-1:0] d0,
    input      [WIDTH-1:0] d1,
    input      [WIDTH-1:0] d2,
    input      [1:0]       s,
    output reg [WIDTH-1:0] y
);
    always @(*) begin
        case (s)
            2'd0:    y = d0;
            2'd1:    y = d1;
            2'd2:    y = d2;
            default: y = d0;
        endcase
    end
endmodule
