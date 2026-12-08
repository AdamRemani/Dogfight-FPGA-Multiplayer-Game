`timescale 1ns / 1ps

module drawcon(
    input [10:0] curr_x, curr_y,
    input [10:0] player_x, player_y,
    input [10:0] player_width, player_height,
    output [3:0] draw_r, draw_g, draw_b
    );
    
    //Amount of game objects
    localparam num_block = 2;
        
    //Array of objects
    wire [10:0] blk_x [0:num_block-1];
    wire [10:0] blk_y [0:num_block-1];
    wire [10:0] blk_width [0:num_block-1];
    wire [10:0] blk_height [0:num_block-1];
    wire [11:0] blk_colour [0:num_block-1];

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
    assign blk_x[0] = player_x;
    assign blk_y[0] = player_y;
    assign blk_width[0] = player_width;
    assign blk_height[0] = player_height;
    assign blk_colour[0] = 12'b0100_0000_0000;
    
    
    //block 2
    assign blk_x[1] = 11'd400;
    assign blk_y[1] = 11'd280;
    assign blk_width[1] = 11'd40;
    assign blk_height[1] = 11'd56;
    assign blk_colour[1] = 12'b0000_0100_0000;

      
    integer i;
    reg[11:0] colour; 
    
    //Iterate through array, and if block region is true, dispaly its colour
    always @* begin
    colour = 12'b0000_0000_0000;
    for (i = 0; i < num_block; i = i+1) begin
            if (block(curr_x, curr_y, blk_x[i], blk_y[i], blk_width[i], blk_height[i])) begin   
            colour = blk_colour[i];
        end
    end  
   end
    
    //pass colour to VGA
    assign {draw_r, draw_g, draw_b} = colour;
    
endmodule
