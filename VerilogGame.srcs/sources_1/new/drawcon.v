`timescale 1ns / 1ps
`include "game_types.vh"

module drawcon(
    input clk,
    input [10:0] curr_x, curr_y,
    input [`BLOCK_NUM*`OBJECT_WIDTH-1:0] objects_bus,
    output [3:0] draw_r, draw_g, draw_b
    );

    reg [`OBJECT_WIDTH-1:0] objects [0:`BLOCK_NUM-1];

    integer i, g;

    //Unpack objects
    always @* begin
        for (g = 0; g < `BLOCK_NUM; g = g+1) begin
            objects[g] = objects_bus[g*`OBJECT_WIDTH +: `OBJECT_WIDTH];
        end
    end

    //Sprite wires
    //Plane
    reg [13:0] plane_address;
    wire [11:0] plane_colour;

    //Background
    reg [16:0] background_address;
    wire [11:0] background_colour;

    //Bullets
    reg [11:0] bullet_address;
    wire [11:0] bullet_colour;

    //Sprite Initialisation

    //Plane
    plane_rom plane_rom_inst (
        .clka(clk),
        .addra(plane_address),
        .douta(plane_colour)
    );

    //Background
    background_rom background_rom_inst (
        .clka(clk),
        .addra(background_address),
        .douta(background_colour)
    );

    //Bullet
    bullet_rom bullet_rom_inst (
        .clka(clk),
        .addra(bullet_address),
        .douta(bullet_colour)
    );

    //Function Block - returns true if curr_x and curr_y
    //are currently inside a defined block
    function block;
        input [10:0] x, y, blk_x, blk_y, blk_width, blk_height;
        begin
            block = ((x < blk_x + blk_width) &&
                     (x >= blk_x) &&
                     (y < blk_y + blk_height) &&
                     (y >= blk_y));
        end
    endfunction

    reg [11:0] colour;

    //Iterates through each coordinate
    //If block = true, pass the colour of that object to the VGA controller
    always @* begin

        //Initialise background and sprite addresses
        plane_address = 14'd0;
        bullet_address = 12'd0;
        background_address = (curr_y / 4) * 360 + (curr_x / 4);

        colour = background_colour;

        for (i = 0; i < `BLOCK_NUM; i = i+1) begin

            if (objects[i][`OBJ_ACTIVE] &&
                block(
                    curr_x,
                    curr_y,
                    objects[i][`OBJ_X],
                    objects[i][`OBJ_Y],
                    objects[i][`OBJ_WIDTH],
                    objects[i][`OBJ_HEIGHT]
                )) begin

                case (objects[i][`OBJ_SPRITE_ID])

                    //Obstacle / Rectangle
                    4'd0: begin
                        colour = objects[i][`OBJ_COLOUR];
                    end

                    //Plane
                    4'd1: begin

                        if (objects[i][`OBJ_FLIPPED]) begin
                            plane_address =
                                (99 - (curr_y - objects[i][`OBJ_Y])) * 100
                                + (99 - (curr_x - objects[i][`OBJ_X]));
                        end
                        else begin
                            plane_address =
                                (curr_y - objects[i][`OBJ_Y]) * 100
                                + (curr_x - objects[i][`OBJ_X]);
                        end

                        if (plane_colour != 12'h000) begin
                            colour = plane_colour;
                        end
                    end

                    //Bullet
                    4'd2: begin

                        if (objects[i][`OBJ_FLIPPED]) begin
                            bullet_address =
                                (38 - (curr_y - objects[i][`OBJ_Y])) * 57
                                + (56 - (curr_x - objects[i][`OBJ_X]));
                        end
                        else begin
                            bullet_address =
                                (curr_y - objects[i][`OBJ_Y]) * 57
                                + (curr_x - objects[i][`OBJ_X]);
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

    //Pass colour to VGA
    assign {draw_r, draw_g, draw_b} = colour;

endmodule