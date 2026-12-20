extends RefCounted
static func bell(t,f,decay):
 if t<0.: return 0.
 return (sin(TAU*f*t)+.29*sin(TAU*2.012*f*t)+.13*sin(TAU*3.9*f*t))*exp(-decay*t)*minf(t*450.,1.)

static func install(bank):
 var rng=RandomNumberGenerator.new()
 rng.seed=935
 var lengths=[.38,.84,.72,.71,.59,.76,.64,.32,.82,.41,.44,.46,.29,.41,.37,.37,.43,.46,.43]
 for k in lengths.size():
  var pcm=PackedByteArray()
  var count=roundi(lengths[k]*24000)
  pcm.resize(count*2)
  var wind=0.
  for i in count:
   var t=i/24000.
   var n=rng.randf_range(-1.,1.)
   wind=lerpf(wind,n,.114)
   var hiss=n-wind
   var w=TAU*t
   var swell=sin(PI*i/count)
   var x=0.
   match k:
    0:
     x=(hiss*.93+sin(w*(1500.-6500.*t)))*exp(-52*t)+.68*bell(t-.034,172,24)+.47*bell(t-.045,1740,14)+.26*bell(t-.058,2580,17)+1.2*wind*exp(-9*t)
    1:
     x=.46*bell(t,523,5)+.37*bell(t-.061,659,5)+.38*bell(t-.127,784,6)+.26*bell(t-.19,1046,6)+wind*swell*.28
    2:
     x=(3.2*wind+.28*hiss*(1.+sin(w*23))+.67*sin(w*(148.-148.*t)))*exp(-4*t)+.36*hiss*pow(maxf(0.,sin(w*39)),12)*swell
    3:
     x=.79*bell(t,147,9)+.39*bell(t,438,6)+.32*bell(t-.027,880,7)+.23*bell(t,1337,13)+.51*n*exp(-40*t)
    4:
     x=hiss*.71*exp(-14*t)+.4*bell(t,1175,11)+.38*bell(t-.021,1760,10)+.24*bell(t-.08,2637,9)+.27*bell(t-.14,3136,10)
    5:
     x=(2.3*wind+.21*sin(w*(215+320*t)+1.6*sin(w*3))+.15*hiss)*swell*(.77+.23*sin(w*5))
    6:
     x=.65*bell(t,211,12)+.62*bell(t-.099,116,8)+.33*bell(t-.12,954,15)+.27*bell(t-.114,1581,18)+wind*1.85*exp(-4*t)
    7:
     x=(wind*2.2+.4*sin(w*(684.-922.*t)))*swell+.34*n*exp(-21*t)
    8:
     x=.45*bell(t,392,6)+.36*bell(t-.09,587,6)+.31*bell(t-.18,988,7)+.27*sin(w*(610+920*t))*swell*exp(-2*t)
    9:
     x=(n+.68*sin(w*197))*exp(-24*t)+.35*bell(t,1568,13)+.32*bell(t-.041,2349,11)
    10:
     x=(wind*2.9+.32*sin(w*(244.+700*t))+.19*hiss)*swell
    11:
     x=(2.3*wind+.5*hiss+.88*sin(w*(157-205*t)))*exp(-9*t)+.26*bell(t,1320,11)
    12:
     x=.58*bell(t,987,24)+.48*bell(t,1480,23)+.64*bell(t-.105,1318,21)+.31*bell(t-.105,1976,25)
    _:
     var f=[660.,1046.,880.,784.,622.,587.][k-13]
     x=.65*bell(t,f,14)+.56*bell(t-.081,f*[1.5,.67,1.25,.75,1.41,2.][k-13],11)
   pcm.encode_s16(2*i,int(29700*tanh(x)*minf(1.,(count-i)/440.)*minf(1.,i/23.)))
  var clip=AudioStreamWAV.new()
  clip.format=AudioStreamWAV.FORMAT_16_BITS
  clip.mix_rate=24000
  clip.data=pcm
  bank["summon935_"+str(k)]=[clip]
