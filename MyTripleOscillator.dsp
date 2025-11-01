import("stdfaust.lib");
sp = library("spats.lib");
ba = library("basics.lib");

osc1_volume = hslider("osc1_volume[style:knob]",1,0,1,0.1);
osc2_volume = hslider("osc2_volume[style:knob]",1,0,1,0.1);
osc3_volume = hslider("osc3_volume[style:knob]",1,0,1,0.1);

osc1_pan = hslider("osc1_pan[style:knob]",0.5,0,1,0.1);
osc2_pan = hslider("osc2_pan[style:knob]",0.5,0,1,0.1);
osc3_pan = hslider("osc3_pan[style:knob]",0.5,0,1,0.1);

osc1_coarse = hslider("osc1_crs[style:knob][unit:半音]",0,-24,24,1);
osc1_fine = hslider("osc1_fine[style:knob][unit:音分]",0,-100,100,1);
osc1_phase = hslider("Osc1/Phase[0,1][style:knob][unit:°]", 0, 0, 1, 0.01);
osc1_phase_detune = hslider("osc1_phase_detune",0,0,1,0.01);

osc2_coarse = hslider("osc2_crs[style:knob][unit:半音]",0,-24,24,1);
osc2_fine = hslider("osc2_fine[style:knob][unit:音分]",0,-100,100,1);
osc2_phase = hslider("osc2_phase[style:knob][unit:°]",0,0,1,0.01);
osc2_phase_detune = hslider("osc2_phase_detune",0,0,1,0.01);

osc3_coarse = hslider("osc3_crs[style:knob][unit:半音]",0,-24,24,1);
osc3_fine = hslider("osc3_fine[style:knob][unit:音分]",0,-24,24,1);
osc3_phase = hslider("osc3_phase[style:knob][unit:°]",0,0,1,0.01);
osc3_phase_detune = hslider("osc3_phase_detune",0,0,1,0.01);

osc1_freq = 440 * detuneRatio(osc1_coarse,osc1_fine);
osc2_freq = 440 * detuneRatio(osc2_coarse,osc2_fine);
osc3_freq = 440 * detuneRatio(osc3_coarse,osc3_fine);


/*osc_sin = os.osc(osc1_freq) * osc1_volume;
osc_tri = os.triangle(osc1_freq) * osc1_volume;
osc_saw = os.sawtooth(osc1_freq) * osc1_volume ;
osc_square = os.square(osc1_freq) * osc1_volume ;*/

osc1_wave_selector = vslider("osc1Wave[style:knob{'sin':0,'tri':1,'saw':2,'square':3}]",0,0,4,1);
osc2_wave_selector = vslider("osc2Wave[style:knob{'sin':0,'tri':1,'saw':2,'square':3}]",0,0,4,1);
osc3_wave_selector = vslider("osc3Wave[style:knob{'sin':0,'tri':1,'saw':2,'square':3}]",0,0,4,1);
wave(freq,selector) =
  (os.osc(freq),os.triangle(freq),os.sawtooth(freq),os.square(freq)):ba.selectn(4,selector);
// 生成单声道振荡器（不应用panner）
osc1_stereo = hgroup("osc1", wave(osc1_freq,osc1_wave_selector) * osc1_volume: sp.panner(osc1_pan));
osc2_stereo = hgroup("osc2", wave(osc2_freq,osc2_wave_selector) * osc2_volume: sp.panner(osc2_pan));
osc3_stereo = hgroup("osc3", wave(osc3_freq,osc3_wave_selector) * osc3_volume : sp.panner(osc3_pan));



// 混合所有信号到立体声输出
left_channel = 
    (osc1_stereo : _,!) + 
    (osc2_stereo : _,!) + 
    (osc3_stereo : _,!);

right_channel = 
    (osc1_stereo : !,_) + 
    (osc2_stereo : !,_) + 
    (osc3_stereo : !,_);

process = left_channel, right_channel;

// 辅助函数
detuneRatio(coarse, fine) = 2^(coarse/12 + fine/1200);

pmCal(osc1,osc2) = osc1 + osc2 : min(1) : max(-1);
fm(osc1,osc2) = osc1 * (1+osc2/2);
am(osc1,osc2) = osc1 * (1+osc2);
mix(osc1,osc2) = (osc1 + osc2)/2;