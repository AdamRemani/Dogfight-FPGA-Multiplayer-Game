`timescale 1ns / 1ps

module drawcon(
    input [10:0] curr_x, curr_y,
    output [3:0] draw_r, draw_g, draw_b
    );
    
    
    //For now lets make an object
    wire [10:0] blk1_x, blk1_y, blk1_width, blk1_height;
    wire [10:0] blk2_x, blk2_y, blk2_width, blk2_height;
    wire blk1_region, blk2_region;
    wire [11:0] blk1_colour, blk2_colour;
    
    //Function Block
    function block;
        input [10:0] x, y, blk_x, blk_y, blk_width, blk_height;
        begin 
            block = ((x <= blk_x + blk_width) && 
                          (x >= blk_x) && 
                          (y <= blk_y + blk_height) &&
                           (y >= blk_y));  
        end 
        endfunction
    
    //block 1
    assign blk1_x = 11'd100;
    assign blk1_y = 11'd100;
    assign blk1_width = 11'd50;
    assign blk1_height = 11'd50;
    assign blk1_colour = 12'd0100_0000_0000;
    
    
    //block 2
    assign blk2_x = 11'd400;
    assign blk2_y = 11'd280;
    assign blk2_width = 11'd40;
    assign blk2_height = 11'd56;
    assign blk2_colour = 12'd0000_0100_0000;

    
    assign blk1_region = block(curr_x, curr_y, blk1_x, blk1_y, blk1_width, blk1_height);
    assign blk2_region = block(curr_x, curr_y, blk2_x, blk2_y, blk2_width, blk2_height);
    
    assign {draw_r, draw_g, draw_b} = 
        blk1_region ? blk1_colour :
        blk2_region ? blk2_colour :
        12'd0000_0000_0000; 
    
endmodule
