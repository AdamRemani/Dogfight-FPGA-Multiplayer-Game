`timescale 1ns / 1ps

module drawcon(
    input clk,
    input [10:0] curr_x, curr_y,
    input game_types::game_object_t objects [0:game_types::block_num-1],
    output [3:0] draw_r, draw_g, draw_b
    );
        
    import game_types::*;    
    
    //Sprite Generation
    logic [13:0] sprite_address;
    wire [11:0] sprite_colour;
    
    sprite_rom sprite_rom_inst (
    .clka(clk),
    .addra(sprite_address),
    .douta(sprite_colour)
    );
    
    
        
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
        sprite_address = 14'd0;
        
    for (int i = 0; i < block_num; i++) begin
        if (block(
            curr_x,
            curr_y,
            objects[i].x,
            objects[i].y,
            objects[i].width,
            objects[i].height
        )) begin
            if (objects[i].sprite) begin
                 sprite_address = (curr_y - objects[i].y) * 100 + (curr_x - objects[i].x);
                 colour = sprite_colour;
            end 
        else begin
        colour = objects[i].colour;
        end
      end
    end
end
    
    //pass colour to VGA
    assign {draw_r, draw_g, draw_b} = colour;
    
    
endmodule
