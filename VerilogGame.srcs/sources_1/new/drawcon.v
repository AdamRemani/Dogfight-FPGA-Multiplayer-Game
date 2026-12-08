`timescale 1ns / 1ps

module drawcon(
    input clk,
    input [10:0] curr_x, curr_y,
    input game_types::game_object_t objects [0:game_types::block_num-1],
    output [3:0] draw_r, draw_g, draw_b
    );
        
    import game_types::*;    
    
    //Sprite wires
    //Plane
    logic [13:0] plane_address;
    wire [11:0] plane_colour;
    
    //Background
    logic [16:0] background_address;
    wire [11:0] background_colour;
    
    //Bullets
    logic [11:0] bullet_address;
    wire [11:0] bullet_colour;
    
    //Sprite Initalisation
        
        //Plane
        plane_rom plane_rom_inst (
          .clka(clk),    // input wire clka
          .addra(plane_address),  // input wire [13 : 0] addra
          .douta(plane_colour)  // output wire [11 : 0] douta
        );

        //Background
        background_rom background_rom_inst (
      .clka(clk),    // input wire clka
      .addra(background_address),  // input wire [16 : 0] addra
      .douta(background_colour)  // output wire [11 : 0] douta
    );
    
        bullet_rom bullet_rom_inst (
      .clka(clk),    // input wire clka
      .addra(bullet_address),  // input wire [11 : 0] addra
      .douta(bullet_colour)  // output wire [11 : 0] douta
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
        plane_address = 14'd0;
        bullet_address = 12'd0;
        background_address = (curr_y / 4) * 360 + (curr_x / 4); 
        
        colour = background_colour;

    for (int i = 0; i < block_num; i++) begin
        if (objects[i].active && 
        block(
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
                
                //Plane
                4'd1: begin
                    if (objects[i].flipped) begin
                        plane_address = (99 - (curr_y - objects[i].y)) * 100 + (99 - (curr_x - objects[i].x));
                    end
                    else begin                  
                        plane_address = (curr_y - objects[i].y) * 100 + (curr_x - objects[i].x);
                    end
                     if (plane_colour != 12'h000) begin
                        colour = plane_colour;
                    end
                end  
                
                //Bullet
                4'd2: begin
                    if (objects[i].flipped) begin
                        bullet_address = (38 - (curr_y - objects[i].y)) * 57 + (56 - (curr_x - objects[i].x));
                    end
                    else begin 
                        bullet_address = (curr_y - objects[i].y) * 57 + (curr_x - objects[i].x);
                    end
                        if (bullet_colour != 12'h000) begin
                            colour = bullet_colour;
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
