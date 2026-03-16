import math

N = 4096
WIDTH = 24

# Biên độ của số có dấu 24-bit
MAX_AMP = (1 << (WIDTH - 1)) - 1  #  8388607
MIN_AMP = -(1 << (WIDTH - 1))     # -8388608

def create_wave_mif(filename, wave_type):
    with open(filename, "w") as f:
        f.write(f"DEPTH = {N};\nWIDTH = {WIDTH};\nADDRESS_RADIX = DEC;\nDATA_RADIX = HEX;\nCONTENT BEGIN\n")
        
        for i in range(N):
            p = i / N  # Tính chu kỳ theo tỷ lệ phần trăm (0.0 đến 1.0)
            
            # 1. Sóng vuông (Square): Nửa chu kỳ dương, nửa chu kỳ âm
            if wave_type == "square":
                val = MAX_AMP if p < 0.5 else MIN_AMP
                
            # 2. Sóng răng cưa (Sawtooth): Tăng dần từ MIN_AMP lên MAX_AMP
            elif wave_type == "sawtooth":
                val = int(MIN_AMP + p * (MAX_AMP - MIN_AMP))
                
            # 3. Sóng tam giác (Triangle): Điểm 0 -> Cực đại -> Điểm 0 -> Cực tiểu -> Điểm 0
            elif wave_type == "triangle":
                if p < 0.25:
                    val = int(p * 4 * MAX_AMP)
                elif p < 0.75:
                    val = int(MAX_AMP - (p - 0.25) * 4 * MAX_AMP)
                else:
                    val = int(MIN_AMP + (p - 0.75) * 4 * MAX_AMP)

            # Phép TOÁN AND (& 0xFFFFFF) tự động chuyển số âm sang mã bù 2 chuẩn 24-bit
            val_signed = int(val) & 0xFFFFFF
            
            # Ghi vào file dưới dạng HEX 6 ký tự
            f.write(f"\t{i}\t:\t{val_signed:06X};\n")
            
        f.write("END;\n")

# Chạy hàm để tạo 3 file mới
create_wave_mif("square_signed.mif", "square")
create_wave_mif("sawtooth_signed.mif", "sawtooth")
create_wave_mif("triangle_signed.mif", "triangle")

print("Đã tạo xong 3 file MIF có dấu (Signed - Bù 2)!")