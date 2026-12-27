module reset_sync(
    input clk, rst_n,
    output sync_rst_n
);

    // ASYNC_REG is a tool depended attribute. It tells tool its synchroniser structure.
    // Place these FF together, which will minimise delay between flops and improve resolution time and MTBF
    (* ASYNC_REG = "TRUE" *) logic ff1_q;
    (* ASYNC_REG = "TRUE" *) logic ff2_q;

    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            ff1_q <= 1'b0;
            ff2_q <= 1'b0;
        end
        else begin
            ff1_q <= 1'b1;
            ff2_q <= ff1_q;
        end
    end

    assign sync_rst_n = ff2_q;

endmodule