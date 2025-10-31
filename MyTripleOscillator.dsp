import("stdfaust.lib");
osc1_volume = hslider("osc1_volume",1,0,1,0.1);
osc2_volume = hslider("osc2_volume",1,0,1,0.1);
osc3_volume = hslider("osc3_volume",1,0,1,0.1);

osc1_pan = hslider("osc1_pan",0,-1,1,0.1);
osc2_pan = hslider("osc2_pan",0,-1,1,0.1);
osc3_pan = hslider("osc3_pan",0,-1,1,0.1);

osc1_coarse = hslider("osc1_crs",0,-24,24,1);
osc1_fine = hslider("osc1_fine",0,-100,100,1);
osc1_phase = hslider("Osc1/Phase[0,1]", 0, 0, 1, 0.01);//0-360度
osc1_phase_detune = hslider("osc1_phase_detune",0,0,1,0.01);//0-360度

osc2_coarse = hslider("osc2_crs",0,-24,24,1);
osc2_fine = hslider("osc2_fine",0,-100,100,1);
osc2_phase = hslider("osc2_phase",0,0,1,0.01);
osc2_phase_detune = hslider("osc2_phase_detune",0,0,1,0.01);

osc3_coarse = hslider("osc3_crs",0,-24,24,1);
osc3_fine = hslider("osc3_fine",0,-24,24,1);
osc3_phase = hslider("osc3_phase",0,0,1,0.01);
osc3_phase_detune = hslider("osc3_phase_detune",0,0,1,0.01);

osc1_freq = 440 * detuneRatio(osc1_coarse,osc1_fine);
osc2_freq = 440 * detuneRatio(osc2_coarse,osc2_fine);
osc3_freq = 440 * detuneRatio(osc3_coarse,osc3_fine);

osc1 = os.osc(osc1_freq) * osc1_volume;
osc2 = os.osc(osc2_freq) * osc2_volume;
osc3 = os.osc(osc3_freq) * osc3_volume;

// 音色计算函数，第一个参数是载波信号，第二个参数是调制信号
pmCal(osc1,osc2) = osc1 + osc2 : min(1) : max(-1);
fm(osc1,osc2) = osc1 * (1+osc2/2);
am(osc1,osc2) = osc1 * (1+osc2);
mix(osc1,osc2) = (osc1 + osc2)/2;
// 频率计算辅助函数
// 将半音和cents转换为频率倍数
detuneRatio(coarse, fine) = 2^(coarse/12 + fine/1200);
process = fm(osc1,osc2);