module sumo_tam_sistem (
    input clk,
    input mz80_on,
    input mz80_sag,
    input mz80_sol,
    input mz80_arka,
    output wire in1,
    output wire in2,
    output wire in3,
    output wire in4
);

// POWER-ON RESET
reg [7:0] reset_sayac = 0;
reg reset_bitti = 0;

always @(posedge clk) begin
    if (!reset_bitti) begin
        if (reset_sayac == 8'hFF)
            reset_bitti <= 1;
        else
            reset_sayac <= reset_sayac + 1;
    end
end

// ==========================================
// YENİ: DİNAMİK PWM (HIZ) KONTROLÜ
// ==========================================
reg [7:0] aktif_hiz = 8'd178; // Başlangıçta %70 hız (178)

reg [7:0] pwm_div = 0;
reg [7:0] pwm_sayac = 0;
wire pwm_out;

always @(posedge clk) begin
    pwm_div <= pwm_div + 1;
    if (pwm_div == 0)
        pwm_sayac <= pwm_sayac + 1;
end

// pwm_out artık sabit bir değere değil, aktif_hiz değişkenine bakıyor
assign pwm_out = (pwm_sayac < aktif_hiz) ? 1'b1 : 1'b0;

// Motor yon registerlari
reg dir1, dir2, dir3, dir4;

// PWM ile yon birlesimi
assign in1 = dir1 & pwm_out;
assign in2 = dir2 & pwm_out;
assign in3 = dir3 & pwm_out;
assign in4 = dir4 & pwm_out;

reg [27:0] sayac;
reg basladi;
reg [1:0] hafiza_yon;

always @(posedge clk) begin
    if (!reset_bitti) begin
        sayac <= 0;
        basladi <= 0;
        hafiza_yon <= 0;
        dir1 <= 0; dir2 <= 0; dir3 <= 0; dir4 <= 0;
        aktif_hiz <= 8'd0; // Reset anında motorlar dursun
    end
    else if (!basladi) begin
        if (sayac < 28'd27_000_000) begin
            sayac <= sayac + 1;
            dir1 <= 0; dir2 <= 0; dir3 <= 0; dir4 <= 0;
        end
        else begin
            basladi <= 1;
        end
    end
    else begin
        // ==========================================
        // RAKİP GÖRÜLDÜ: %100 HIZ (255)
        // ==========================================
        
        // 1. HEDEF ONDE: ILERI SUR
        if (mz80_on == 1'b0) begin
            hafiza_yon <= 3;
            dir1 <= 0; dir2 <= 1; dir3 <= 0; dir4 <= 1;
            aktif_hiz <= 8'd255; // Tam Güç!
        end
        
        // 2. HEDEF SAGDA: SAGA DON
        else if (mz80_sag == 1'b0) begin
            hafiza_yon <= 1;
            dir1 <= 0; dir2 <= 1; dir3 <= 1; dir4 <= 0;
            aktif_hiz <= 8'd255; // Tam Güç!
        end
        
        // 3. HEDEF SOLDA: SOLA DON
        else if (mz80_sol == 1'b0) begin
            hafiza_yon <= 2;
            dir1 <= 1; dir2 <= 0; dir3 <= 0; dir4 <= 1;
            aktif_hiz <= 8'd255; // Tam Güç!
        end
        
        // mz80_arka KULLANILMIYOR (yer algiliyor)
        
        // ==========================================
        // HEDEF KAYBOLDU: %70 HIZ (178) İLE ARAMA
        // ==========================================
        else begin
            aktif_hiz <= 8'd178; // Rakip yokken hızı %70'e düşür
            
            if (hafiza_yon == 3) begin
                // Son: ONDE idi, DUZ GITMEYE DEVAM ET
                dir1 <= 0; dir2 <= 1; dir3 <= 0; dir4 <= 1;
            end
            else if (hafiza_yon == 1) begin
                // Son: SAGDA idi, SAGA DONMEYE DEVAM ET
                dir1 <= 0; dir2 <= 1; dir3 <= 1; dir4 <= 0;
            end
            else if (hafiza_yon == 2) begin
                // Son: SOLDA idi, SOLA DONMEYE DEVAM ET
                dir1 <= 1; dir2 <= 0; dir3 <= 0; dir4 <= 1;
            end
            else begin
                // STANDART ARAMA: Kendi etrafinda don
                dir1 <= 1; dir2 <= 0; dir3 <= 0; dir4 <= 1;
            end
        end
    end
end

endmodule