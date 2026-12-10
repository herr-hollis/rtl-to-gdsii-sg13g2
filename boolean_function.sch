v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 350 -540 350 -500 {lab=#net1}
N 180 -640 180 -600 {lab=VDDD}
N 350 -640 350 -600 {lab=VDDD}
N 350 -640 480 -640 {lab=VDDD}
N 260 -640 350 -640 {lab=VDDD}
N 350 -440 350 -390 {lab=#net2}
N 180 -390 350 -390 {lab=#net2}
N 180 -540 180 -390 {lab=#net2}
N 350 -470 480 -470 {lab=VDDD}
N 350 -570 480 -570 {lab=VDDD}
N 250 -360 480 -360 {lab=VDDD}
N 480 -470 480 -360 {lab=VDDD}
N 480 -570 480 -470 {lab=VDDD}
N 480 -640 480 -570 {lab=VDDD}
N 170 -360 210 -360 {lab=#net3}
N 250 -330 250 -290 {lab=Vout}
N 250 -290 410 -290 {lab=Vout}
N 120 -290 250 -290 {lab=Vout}
N 120 -290 120 -260 {lab=Vout}
N 410 -230 410 -170 {lab=#net4}
N 410 -260 520 -260 {lab=VSSD}
N 520 -110 520 -40 {lab=VSSD}
N 120 -230 230 -230 {lab=VSSD}
N 230 -230 230 -40 {lab=VSSD}
N 340 -170 340 -140 {lab=#net4}
N 410 -170 630 -170 {lab=#net4}
N 340 -170 410 -170 {lab=#net4}
N 340 -110 520 -110 {lab=VSSD}
N 520 -260 520 -110 {lab=VSSD}
N 340 -80 340 -40 {lab=VSSD}
N 120 -200 120 -40 {lab=VSSD}
N 520 -40 630 -40 {lab=VSSD}
N 230 -40 340 -40 {lab=VSSD}
N 630 -110 630 -40 {lab=VSSD}
N 340 -40 520 -40 {lab=VSSD}
N 120 -40 230 -40 {lab=VSSD}
N 20 -230 80 -230 {lab=A}
N 180 -570 260 -570 {lab=VDDD}
N 260 -640 260 -570 {lab=VDDD}
N 180 -640 260 -640 {lab=VDDD}
N 290 -570 310 -570 {lab=C}
N 290 -470 310 -470 {lab=D}
N 340 -260 370 -260 {lab=B}
N 260 -110 300 -110 {lab=C}
N 560 -140 590 -140 {lab=D}
N 630 -140 730 -140 {lab=VSSD}
N 630 -40 730 -40 {lab=VSSD}
N 730 -140 730 -40 {lab=VSSD}
N -520 -370 -520 -330 {lab=VDDD}
N -520 -270 -520 -230 {lab=VSSD}
N -520 -190 -520 -150 {lab=VSSD}
N -400 -370 -400 -330 {lab=A}
N -400 -270 -400 -230 {lab=VSSD}
N -400 -190 -400 -150 {lab=B}
N -400 -90 -400 -50 {lab=VSSD}
N -190 -190 -190 -150 {lab=D}
N -190 -90 -190 -50 {lab=VSSD}
N -190 -360 -190 -320 {lab=C}
N -190 -260 -190 -220 {lab=VSSD}
N 100 -570 140 -570 {lab=B}
C {sg13g2_pr/sg13_lv_pmos.sym} 330 -570 0 0 {name=M2
l=0.13u
w=0.15u
ng=1
m=1
mm_ok=1
model=sg13_lv_pmos
spiceprefix=X
}
C {sg13g2_pr/sg13_lv_pmos.sym} 330 -470 0 0 {name=M3
l=0.13u
w=0.15u
ng=1
m=1
mm_ok=1
model=sg13_lv_pmos
spiceprefix=X
}
C {sg13g2_pr/sg13_lv_nmos.sym} 100 -230 0 0 {name=M5
l=0.13u
w=0.15u
ng=1
m=1
mm_ok=1
model=sg13_lv_nmos
spiceprefix=X
}
C {sg13g2_pr/sg13_lv_pmos.sym} 160 -570 0 0 {name=M1
l=0.13u
w=0.15u
ng=1
m=1
mm_ok=1
model=sg13_lv_pmos
spiceprefix=X
}
C {sg13g2_pr/sg13_lv_pmos.sym} 230 -360 0 0 {name=M4
l=0.13u
w=0.15u
ng=1
m=1
mm_ok=1
model=sg13_lv_pmos
spiceprefix=X
}
C {sg13g2_pr/sg13_lv_nmos.sym} 390 -260 0 0 {name=M6
l=0.13u
w=0.15u
ng=1
m=1
mm_ok=1
model=sg13_lv_nmos
spiceprefix=X
}
C {sg13g2_pr/sg13_lv_nmos.sym} 320 -110 0 0 {name=M7
l=0.13u
w=0.15u
ng=1
m=1
mm_ok=1
model=sg13_lv_nmos
spiceprefix=X
}
C {sg13g2_pr/sg13_lv_nmos.sym} 610 -140 0 0 {name=M8
l=0.13u
w=0.15u
ng=1
m=1
mm_ok=1
model=sg13_lv_nmos
spiceprefix=X
}
C {lab_wire.sym} 170 -350 0 0 {name=p1 sig_type=std_logic lab=A}
C {lab_wire.sym} 110 -570 0 0 {name=p2 sig_type=std_logic lab=B}
C {lab_wire.sym} 290 -640 0 0 {name=p3 sig_type=std_logic lab=VDDD}
C {lab_wire.sym} 300 -570 0 0 {name=p4 sig_type=std_logic lab=C}
C {lab_wire.sym} 300 -470 0 0 {name=p5 sig_type=std_logic lab=D}
C {lab_wire.sym} 130 -290 0 0 {name=p6 sig_type=std_logic lab=Vout}
C {lab_wire.sym} 30 -230 0 0 {name=p7 sig_type=std_logic lab=A}
C {lab_wire.sym} 350 -260 0 0 {name=p8 sig_type=std_logic lab=B
}
C {lab_wire.sym} 270 -110 0 0 {name=p9 sig_type=std_logic lab=C
}
C {lab_wire.sym} 570 -140 0 0 {name=p10 sig_type=std_logic lab=D}
C {lab_wire.sym} 280 -40 0 0 {name=p11 sig_type=std_logic lab=VSSD}
C {vsource.sym} -520 -300 0 0 {name=V1 value=1.2 savecurrent=false}
C {lab_wire.sym} -520 -350 0 0 {name=p12 sig_type=std_logic lab=VDDD}
C {lab_wire.sym} -520 -230 0 0 {name=p13 sig_type=std_logic lab=VSSD}
C {vsource.sym} -520 -120 0 0 {name=V6 value=0 savecurrent=false}
C {lab_wire.sym} -520 -170 0 0 {name=p15 sig_type=std_logic lab=VSSD}
C {vsource.sym} -400 -300 0 0 {name=V3 value="PULSE (0 1.2 0 10n 10n 1u 2u)" savecurrent=false}
C {lab_wire.sym} -400 -350 0 0 {name=p14 sig_type=std_logic lab=A}
C {lab_wire.sym} -400 -230 0 0 {name=p16 sig_type=std_logic lab=VSSD}
C {vsource.sym} -400 -120 0 0 {name=V2 value="PULSE (0 1.2 0 10n 10n 1u 2u)" savecurrent=false}
C {lab_wire.sym} -400 -170 0 0 {name=p17 sig_type=std_logic lab=B}
C {lab_wire.sym} -400 -50 0 0 {name=p18 sig_type=std_logic lab=VSSD}
C {vsource.sym} -190 -120 0 0 {name=V5 value="PULSE (0 1.2 0 10n 10n 8u 16u)" savecurrent=false}
C {lab_wire.sym} -190 -170 0 0 {name=p19 sig_type=std_logic lab=D}
C {lab_wire.sym} -190 -50 0 0 {name=p20 sig_type=std_logic lab=VSSD}
C {vsource.sym} -190 -290 0 0 {name=V4 value="PULSE (0 1.2 0 10n 10n 4u 8u)" savecurrent=false}
C {lab_wire.sym} -190 -340 0 0 {name=p21 sig_type=std_logic lab=C}
C {lab_wire.sym} -190 -220 0 0 {name=p22 sig_type=std_logic lab=VSSD}
C {code_shown.sym} -310 -570 0 0 {name=NGSPICE 
only_toplevel=true
value="
.control
save all
tran 10n 16u
write boolean_function_tb.raw
plot Vout A+2 B+4 C+6 D+8
.endc
"}
C {simulator_commands_shown.sym} -620 -560 0 0 {
name=Libs_Ngspice
simulator=ngspice
only_toplevel=false
value="
.lib cornerMOSlv.lib mos_tt
.lib cornerMOShv.lib mos_tt
.lib cornerHBT.lib hbt_typ
.lib cornerRES.lib res_typ
.lib cornerDIO.lib dio_tt
"
      }
C {gnd.sym} -520 -90 0 0 {name=l1 lab=0}
