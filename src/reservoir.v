module multiplier (
    input  [7:0] a,
    input  [7:0] b,
    output  [7:0] result
);
    wire [15:0] product = a * b;
    assign result = product[15:8];
endmodule

module reservoir #(
    parameter row_size = 4,
    parameter neuron_size = row_size*row_size
)(  
    input clk,
    input rst,
    input [7:0] input_value,
    output [7:0] output_odd,
    output [7:0] output_even
);

    reg [7:0] neuron [0:(neuron_size-1)];
    reg [7:0] input_weight [0:(neuron_size-1)];
    reg [7:0] internal_weight [0:(4*neuron_size-1)];

    reg [2:0] cnt;
    reg [3:0] neuron_cnt;
    wire offset = neuron_cnt[1] + neuron_cnt[3];
    wire [3:0] neuron_id = neuron_cnt[2:0]*2 + offset;

    assign output_odd = neuron[neuron_cnt[2:0]*2];
    assign output_even = neuron[neuron_cnt[2:0]*2+1];

    reg [7:0] a, b;
    wire [7:0] result;
    multiplier mul_inst (
        .a(a),
        .b(b),
        .result(result)
    );

    wire [1:0] right_col = neuron_id[1:0] + 1;
    wire [1:0] left_col = neuron_id[1:0] - 1;
    wire [3:0] right = {neuron_id[3:2], right_col};
    wire [3:0] left = {neuron_id[3:2], left_col};
    wire [3:0] down = neuron_id + row_size;
    wire [3:0] up = neuron_id - row_size;
    wire [6:0] weight_loc = 4*neuron_id+cnt;

    initial begin
        `include "weight_init.vh"
    end

    always @(posedge clk) begin
        if (rst) begin
            integer i;
            for (i = 0; i < neuron_size; i = i + 1) begin
                neuron[i] <= 0;
            end
            cnt <= 0;
            neuron_cnt <= 0;
            a <= 0;
            b <= 0;
        end else begin
            
            case (cnt)
                0: begin
                    a <= neuron[right];
                    b <= internal_weight[weight_loc];              
                end
                1: begin
                    a <= neuron[left];
                    b <= internal_weight[weight_loc];
                    neuron[neuron_id] <= result;
                end
                2: begin
                    a <= neuron[down];
                    b <= internal_weight[weight_loc];
                    neuron[neuron_id] <= neuron[neuron_id] + result;
                end
                3: begin
                    a <= neuron[up];
                    b <= internal_weight[weight_loc];
                    neuron[neuron_id] <= neuron[neuron_id] + result;
                end
                4: begin
                    a <= input_value;
                    b <= input_weight[neuron_id];
                    neuron[neuron_id] <= neuron[neuron_id] + result;
                end
                5: begin
                    neuron[neuron_id] <= neuron[neuron_id] + result;
                end
                6: begin
                    neuron_cnt <= neuron_cnt + 1;
                end
            endcase
            
            if(cnt < 6) begin
                cnt <= cnt + 1;
            end else begin
                cnt <= 0;
            end
        end
    end


endmodule