`timescale 1ns / 1ps

module drawcon(
    input [10:0] curr_x, curr_y,
    input game_types::game_object_t objects [0:game_types::block_num-1],
    output [3:0] draw_r, draw_g, draw_b
    );
        
    import game_types::*;    
        
    //Function Block - returns true if curr_x and curr_y are currently inside a defined block
    function block;
        input [10:0] x, y, blk_x, blk_y, blk_width, blk_height;
        begin 
            block = ((x < blk_x + blk_width) && 
                          (x >= blk_x) && 
                          (y < blk_y + blk_height) &&
                           (y >= blk_y));  
        end 
        endfunction
    
    logic [11:0] colour;
    
    //Iterates through each coordinate
    //If block = true, pass the colour of that object to the VGA controller
    always_comb begin
        colour = 12'h000;

    for (int i = 0; i < block_num; i++) begin
        if (block(
            curr_x,
            curr_y,
            objects[i].x,
            objects[i].y,
            objects[i].width,
            objects[i].height
        )) begin
            colour = objects[i].colour;
        end
    end
end
    
    //pass colour to VGA
    assign {draw_r, draw_g, draw_b} = colour;
    
    
endmodule
