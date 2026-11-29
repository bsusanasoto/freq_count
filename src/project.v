/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_freq_counter (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    // ============================================================
    // Parametros
    // ============================================================
    // Reloj: 1 MHz -> ventana 1 ms = 1000 ciclos (cuenta 0..999)
    localparam [9:0] TIMEBASE_MAX = 10'd999;

    // ============================================================
    // 1. Sincronizador de entrada (2 FF)
    //    La senal acondicionada es asincrona respecto a clk.
    // ============================================================
    reg sync0, sync1;
    always @(posedge clk) begin
        if (!rst_n) begin
            sync0 <= 1'b0;
            sync1 <= 1'b0;
        end else begin
            sync0 <= ui_in[0];
            sync1 <= sync0;
        end
    end

    // ============================================================
    // 2. Detector de flanco ascendente
    // ============================================================
    reg sync1_d;
    always @(posedge clk) begin
        if (!rst_n) sync1_d <= 1'b0;
        else        sync1_d <= sync1;
    end
    wire rising_edge = sync1 & ~sync1_d;

    // ============================================================
    // 3. Timebase: contador 10 bits, 0..999 -> tick cada 1 ms
    //    tick = one-shot digital (1 ciclo de reloj)
    // ============================================================
    reg [9:0] timebase;
    wire tick = (timebase == TIMEBASE_MAX);

    always @(posedge clk) begin
        if (!rst_n) begin
            timebase <= 10'd0;
        end else if (ena) begin
            if (tick) timebase <= 10'd0;
            else      timebase <= timebase + 10'd1;
        end
    end

    // ============================================================
    // 4. Contador de eventos: cuenta flancos durante la ventana
    // ============================================================
    reg [7:0] event_count;
    always @(posedge clk) begin
        if (!rst_n) begin
            event_count <= 8'd0;
        end else if (ena) begin
            if (tick)             event_count <= 8'd0;
            else if (rising_edge) event_count <= event_count + 8'd1;
        end
    end

    // ============================================================
    // 5. Registro de salida + strobe
    //    - En tick, latcha el conteo (incluyendo flanco de frontera)
    //    - strobe dura exactamente 1 ciclo
    // ============================================================
    reg [6:0] count_out;
    reg       strobe_out;

    always @(posedge clk) begin
        if (!rst_n) begin
            count_out  <= 7'd0;
            strobe_out <= 1'b0;
        end else if (ena) begin
            if (tick) begin
                // Suma el flanco del mismo ciclo (si existe) antes de resetear
                count_out  <= event_count[6:0] + {6'd0, rising_edge};
                strobe_out <= 1'b1;
            end else begin
                strobe_out <= 1'b0;
            end
        end
    end

    // ============================================================
    // 6. Salidas
    // ============================================================
    assign uo_out[6:0] = count_out;
    assign uo_out[7]   = strobe_out;

    // ============================================================
    // 7. I/O no usado
    // ============================================================
    assign uio_out = 8'h00;
    assign uio_oe  = 8'h00;

    // Tie-off de entradas no usadas (evita warnings de sintesis)
    wire _unused = &{1'b0, ui_in[7:1], uio_in, 1'b0};

endmodule
