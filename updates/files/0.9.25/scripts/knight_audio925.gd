extends RefCounted

# Build short mono clips once. Separate air and contact layers let misses sound different.
const RATE=24000
static var cache={}
static func install(bank):
 if cache.is_empty():
  # duration, bass, plate mode, air brightness, air peak, resonance, second strike
  for spec in [
   ["swing",.235,0.,0.,.22,.046,0.,0.],
   ["bash",.35,83.,429.,.58,.004,.19,.026],
   ["point",.19,0.,0.,.56,.032,0.,0.],
   ["pierce",.43,126.,1073.,.84,.003,.28,.014],
   ["lock",.62,98.,661.,.46,.009,.45,.088],
   ["rush",.34,0.,0.,.16,.13,0.,0.],
   ["call",1.05,62.,196.,.23,.024,.78,.073],
   ["boom",.52,54.,329.,.35,.006,.34,.034]]:
   cache["knight_"+spec[0]]=[render(spec)]
 bank.merge(cache,true)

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
    value+=.29*(sin(TAU*147.*t)+sin(TAU*220.*t))*smoothstep(0.,.095,t)*exp(-2.8*t)
  var fade=smoothstep(0.,.001,t)*(1.-smoothstep(s[1]-.045,s[1],t))
  pcm.encode_s16(i*2,int(29200.*fade*tanh(1.48*value)))
 var clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=RATE
 clip.data=pcm
 return clip
