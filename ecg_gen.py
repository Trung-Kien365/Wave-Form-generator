import math
import random

N = 4096
WIDTH = 24

# Cấu hình biên độ cho 24-bit có dấu (bù 2)
MAX_AMP = (1 << (WIDTH - 1)) - 1  #  8388607
MIN_AMP = -(1 << (WIDTH - 1))     # -8388608
A = 8000000        # Biên độ hoạt động

def gaussian(x, mu, sigma, h):
    return h * math.exp(-((x - mu)**2) / (2 * sigma**2))

def asymmetric_gaussian(x, mu, sigma_left, sigma_right, h):
    if x < mu:
        return h * math.exp(-((x - mu)**2) / (2 * sigma_left**2))
    else:
        return h * math.exp(-((x - mu)**2) / (2 * sigma_right**2))

# Tâm của 3 nhịp tim
beat_centers = [int(0.15 * N), int(0.50 * N), int(0.80 * N)]

with open("ecg_signed_lut.mif", "w") as f:
    f.write(f"DEPTH = {N};\nWIDTH = {WIDTH};\nADDRESS_RADIX = DEC;\nDATA_RADIX = HEX;\nCONTENT BEGIN\n")
    
    for i in range(N):
        # 1. Đường nền hô hấp
        baseline = 0.05 * A * math.sin(2 * math.pi * i / N)
        
        # 2. Nhiễu cơ bắp EMG
        muscle = random.uniform(-0.015 * A, 0.015 * A)
        
        p = q = r = s = t = artifact = 0
        
        # ==========================================
        # NHỊP 1: BÌNH THƯỜNG
        # ==========================================
        c1 = beat_centers[0]
        p += gaussian(i, c1 - 0.08*N, 0.015*N, 0.10*A)
        q += gaussian(i, c1 - 0.02*N, 0.005*N, -0.12*A)
        r += gaussian(i, c1,          0.008*N, 0.95*A)
        s += gaussian(i, c1 + 0.02*N, 0.006*N, -0.22*A)
        t += asymmetric_gaussian(i, c1 + 0.12*N, 0.03*N, 0.015*N, 0.3*A)
        
        # ==========================================
        # NHỊP 2: BÌNH THƯỜNG KÈM NHIỄU CHUYỂN ĐỘNG
        # ==========================================
        c2 = beat_centers[1]
        p += gaussian(i, c2 - 0.08*N, 0.015*N, 0.10*A)
        q += gaussian(i, c2 - 0.02*N, 0.005*N, -0.12*A)
        r += gaussian(i, c2,          0.008*N, 0.95*A)
        s += gaussian(i, c2 + 0.02*N, 0.006*N, -0.22*A)
        t += asymmetric_gaussian(i, c2 + 0.12*N, 0.03*N, 0.015*N, 0.3*A)
        
        if c2 < i < c2 + 0.15*N:
            artifact = 0.2 * A * math.sin(2 * math.pi * (i-c2) / (0.05*N)) * math.exp(-((i-c2)**2)/(2*(0.04*N)**2))
        
        # ==========================================
        # NHỊP 3: LỖI NGOẠI TÂM THU THẤT (PVC)
        # ==========================================
        c3 = beat_centers[2]
        r += gaussian(i, c3,          0.025*N, 1.1*A)
        s += gaussian(i, c3 + 0.04*N, 0.020*N, -0.5*A)
        t += asymmetric_gaussian(i, c3 + 0.13*N, 0.04*N, 0.02*N, -0.4*A)
        
        # ------------------------------------------
        # TỔNG HỢP (Loại bỏ MID_VAL để sóng dao động quanh 0)
        # ------------------------------------------
        val = int(p + q + r + s + t + baseline + muscle + artifact)

        # Cắt gọt (Clipping) trong dải bù 2
        if val > MAX_AMP: val = MAX_AMP
        if val < MIN_AMP: val = MIN_AMP

        # Chuyển đổi thành dạng HEX bù 2 (24-bit)
        val_signed = val & 0xFFFFFF
        f.write(f"\t{i}\t:\t{val_signed:06X};\n")
        
    f.write("END;\n")

print("Đã tạo xong file ecg_signed_lut.mif (Signed 24-bit)!")