
//module MatrixMult (
//    input logic [31: 0] mat_a[7: 0],
//    input logic [31: 0] mat_b[7: 0],
//    output logic [31: 0] mat_c[3: 0]
//);

//    always_comb begin
//        mat_c[0] = mat_a[0] * mat_b[0] + mat_a[1] * mat_b[1] + mat_a[2] * mat_b[2] + mat_a[3] * mat_b[3];
//        mat_c[1] = mat_a[0] * mat_b[4] + mat_a[1] * mat_b[5] + mat_a[2] * mat_b[6] + mat_a[3] * mat_b[7];
//        mat_c[2] = mat_a[4] * mat_b[0] + mat_a[5] * mat_b[1] + mat_a[6] * mat_b[2] + mat_a[7] * mat_b[3];
//        mat_c[3] = mat_a[4] * mat_b[4] + mat_a[5] * mat_b[5] + mat_a[6] * mat_b[6] + mat_a[7] * mat_b[7]; 
//    end

//endmodule




//module MatrixMult (
//    input  logic [31:0] mat_a [7:0],
//    input  logic [31:0] mat_b [7:0],
//    output logic [31:0] mat_c [3:0],
//    input  logic clk,
//    input  logic rst_i
//);

//    localparam int CSTEPS = 5;

//    logic [2:0] counter;

//    logic [31:0] stage0 [3:0];
//    logic [31:0] stage1 [3:0]; 

//    always_comb begin
//        for (int i = 0; i < 4; i++)
//            stage0[i] = '0;

//        case (counter)
//            3'd0: begin
//                stage0[0] = mat_a[0] * mat_b[0];
//                stage0[1] = mat_a[0] * mat_b[4];
//                stage0[2] = mat_a[4] * mat_b[0];
//                stage0[3] = mat_a[4] * mat_b[4];
//            end

//            3'd1: begin
//                stage0[0] = mat_a[1] * mat_b[1];
//                stage0[1] = mat_a[1] * mat_b[5];
//                stage0[2] = mat_a[5] * mat_b[1];
//                stage0[3] = mat_a[5] * mat_b[5];
//            end

//            3'd2: begin
//                stage0[0] = mat_a[2] * mat_b[2];
//                stage0[1] = mat_a[2] * mat_b[6];
//                stage0[2] = mat_a[6] * mat_b[2];
//                stage0[3] = mat_a[6] * mat_b[6];
//            end

//            3'd3: begin
//                stage0[0] = mat_a[3] * mat_b[3];
//                stage0[1] = mat_a[3] * mat_b[7];
//                stage0[2] = mat_a[7] * mat_b[3];
//                stage0[3] = mat_a[7] * mat_b[7];
//            end

//            default: begin
//            end
//        endcase
//    end

//    always_ff @(posedge clk) begin
//        if (rst_i) begin
//            counter <= '0;

//            for (int i = 0; i < 4; i++) begin
//                stage1[i] <= '0;
//                mat_c[i]  <= '0;
//            end
//        end
//        else begin
//            if (counter == CSTEPS - 1)
//                counter <= '0;
//            else
//                counter <= counter + 1'b1;

//            case (counter)
//                3'd0: begin
//                    for (int i = 0; i < 4; i++)
//                        stage1[i] <= stage0[i];
//                end

//                3'd1, 3'd2, 3'd3: begin
//                    for (int i = 0; i < 4; i++)
//                        stage1[i] <= stage1[i] + stage0[i];
//                end

//                3'd4: begin
//                    for (int i = 0; i < 4; i++)
//                        mat_c[i] <= stage1[i];
//                end

//                default: ;
//            endcase
//        end
//    end

//endmodule




module MatrixMult (
    input  logic [31:0] mat_a [7:0],
    input  logic [31:0] mat_b [7:0],
    output logic [31:0] mat_c [3:0],
    input  logic clk,
    input  logic rst_i
);

    logic [31:0] prod [0:3][0:3];
    logic [31:0] sum_pair [0:3][0:1];

    always_ff @(posedge clk) begin
        if (rst_i) begin
            for (int i = 0; i < 4; i++) begin
                mat_c[i] <= '0;

                for (int k = 0; k < 4; k++)
                    prod[i][k] <= '0;

                for (int k = 0; k < 2; k++)
                    sum_pair[i][k] <= '0;
            end
        end
        else begin

            for (int r = 0; r < 2; r++) begin
                for (int c = 0; c < 2; c++) begin
                    for (int k = 0; k < 4; k++) begin
                        prod[2*r+c][k] <= mat_a[4*r+k] * mat_b[4*c+k];
                    end
                end
            end

            for (int i = 0; i < 4; i++) begin
                sum_pair[i][0] <= prod[i][0] + prod[i][1];
                sum_pair[i][1] <= prod[i][2] + prod[i][3];
            end

            for (int i = 0; i < 4; i++) begin
                mat_c[i] <= sum_pair[i][0] + sum_pair[i][1];
            end

        end
    end

endmodule



