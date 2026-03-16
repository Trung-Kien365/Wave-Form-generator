# =================================================================
# CHỈ CẦN SỬA TÊN TESTBENCH Ở DÒNG NÀY CHO MỖI DỰ ÁN:
set TB_NAME "tb_wave_generator" 
# =================================================================

# 0. TỰ ĐỘNG XỬ LÝ LỖI ĐƯỜNG DẪN FILE .MIF
# Tự động copy file .mif ra ngoài 1 cấp để khớp với code của Quartus
catch {
    foreach mif_file [glob -nocomplain *.mif] {
        file copy -force $mif_file ../$mif_file
    }
}

# 1. DỌN DẸP
quit -sim
if {[file exists work]} {
    vdel -lib work -all
}

# 2. KHỞI TẠO & BIÊN DỊCH
vlib work
vmap work work
vlog -sv +acc *.v *.sv

# 3. MỞ MÔ PHỎNG (LOAD SIMULATION)
vsim -t 1ps -L altera_mf_ver -L altera_lnsim_ver -L lpm_ver -L altera_ver -L sgate_ver -voptargs=+acc work.$TB_NAME

# 4. THIẾT LẬP SÓNG (WAVEFORM)
view wave
delete wave *
configure wave -signalnamewidth 1

# Thêm tín hiệu Testbench
add wave -noupdate -divider {Testbench Signals}
add wave -noupdate -color Lime /$TB_NAME/*

# Thêm tín hiệu DUT
add wave -noupdate -divider {DUT Internal Signals}
add wave -noupdate -color Cyan /$TB_NAME/uut/*

# 5. CHẠY
wave zoom full
run -all

puts "------------------------------------------------"
puts "RUN COMPLETE!"
puts "------------------------------------------------"