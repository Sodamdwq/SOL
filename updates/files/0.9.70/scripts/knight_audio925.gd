extends RefCounted

# Build short mono clips once. Separate air and contact layers let misses sound different.
const RATE=24000
static var cache={}
static func install(bank):
 if cache.is_empty():
  # duration, bass, plate mode, air brightness, air peak, resonance, second strike
  for spec in [
   ["cleave",.33,94.,516.,.48,.012,.21,.019],
   ["return",.30,115.,708.,.56,.013,.19,.024],
   ["burst",.55,71.,610.,.42,.027,.41,.062],
   ["swing",.27,0.,0.,.26,.034,0.,0.],
   ["bash",.39,78.,395.,.62,.006,.25,.035],
   ["point",.18,0.,0.,.63,.021,0.,0.],
   ["pierce",.38,137.,1291.,.80,.004,.23,.018],
   ["lock",.60,110.,740.,.50,.012,.51,.072],
   ["rush",.34,0.,0.,.21,.087,0.,0.],
   ["call",1.06,87.,247.,.43,.011,.71,.079],
   ["boom",.94,74.,369.,.62,.006,.72,.065]]:
   if not bank.has("knight_"+spec[0]): cache["knight_"+spec[0]]=[render(spec)]
  for j in 3:
   cache["katana929_"+str(j)]=[katana929(j)]
 bank.merge(cache,false)
 if not bank.has("knight_crash"): bank["knight_crash"]=bank["knight_bash"]

static func katana929(j):
 var rng=RandomNumberGenerator.new()
 rng.seed=1929+j
 var pcm=PackedByteArray()
 var count=int(.32*RATE)
 pcm.resize(count*2)
 var mid=0.
 var low=0.
 var pitch=[1468.,1780.,1210.][j]
 for i in count:
  var t=float(i)/RATE
  var noise=rng.randf_range(-1.,1.)
  mid+=.68*(noise-mid)
  low+=.13*(mid-low)
  var blade=TAU*pitch*t
  var ring=(sin(blade)+.42*sin(1.64*blade)+.36*sin(2.71*blade))*exp(-16.*t)
  var edge=(mid-low)*exp(-28.*t)*1.24
  var snap=sin(TAU*(178.*t+2.4*(1.-exp(-86.*t))))*exp(-41.*t)
  var tail=low*2.6*exp(-21.*t)+.14*sin(TAU*(950.-2420.*t)*t)*exp(-23.*t)
  var env=smoothstep(0.,.001,t)*(1.-smoothstep(.25,.32,t))
  pcm.encode_s16(i*2,int(29400.*env*tanh(.34*ring+edge+.72*snap+tail)))
 var clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=RATE
 clip.data=pcm
 return clip

static func render(s):
 var rng=RandomNumberGenerator.new()
 rng.seed=925+int(s[2]+s[3])
 var pcm=PackedByteArray()
 var count=int(s[1]*RATE)
 pcm.resize(count*2)
 var low=0.
 var mid=0.
 var air=0.
 for i in count:
  var t=float(i)/RATE
  var noise=rng.randf_range(-1.,1.)
  low+=.05*(noise-low)
  mid+=(s[4]*(1.-.48*t/s[1]))*(noise-mid)
  air+=.22*(mid-air)
  var value=0.
  if s[2]==0.:
   var env=smoothstep(0.,s[5],t)*pow(1.-t/s[1],1.6)
   value=env*(3.8*(mid-low)+1.9*air+.22*sin(TAU*(330.-110.*t/s[1])*t))
  else:
   for tap in 2:
    var x=t-tap*s[7]
    if x<0.: continue
    var phase=TAU*s[3]*x*(1.+.025*tap)
    var ring=sin(phase)+.58*sin(phase*1.53)+.28*sin(phase*3.14)
    var punch=sin(TAU*s[2]*(x+.023*(1.-exp(-80.*x))))
    var hit=.85*punch*exp(-12.*x)+.26*ring*exp(-3.8*x/s[6])
    hit+=2.4*(mid-low)*exp(-x/(s[5]+.011))+1.3*air*exp(-19.*x)
    value+=hit*(1.-.53*tap)
   if s[0]=="call":
    for note in 3:
     var d=t-.083*note
     if d<0.:continue
     var phase=TAU*[146.83,220.,293.66][note]*d
     var env=smoothstep(0.,.024,d)*exp(-3.6*d)
     value+=env*(.42*sin(phase)+.24*sin(2.*phase)+.16*sin(3.*phase)+.08*sin(phase*4.01))
   elif s[0]=="boom":
    var slam=TAU*(51.*t+2.2*(1.-exp(-62.*t)))
    value+=exp(-6.8*t)*(.88*sin(slam)+.46*sin(2.*slam)+2.1*low)
    value+=.33*sin(TAU*147.*t)*exp(-4.*t)+1.8*air*exp(-11.*t)
   elif s[0]=="lock":
    value+=.21*sin(TAU*(640.*t+215.*t*t))*smoothstep(.05,.10,t)*exp(-4.8*t)
   elif s[0]=="burst":
    value+=.31*sin(TAU*(120.*t+3.*(1.-exp(-90.*t))))*exp(-9.*t)
  var fade=smoothstep(0.,.001,t)*(1.-smoothstep(s[1]-.045,s[1],t))
  pcm.encode_s16(i*2,int(29200.*fade*tanh(1.48*value)))
 var clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=RATE
 clip.data=pcm
 return clip
