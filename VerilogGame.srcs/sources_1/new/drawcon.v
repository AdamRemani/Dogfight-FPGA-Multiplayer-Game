`timescale 1ns / 1ps

module drawcon(
    input clk,
    input [10:0] curr_x, curr_y,
    input game_types::game_object_t objects [0:game_types::block_num-1],
    output [3:0] draw_r, draw_g, draw_b
    );
        
    import game_types::*;    
    
    //Sprite Address Initalisation
    
    //Mario - Test
    logic [13:0] sprite_address;
    wire [11:0] sprite_colour;
    
    //Plane
    logic [13:0] plane_address;
    wire [11:0] plane_colour;
    
    //Background
    logic [16:0] background_address;
    wire [11:0] background_colour;
    
    
    //Sprite Initalisation
        sprite_rom sprite_rom_inst (
        .clka(clk),
        .addra(sprite_address),
        .douta(sprite_colour)
        );
        
        plane_rom plane_rom_inst (
      .clka(clk),    // input wire clka
      .addra(plane_address),  // input wire [13 : 0] addra
      .douta(plane_colour)  // output wire [11 : 0] douta
    );
    
    
        background_rom background_rom_inst (
      .clka(clk),    // input wire clka
      .addra(background_address),  // input wire [16 : 0] addra
      .douta(background_colour)  // output wire [11 : 0] douta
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
        
        //Initialise background and sprite addresses
        sprite_address = 14'd0;
        plane_address = 14'd0;
        background_address = (curr_y / 4) * 360 + (curr_x / 4); 
        
        colour = background_colour;

    for (int i = 0; i < block_num; i++) begin
        if (block(
            curr_x,
            curr_y,
            objects[i].x,
            objects[i].y,
            objects[i].width,
            objects[i].height
        )) begin
            
            case (objects[i].sprite_id)
                //Obstacle / Rectangle

                4'd0: begin
                    colour = objects[i].colour;
                end
                
                //Mario - test image
                4'd1: begin
                    sprite_address = (curr_y - objects[i].y) * 100 + (curr_x - objects[i].x);
                    if (sprite_colour != 12'h000) begin
                        colour = sprite_colour;
                    end
                end
                
                //Plane
                4'd2: begin
                    plane_address = (curr_y - objects[i].y) * 100 + (curr_x - objects[i].x);
                    if (plane_colour != 12'h000) begin
                        colour = plane_colour;
                    end
                end    
                default: begin
                end
            endcase
      end
    end
end
    
    //pass colour to VGA
    assign {draw_r, draw_g, draw_b} = colour;
    
    
endmodule
