import math

DEPTH = 4096  # 12-bit pha x
WIDTH = 24    # 24-bit dữ liệu y (bù 2)

# Biên độ lớn nhất của số có dấu 24-bit: 2^23 - 1
AMPLITUDE = (1 << (WIDTH - 1)) - 1  

with open("sine_signed.mif", "w") as f:
    f.write(f"WIDTH={WIDTH};\nDEPTH={DEPTH};\n")
    # Khuyên dùng HEX để Quartus đọc chính xác từng bit bù 2
    f.write("ADDRESS_RADIX=UNS;\nDATA_RADIX=HEX;\nCONTENT BEGIN\n")
    
    for x in range(DEPTH):
        # 1. Tính giá trị sine dao động từ -AMPLITUDE đến +AMPLITUDE
        sine_val = math.sin(2 * math.pi * x / DEPTH)
        y = int(round(AMPLITUDE * sine_val))
        
        # 2. Chuyển đổi sang bù 2 nếu là số âm
        if y < 0:
            y = (1 << WIDTH) + y  
            
        # 3. Ghi vào file dưới dạng Hexadecimal (đủ 6 ký tự cho 24-bit)
        f.write(f"\t{x}\t:\t{y:06X};\n")
        
    f.write("END;\n")

print("Đã tạo xong file sine_signed.mif")