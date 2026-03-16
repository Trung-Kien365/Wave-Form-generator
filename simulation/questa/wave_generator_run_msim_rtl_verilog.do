transcript on
if ![file isdirectory wave_generator_iputf_libs] {
	file mkdir wave_generator_iputf_libs
}

if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

###### Libraries for IPUTF cores 
###### End libraries for IPUTF cores 
###### MIF file copy and HDL compilation commands for IPUTF cores 


vlog "D:/Project/RTL_DESIGN/FGPA/wave_generator/pll_ip_sim/pll_ip.vo"

vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/triangle.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/square_rom.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/sawtooth_rom.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/ecg_rom.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/wave_generator.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/sine_rom_ip.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/noise_mixer_top.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/noise_mixer.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/dds.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/i2s_transmitter.v}
vlog  -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/fsm_i2c_controller.v}

vlog -sv -work work +incdir+D:/Project/RTL_DESIGN/FGPA/wave_generator {D:/Project/RTL_DESIGN/FGPA/wave_generator/tb_ wave_generator.sv}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cyclonev_ver -L cyclonev_hssi_ver -L cyclonev_pcie_hip_ver -L rtl_work -L work -voptargs="+acc"  tb_wave_generator

add wave *
view structure
view signals
run -all
