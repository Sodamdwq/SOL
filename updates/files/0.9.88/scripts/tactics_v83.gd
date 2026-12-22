extends "res://scripts/audio_siege_v81.gd"

# SOL balance pass. Original names and existing art IDs stay stable.
# [id, price, stats, effect, recipe, category]
const BALANCE83=[
 [100,350,{"ad":10},"",[],0],
 [101,400,{"ap":20},"",[],1],
 [102,400,{"maxhp":150},"",[],2],
 [103,300,{"armor":15},"",[],2],
 [104,400,{"mr":20},"",[],2],
 [105,250,{"as":.10},"",[],3],
 [106,350,{"maxmp":250},"",[],5],
 [107,600,{"crit":.15},"",[],3],
 [108,250,{"haste":5},"",[],5],
 [109,300,{"speed":.30},"",[],4],
 [110,875,{"ad":25},"",[100],0],
 [111,850,{"ap":42},"",[101],1],
 [120,900,{"ad":15,"lifesteal":.07},"",[100],0],
 [121,1000,{"ad":20,"armor_pen":8},"",[100,100],0],
 [122,1100,{"ad":20,"haste":10},"",[100,100,108],0],
 [123,900,{"ap":25,"haste":10},"",[101,108],1],
 [124,1200,{"ap":35,"maxmp":280,"haste":10},"",[101,106,108],1],
 [125,800,{"maxhp":200,"haste":10},"",[102,108],2],
 [126,800,{"armor":35},"",[103,103],2],
 [127,900,{"mr":42},"",[104,104],2],
 [128,1200,{"as":.18,"crit":.20,"speed":.08},"",[105,107],3],
 [129,750,{"as":.24},"",[105,105],3],
 [130,800,{"ap":25},"wound",[101],1],
 [131,800,{"ad":15},"wound",[100],0],
 [140,3400,{"ad":58,"crit":.25},"crit_amp",[110,172],0],
 [141,3200,{"ad":36,"as":.25,"lifesteal":.10},"onhit_hp",[120,129,110],3],
 [142,3250,{"ad":62,"lifesteal":.15},"ward76",[120,110,110],0],
 [143,2800,{"as":.34,"mr":40},"magic_hit",[129,127],3],
 [144,2900,{"ap":66,"maxmp":380,"haste":15},"luden",[124,111],1],
 [145,3500,{"ap":95},"ap_amp",[111,111],1],
 [146,3200,{"ap":72,"armor":42},"stasis",[111,126],1],
 [147,2600,{"maxhp":180,"armor":62},"reflect",[126,102],2],
 [148,3250,{"maxhp":800},"regen",[102,102,125],2],
 [149,2800,{"maxhp":360,"mr":48,"haste":10},"heal_amp",[127,125],2],
 [150,2300,{"maxhp":220,"haste":18},"teamheal76",[125,108],5],
 [151,3050,{"ad":36,"crit":.25,"armor_pen":10},"wound",[172,121,131],0],
 [152,2650,{"ap":56,"maxhp":280,"haste":12},"wound",[130,125],1],
 [153,1100,{"speed":.55,"magic_pen":12},"",[109,101],4],
 [154,1100,{"speed":.54,"as":.25},"",[109,105],4],
 [155,1200,{"speed":.49,"armor":25},"plate83",[109,103],4],
 [156,1250,{"speed":.50,"mr":25},"tenacity83",[109,104],4],
 [157,3000,{"ap":63,"magic_pen":5},"voidpen83",[111,111],1],
 [160,1100,{"speed":.56,"haste":12},"",[109,108],4],
 [161,1050,{"speed":.72},"",[109],4],
 [162,2800,{"ad":42,"armor_pen":13,"haste":15},"piercer76",[121,122],0],
 [163,2900,{"ad":32,"as":.30,"crit":.25},"salvo83",[128,129,100],3],
 [164,2750,{"as":.42,"speed":.16},"rapid83",[129,129],3],
 [165,2850,{"ap":75,"magic_pen":12},"hexfinish83",[111,123],1],
 [166,3000,{"maxhp":330,"armor":37,"mr":37},"fortress83",[126,127,102],2],
 [167,3200,{"ad":35,"maxhp":490},"cleave83",[125,110,102],0],
 [168,2600,{"ap":33,"maxmp":520,"haste":20},"manawell76",[124,106],5],
 [169,2300,{"maxhp":200,"armor":24,"mr":24,"haste":10},"groupward83",[125,103,104],5],
 [170,2300,{"ap":32,"maxmp":260,"mr":18},"blessing76",[124,104],5],
 [171,2400,{"ap":38,"speed":.24,"haste":17},"teamrush83",[123,108],5],
 [172,1300,{"ad":20,"crit":.20},"",[100,107],0],
 [173,3000,{"ad":40,"crit":.25,"haste":12},"spellblade76",[172,122],0],
 [174,3300,{"ad":66,"crit":.25},"opening83",[172,110,110],0],
 [175,2800,{"as":.28,"crit":.25,"speed":.18},"fleet83",[128,129],3],
 [176,3100,{"ad":35,"crit":.25,"armor_pen":5},"giant83",[172,121],0],
 [177,2900,{"ad":48,"armor_pen":17},"shieldbreak76",[178,121],0],
 [178,1150,{"ad":22,"armor_pen":9},"",[100,100],0],
 [179,3050,{"ad":44,"armor_pen":12,"lifesteal":.10},"siphon83",[178,120],0],
 [180,2950,{"ad":45,"armor_pen":15,"haste":10},"wound",[178,131,108],0],
 [181,2800,{"ad":32,"armor_pen":9,"maxhp":280,"haste":10},"veil83",[178,125],0],
 [182,2850,{"as":.25,"crit":.25},"chain",[128,129],3],
 [183,2850,{"ad":22,"as":.27,"mr":32},"shockguard83",[129,127],3],
 [184,3100,{"ad":45,"crit":.25,"haste":15},"manaedge83",[172,122],0],
 [185,1200,{"speed":.56,"armor_pen":6},"",[109,100],4],
 [186,1250,{"ad":22,"as":.12,"armor_pen":4},"",[100,105],0],
 [187,3000,{"ap":65,"maxhp":220,"haste":12},"ember83",[111,125],1],
 [188,3000,{"ad":37,"maxhp":360,"lifesteal":.10},"sustain83",[120,125],0],
 [189,2700,{"maxhp":380,"armor":38},"bramble83",[126,125],2],
 [190,2250,{"ap":40,"maxhp":180,"haste":12},"cleanse83",[123,102],5],
 [191,2800,{"ap":72,"maxmp":320},"reservoir83",[111,124],1],
 [192,3150,{"ad":43,"crit":.25,"haste":8},"solar822",[172,110],0],
 [193,2850,{"as":.26,"crit":.25},"frost76",[128,129],3],
 [194,3050,{"ad":48,"crit":.25},"finish76",[172,110,108],0],
 [195,2800,{"ad":45,"armor_pen":16},"ambush76",[178,121],0],
 [196,3100,{"ad":42,"maxhp":370,"haste":10},"rage76",[110,125,100],0],
 [197,3000,{"ad":37,"maxhp":420},"rootheal76",[120,125,102],0],
 [198,3200,{"ad":45,"maxhp":380},"bloodguard76",[110,125,100],0],
 [199,2950,{"ad":35,"maxhp":330,"armor":20},"chill76",[110,102,103],0],
 [200,2750,{"maxhp":360,"armor":45},"allyguard76",[126,125],2],
 [201,2950,{"maxhp":280,"armor":30,"mr":45},"bulwark76",[126,127],2],
 [202,3100,{"ap":70,"magic_pen":18},"void76",[111,130],1],
 [203,2350,{"maxhp":230,"ap":28,"haste":18},"aid76",[125,123],5],
 [204,2800,{"as":.35,"crit":.25},"quick76",[128,129],3],
 [205,3050,{"ad":48,"armor_pen":14},"reap76",[178,120],0],
 [206,2950,{"ad":40,"crit":.25,"speed":.10},"duel76",[172,110],0],
 [207,2650,{"ap":47,"maxmp":400,"haste":18},"tide822",[124,123],5]
]
const EXTRA_DESC83={
 "poison822":"맹독 주입: 챔피언 평타 적중 시 3초간 독 중첩을 1개 부여합니다. 최대 4중첩, 중첩당 매초 6 + 공격력 3% 마법 피해.",
 "solar822":"태양날개: 챔피언 대상 치명타 기본 공격 적중 시 궁극기의 남은 재사용 대기시간 0.5초 감소. 1초.",
 "tide822":"청해의 축복: 기본 스킬 발동 후 5 거리 내 가장 체력이 낮은 아군 챔피언에게 4초간 공격 속도 20% 증가. 10초.",
 "charged89":"폭풍 충전: 이동 거리로 충전하여 최대 100 충전 시 다음 기본 공격에 70 + 공격력 20% 추가 마법 피해.",
 "moonhunt89":"달빛 추격: 체력 40% 미만 적 챔피언에게 기본 공격 물리 피해 12% 증가.",
 "longshot89":"왕실 사격: 원거리 챔피언의 기본 공격 사거리 0.55 증가.",
 "tankbolt89":"거인 파쇄: 기본 공격 적중 시 대상 최대 체력 2.2% 추가 물리 피해. 비챔피언은 최대 55.",
 "shieldshot89":"균열 관통: 보호막이 있는 적에게 기본 공격 물리 피해 25% 증가.",
 "arcbolt89":"비전 맥동: 기본 공격 적중 시 24 + 주문력 12% 추가 마법 피해.",
 "venom89":"독니 연사: 같은 적 챔피언에게 세 번째 기본 공격 적중 시 45 + 공격력 20% 추가 마법 피해.",
 "plate83":"철벽 걸음: 챔피언의 기본 공격 피해 8% 감소.",
 "tenacity83":"얼음길: 새로 걸리는 기절과 둔화 지속시간 20% 감소.",
 "voidpen83":"심해의 균열: 적 마법 저항력 30% 관통.",
 "salvo83":"별조각: 챔피언 대상 기본 공격에 추가 물리 피해 30 + 공격력 15%. 8초.",
 "rapid83":"유성 연격: 기본 공격 적중 시 마법 피해 18 추가.",
 "hexfinish83":"침묵의 심판: 체력 40% 미만 챔피언에게 마법 피해 15% 증가.",
 "fortress83":"장기전: 4초 이상 챔피언과 교전하면 받는 피해 10% 감소.",
 "cleave83":"용암 파편: 기본 공격 적중 시 대상 주변의 다른 적에게 공격력 30% + 최대 체력 1% 물리 피해.",
 "groupward83":"수호의 빛: 사용 시 5 거리 내 모든 아군에게 100 + 사용자의 최대 체력 4% 보호막, 3초 지속. 45초.",
 "teamrush83":"별길: 사용 시 5 거리 내 아군 이동 속도 3초간 증가. 40초.",
 "opening83":"적련의 선공: 챔피언 첫 기본 공격에 공격력 35% 추가 물리 피해. 대상별 10초.",
 "fleet83":"순풍: 챔피언 기본 공격 후 1.2초간 이동 속도 증가. 5초.",
 "giant83":"거인 사냥: 방어력 30% 관통, 적 추가 체력에 따라 챔피언 물리 피해 최대 12% 증가.",
 "siphon83":"망령: 체력 50% 미만일 때 챔피언 기본 공격 적중 시 25 추가 회복. 4초.",
 "veil83":"그림자 장막: 챔피언에게 받는 첫 마법 피해 25% 감소. 12초.",
 "manaedge83":"태엽 충전: 챔피언 기본 공격 적중 시 마나 16 회복. 4초.",
 "ember83":"별의 잔불: 마법 스킬로 적 챔피언 적중 시 2초 동안 총 최대 체력 2% + 주문력 12% 추가 마법 피해. 대상별 5초.",
 "sustain83":"핏물: 체력 50% 미만에서 입힌 물리 피해의 5% 추가 회복.",
 "bramble83":"녹가시: 적 챔피언의 물리 기본 공격을 받으면 공격자가 받는 회복량을 3초간 40% 감소시킵니다.",
 "cleanse83":"정화의 향기: 사용 시 5 거리 내 아군 중 가장 위험한 한 명의 기절·둔화·점화를 제거하고 100 + 주문력 20% 회복. 45초.",
 "shockguard83":"뇌광 방호: 챔피언에게 마법 피해를 받을 때 75 + 레벨 × 3 보호막, 2초 지속. 15초.",
 "stasis":"정적: 2초간 모든 피해에 면역, 행동 불가. 90초.",
 "reservoir83":"항성 충전: 최대 마나의 35% 이하에서 스킬 사용 시 마나 50 회복. 18초."
}
const GEAR951=[
 [250,"불멸의 심장",3000,{"maxhp":900},"pulse951",[116,116],2,"거심: 기본 체력 재생 100% 증가. 적 챔피언 7 거리 안에서 3초 충전, 다음 기본 공격에 70 + 최대 체력 6% 추가 물리 피해. 해당 추가 피해량의 5%만큼 최대 체력 영구 증가(한계 없음). 대상별 30초. 범위 이탈 시 충전 3초 유지. 최대 체력 1000당 크기 3% 증가(최대 30%)."],
 [251,"용암 사슬추",3200,{"ad":42,"maxhp":400,"haste":15},"hammer951",[116,122,108],0,"균열 파쇄: 근접 챔피언이 같은 적 챔피언에게 4초 안에 스킬과 평타를 모두 맞히면 45 + 추가 공격력 45% + 추가 체력 4%의 물리 피해. 대상별 7초."],
 [252,"새벽의 연꽃",2650,{"ap":50,"maxhp":250,"haste":15},"chime951",[117,123,102],5,"치유의 메아리: 적 챔피언에게 마법 스킬 적중 시 40 + 주문력 20%의 마법 피해. 반경 6 내 체력 비율이 가장 낮은 다른 아군 챔피언을 60 + 주문력 25%만큼 회복. 9초."],
 [253,"자월의 여우탈",3050,{"ad":52,"armor_pen":13,"haste":10},"crescent951",[178,110,108],0,"달그림자: 근접 챔피언이 체력 70% 이상인 적 챔피언에게 물리 스킬 적중 시 45 + 추가 공격력 55%의 물리 피해. 10초."],
 [254,"설원의 티아라",2850,{"ap":65,"maxhp":350},"snow975",[117,116,101],1,"서리결: 적 챔피언에게 마법 피해를 주면 0.8초간 둔화합니다. 4초."],
 [255,"비취 초승달",3050,{"ap":70,"maxhp":240,"haste":10},"jade975",[117,111,108],1,"생기 수확: 적 챔피언에게 입힌 마법 피해의 7%만큼 체력을 회복합니다."],
 [256,"불사조의 깃",3000,{"ap":85,"magic_pen":6},"plume975",[111,101,113],1,"점화: 체력 70% 이상인 적 챔피언에게 마법 피해를 주면 45 + 주문력 12%의 마법 피해를 추가합니다. 12초."],
 [257,"밤샘 연구자의 모자",2800,{"ap":65,"maxmp":350,"haste":20},"study975",[124,101,108],1,"깨달음: 처치 또는 어시스트 시 최대 마나 12%를 회복하고 일반 스킬의 남은 재사용 시간을 15% 줄입니다."],
 [258,"청람의 모래시계",2950,{"ap":70,"haste":20,"armor":25},"time975",[123,111,103],1,"시간 역행: 궁극기 시전 시 일반 스킬의 남은 재사용 시간을 25% 줄입니다. 25초."],
 [259,"핏빛 무도회",3100,{"ap":75,"maxhp":300},"gala975",[117,117,101],1,"거인 사냥: 대상 챔피언의 최대 체력이 자신보다 100 높을 때마다 마법 피해가 1% 증가합니다. 최대 10%."],
 [260,"순풍의 날개신",2700,{"ap":60,"speed":0.28,"haste":15},"wing975",[111,108,133],1,"바람 걸음: 적 챔피언에게 마법 피해를 주면 1.2초간 이동 속도가 30% 증가합니다. 6초. 장화와 함께 착용 가능."],
 [261,"공허의 소용돌이",3150,{"ap":80,"magic_pen":8,"haste":10},"vortex975",[111,113,113],1,"원거리 공명: 7 거리 이상 떨어진 적 챔피언에게 주는 마법 피해가 9% 증가합니다."],

 [262,"천둥의 음차",2850,{"ap":75,"magic_pen":6,"haste":12},"shieldspell976",[111,123,101],1,"공명 파쇄: 보호막을 가진 적 챔피언에게 마법 피해를 가할 때 보호막 한도 내에서 피해 20% 증가. 추가 피해는 최대 70."],
 [263,"황금 벌집 펜던트",2400,{"maxhp":300,"armor":18,"mr":18,"haste":10},"honey976",[125,103,104],5,"보호 본능: 5 거리 이내 체력 35% 미만 아군 챔피언이 피해를 받기 직전에 75 + 자신의 추가 체력 8% 보호막을 2초간 부여. 25초."],
 [264,"분홍 수정 브로치",2350,{"ap":40,"maxhp":200,"haste":20},"bloom976",[123,117],5,"회복의 꽃: 적 챔피언에게 스킬 피해를 주면 주변 6 거리 내 가장 체력이 낮은 아군의 체력을 32 + 주문력 12% 회복. 8초."],
 [265,"밤가시 채찍",3000,{"ad":55,"armor_pen":12,"haste":12},"whip976",[122,114,108],0,"흔적 끊기: 챔피언 처치 또는 어시스트 시 2초간 이동속도 30% 증가."],
 [266,"푸른 강철 의수",2850,{"maxhp":300,"armor":35,"ap":35},"arm976",[116,103,101],2,"충전 타격: 적 챔피언 기본 공격 적중 시 25 + 방어력의 12% 추가 마법 피해. 4초."],
 [267,"혈각의 투구",2950,{"maxhp":350,"armor":35,"mr":25},"helm976",[126,104,102],2,"포위 돌파: 5 거리 안에 적 챔피언이 2명 이상 있을 때 받는 챔피언 피해 8% 감소."],

 [268,"물빛 씨앗",450,{"maxmp":160},"seed977",[],5,"마력 축적: 마나를 소모하는 스킬을 사용하면 최대 마나 4 증가. 3초 이내 적 챔피언에게 피해를 주면 추가로 2 증가. 시전당 한 번, 재충전 4초. 최대 300. 상위 장비에 축적량 유지. 기력 챔피언 구매 불가."],
 [269,"조류의 검",2850,{"ad":38,"maxmp":300,"haste":15},"blade977",[268,122,108],0,"마력 축적: 마나 소모 스킬 +4, 3초 내 적 챔피언 피해 시 추가 +2. 재충전 4초, 최대 300. 기존 축적량 유지. 300에 도달하면 해일의 맹세로 각성."],
 [270,"푸른 연대기",2950,{"ap":60,"maxmp":320,"haste":15},"book977",[268,111,123],1,"마력 축적: 마나 소모 스킬 +4, 3초 내 적 챔피언 피해 시 추가 +2. 재충전 4초, 최대 300. 기존 축적량 유지. 300에 도달하면 별샘의 계시록으로 각성."],
 [271,"서리수호 방패",2800,{"maxhp":350,"maxmp":300,"armor":18,"mr":18,"haste":10},"ward977",[268,125,132],2,"마력 축적: 마나 소모 스킬 +4, 3초 내 적 챔피언 피해 시 추가 +2. 재충전 4초, 최대 300. 기존 축적량 유지. 300에 도달하면 심해의 성채로 각성."],
 [272,"해일의 맹세",2850,{"ad":38,"maxmp":300,"haste":15},"tideblade977",[268,122,108],0,"각성: 축적된 최대 마나 300 유지. 최대 마나의 1.4%만큼 공격력 증가. 챔피언에게 물리 피해 적중 시 12 + 최대 마나 1.2%의 추가 물리 피해. 1.6초."],
 [273,"별샘의 계시록",2950,{"ap":60,"maxmp":320,"haste":15},"starbook977",[268,111,123],1,"각성: 축적된 최대 마나 300 유지. 최대 마나의 1.8%만큼 주문력 증가. 챔피언 피해로 체력 30% 미만에 도달하면 70 + 최대 마나 9% 보호막을 3초간 획득. 60초."],
 [274,"심해의 성채",2800,{"maxhp":350,"maxmp":300,"armor":18,"mr":18,"haste":10},"deepward977",[268,125,132],2,"각성: 축적된 최대 마나 300 유지. 5 거리 내 적 챔피언의 피해로 체력 70% 미만에 도달하면 55 + 최대 마나 5.5% 보호막을 2.5초간 획득. 12초."]
]
const REWORK821=[[130,"독안개 렌즈",800,{"ap":25},"wound_ap821",[101],1,"맹독: 마법 피해로 적 챔피언의 받는 회복량을 3초간 40% 감소."],[131,"흑화의 낫",800,{"ad":15},"wound_ad821",[100],0,"부패: 물리 피해로 적 챔피언의 받는 회복량을 3초간 40% 감소."],[141,"혈맥을 꿰는 창",3200,{"ad":35,"as":0.25,"lifesteal":0.1},"blade821",[120,129,110],3,"혈맥 절단: 기본 공격에 대상 현재 체력의 근접 6% / 원거리 4% 추가 물리 피해. 미니언 최대 60."],[142,"적월의 반지",3250,{"ad":60,"lifesteal":0.17},"overheal821",[120,110,110],0,"핏빛 포화: 최대 체력을 초과하는 흡혈 회복을 최대 체력 8%까지 보호막으로 전환. 5초 유지."],[144,"은하의 심층핵",2900,{"ap":65,"maxmp":380,"haste":15},"echo821",[124,111],1,"은하 폭발: 마법 스킬 적중 시 대상과 주변 최대 3명에게 45 + 주문력 18% 마법 피해. 10초."],[147,"녹철 가시갑옷",2650,{"maxhp":250,"armor":60},"thorn821",[126,125],2,"독가시: 챔피언 기본 공격을 받으면 공격자의 회복량을 3초간 40% 감소시키고 10 + 추가 방어력 15% 마법 피해 반격."],[151,"독니 장총",3050,{"ad":35,"crit":0.25},"wound_crit821",[172,121,131],3,"부식 탄환: 방어력 25% 관통. 물리 피해로 3초간 회복량 40% 감소."],[152,"역병의 금서",2650,{"ap":60,"maxhp":200,"haste":15},"wound_ap821",[130,125],1,"맹독: 마법 피해로 적 챔피언의 받는 회복량을 3초간 40% 감소."],[162,"빙하 관통창",3000,{"ad":43,"haste":15},"glacier821",[121,122],0,"빙하 파쇄: 방어력 30% 관통. 체력 50% 미만 챔피언에게 물리 스킬 피해 시 1.2초 둔화."],[163,"별조각 활",2900,{"ad":30,"as":0.3,"crit":0.25},"salvo83",[128,129,100],3,"별조각: 챔피언 기본 공격 시 30 + 공격력 15% 추가 물리 피해. 8초."],[164,"해신의 연사궁",3000,{"ad":30,"as":0.35,"speed":0.1},"third821",[129,110],3,"파도 연사: 매 3번째 기본 공격에 45 + 공격력 25% + 대상 잃은 체력 2% 추가 물리 피해. 미니언 보너스 최대 100."],[166,"화염 용광로 갑옷",2900,{"maxhp":400,"armor":45},"furnace821",[126,125,102],2,"용광로: 교전 중 반경 3.5에 매초 15 + 추가 체력 2.5% 마법 피해. 근접 챔피언이 적 챔피언에게 물리·마법 스킬 적중 시 35 + 추가 체력 4% 추가 마법 피해(대상별 6초)."],[167,"용암 전투도끼",3200,{"ad":35,"maxhp":480},"hydra821",[125,110,102],0,"용암 파편: 평타 적중 시 주변 다른 적에게 공격력 25% + 최대 체력 1.2% 물리 피해."],[174,"혈월 방패검",3200,{"ad":52,"crit":0.25},"lifeline821",[172,110],0,"혈월 방호: 챔피언 피해로 체력 30% 이하가 될 때 140 + 추가 체력 12% 보호막. 3초 지속. 60초. 생명선 공유."],[177,"망각의 독니",2800,{"ad":48,"armor_pen":17},"shieldcut821",[178,121],0,"독니: 물리 피해 시 적 챔피언의 기존 및 새 보호막을 근접 50% / 원거리 35% 감소. 3초."],[179,"일식의 쌍날",3000,{"ad":50,"haste":15},"eclipse821",[178,122],0,"일식: 2초 내 동일 챔피언에게 기본 공격과 스킬을 모두 적중시키면 최대 체력 5% 물리 피해 및 100 + 추가 공격력 30% 보호막. 2초 지속. 8초."],[180,"부식의 전기톱",2800,{"ad":40,"maxhp":300,"haste":15},"wound_ad821",[131,125,122],0,"부패: 물리 피해로 적 챔피언의 받는 회복량을 3초간 40% 감소."],[181,"망령의 면갑",2900,{"ad":35,"armor_pen":11,"maxhp":270},"spellguard821",[178,125],0,"망령 결계: 첫 챔피언 스킬 피해를 무효화하고 동반 기절·둔화를 막음. 40초."],[182,"폭풍 쌍륜",2850,{"as":0.32,"crit":0.25,"speed":0.1},"multishot821",[128,129],3,"쌍륜 산개: 원거리 평타 시 전방 180°의 기본 공격 사거리 안에서 자신과 가까운 다른 적 최대 2명에게 공격력 32%의 물리 피해. 주 공격의 치명타 판정을 공유하며 대상별 적중 효과 적용. 시야 밖 적과 구조물 제외."],[183,"뇌광의 팔찌",3000,{"ad":45,"mr":45,"haste":15},"maw821",[110,127,108],0,"뇌광 생명선: 마법 피해로 체력 30% 이하가 될 때 160 + 추가 공격력 65% 보호막. 3초 지속. 60초. 생명선 공유."],[187,"별무덤 지팡이",3000,{"ap":65,"maxhp":250,"haste":12},"apburn821",[111,125],1,"별의 잔불: 마법 스킬 적중 시 3초 동안 대상 최대 체력 4.5% + 주문력 15% 마법 피해. 재적중 시 지속시간 갱신."],[188,"월하의 비파",3000,{"ad":48,"lifesteal":0.12,"haste":12},"raven821",[120,122,110],0,"달빛 파동: 기본 공격 시 대상 주변 다른 적에게 공격력 35% 물리 피해. 챔피언 적중 시 파동 피해의 일부 회복."],[189,"혈철 거갑",2950,{"maxhp":450,"armor":50},"impact979",[116,126,103],2,"충격 분산: 적 챔피언에게 받는 한 번의 물리 피해가 방어력 적용 후 최대 체력의 10% 이상이면 해당 피해 30% 감소. 10초."],[191,"항성의 천구",2850,{"ap":65,"maxmp":450,"haste":10},"manashield821",[111,124],1,"항성 보호막: 체력 30% 이하로 떨어질 때 현재 마나의 20%를 소비해 80 + 소비 마나 100% 보호막. 3초 지속. 60초. 기력 챔피언 제외."],[194,"심판의 권총",3050,{"ad":48,"crit":0.25,"armor_pen":7},"execute821",[172,110,108],0,"최후의 판결: 챔피언 피해 후 체력이 5% 미만이고 보호막이 없으면 처형. 직접 처치 시 추가 25골드."],[195,"흑왕의 왕관",2900,{"ad":43,"armor_pen":13},"glory821",[178,121],0,"흑왕의 위엄: 장착 중 챔피언 처치 +2, 어시스트 +1 영구 공격력. 최대 30."],[196,"흑철 파쇄도끼",3100,{"ad":40,"maxhp":370,"haste":15},"carve821",[110,125,122],0,"파쇄: 물리 피해 적중 시 대상 방어력 5% 감소, 최대 5스택(25%). 4초 지속. 아군도 혜택."],[197,"새벽의 전투망치",3000,{"ad":40,"maxhp":350,"haste":10},"sunder821",[120,125,102],0,"새벽의 일격: 대상별 첫 챔피언 평타에 공격력 35% 추가 물리 피해, 잃은 체력 7% + 20 회복. 대상별 8초."],[198,"용맹의 군기",3100,{"ad":43,"maxhp":330,"haste":20},"focus821",[110,125,122],0,"용맹: 챔피언 스킬 피해를 줄 때 4초간 스킬 피해 3% 증가, 최대 4스택(12%). 0.25초마다 최대 1스택."],[199,"천둥 기관갑",3000,{"ad":35,"maxhp":330,"as":0.2},"ultdrive821",[110,125,105],0,"천둥 가동: 궁극기 실제 발동 후 6초간 공격 속도 25% 증가 및 이동 가속. 25초."],[200,"사자의 방벽",2750,{"maxhp":360,"armor":45},"anticrit821",[126,125],2,"왕의 방패: 적 챔피언의 치명타 기본 공격 피해 25% 감소."],[201,"청금의 기사갑",2950,{"maxhp":280,"armor":30,"mr":45},"spellward821",[126,127],2,"청금 결계: 마법 피해를 연속으로 받을수록 해당 공격자의 마법 피해 4% 감소, 최대 4스택. 5초."],[202,"심연의 수정구",3100,{"ap":65,"maxhp":230,"haste":12},"mshred821",[111,125],1,"심연 균열: 마법 피해 시 마법 저항력 5% 감소, 최대 4스택(20%). 4초. 아군도 혜택."],[204,"분광 건틀릿",2900,{"as":0.35,"ad":20,"ap":20},"phantom821",[129,101,100],3,"분광 연격: 기본 공격마다 4초간 공격 속도 6% 증가, 최대 4스택. 최대 스택에서는 매 3번째 평타의 일부 적중 효과가 한 번 더 발동."],[206,"황혼의 균형추",3000,{"ad":30,"as":0.3},"balance821",[129,110],3,"황혼 균형: 평타로 마법 피해 15 추가. 챔피언 평타마다 5초간 방어력·마저 +4 또는 양쪽 관통 5%를 번갈아 획득. 각각 최대 3스택."]]
var item_burn821:Dictionary={}
var item_tick821=0.0
var bot83_shop_clock=0.0
var burn83={}
var burn_clock83=0.0

func _ready():
 super._ready()
 for row in BALANCE83:
  var a=item_spec(row[0]).duplicate(true)
  a[1]=row[1]; a[2]=row[2].duplicate(true); a[3]=row[3]; a[4]=row[4].duplicate(); a[5]=row[5]
  v71_catalog[row[0]]=a
 for row in REWORK821+GEAR951:
  v71_catalog[row[0]]=row.slice(1,7)
 v71_shop_sig=""

# Shared description format for shop, recipe cards, inventory and HUD.
func item_details(id:int)->String:
 var a=item_spec(id)
 if a.is_empty(): return "빈 슬롯"
 var lines:Array[String]=["%s  ·  %d G"%[a[0],a[1]],"능력치"]
 for k in ["ad","ap","maxhp","maxmp","armor","mr","as","crit","lifesteal","haste","armor_pen","magic_pen","speed"]:
  if not a[2].has(k): continue
  var value=float(a[2][k])
  var number="%.0f%%"%(value*100.0) if k in ["as","crit","lifesteal"] else ("%.2f"%value if k=="speed" else "%.0f"%value)
  lines.append("%s +%s"%[("치명타 확률" if k=="crit" else V71_STATS.get(k,k)),number])
 var ef:String=str(a[3])
 if not ef.is_empty():
  var active=ef in ["stasis","groupward83","teamrush83","cleanse83","teamheal76","heal","barrier","sprint"]
  lines.append("")
  lines.append("고유 사용 효과" if active else "고유 지속 효과")
  var desc:String=str(EXTRA_DESC83.get(ef,EFFECTS76.get(ef,D.EFFECT_NAMES.get(ef,ef))))
  for row in REWORK821+GEAR951:
   if row[0]==id: desc=str(row[7]); break
  if ef=="ap_amp": desc="성운 증폭: 총 주문력 30% 증가."
  if ef=="crit_amp": desc="치명타 피해 증폭: 치명타 피해가 200%에서 230%로 증가합니다."
  var colon=desc.find(": ")
  if colon>=0:
   lines.append(desc.substr(0,colon))
   desc=desc.substr(colon+2)
  for sentence in desc.split(". ",false):
   var clean=sentence.strip_edges()
   if clean.is_empty(): continue
   if clean.ends_with("."): clean=clean.left(-1)
   var cooldown=RegEx.new()
   cooldown.compile("^(대상별 )?([0-9]+(?:\\.[0-9]+)?초)(?: 재사용 대기시간)?$")
   var hit=cooldown.search(clean)
   if hit!=null:
    lines.append("재사용 대기시간: "+hit.get_string(2)+(" (대상별)" if not hit.get_string(1).is_empty() else ""))
   else:
    lines.append(clean+".")
 return "\n".join(lines)

const MANA_FAMILY977=[268,269,270,271,272,273,274]
const MANA_AWAKEN977={269:272,270:273,271:274}
func mana_item977(u):
 for id in inv(u):
  if id in MANA_FAMILY977: return id
 return -1

func mana_spend977(u,mana):
 if u.kind!="hero" or u.hero==0 or u.dead or mana_item977(u)<0 or int(u.get("mana_stack977",0))>=300: return
 if float(mana)<=float(u.mp) or match_time<float(u.get("mana_next977",-1.)): return
 u.mana_next977=match_time+4.
 u.mana_hit_until977=match_time+3.
 mana_advance977(u,4)

func mana_advance977(u,amount):
 if u.kind!="hero" or u.hero==0 or u.dead or mana_item977(u)<0: return
 var previous=int(u.get("mana_stack977",0))
 u.mana_stack977=mini(300,previous+amount)
 if u.mana_stack977==previous: return
 if not mana_awaken977(u): recalc(u)

func mana_awaken977(u)->bool:
 if int(u.get("mana_stack977",0))<300: return false
 var bag=inv(u)
 for i in range(bag.size()):
  if not MANA_AWAKEN977.has(bag[i]): continue
  bag[i]=MANA_AWAKEN977[bag[i]]
  u.shop_undo86=[]
  recalc(u)
  item_flash917(u,"manaedge83")
  effect(u.pos,1.1,Color("87e6ff"),.60)
  return true
 return false

func recalc(u:Dictionary,full:bool=false):
 var old_mp=float(u.mp)
 var old_max=float(u.maxmp)
 var old_hp=float(u.hp)
 var old_maxhp=float(u.maxhp)
 # These are not reset by the original base-stat rebuild.
 u.armor_pen=0.0
 u.magic_pen=0.0
 super.recalc(u,full)
 u.armor_pct83=.30 if "giant83" in u.get("v71_effects",[]) or "glacier821" in u.get("v71_effects",[]) else (.25 if "wound_crit821" in u.get("v71_effects",[]) else 0.0)
 if "glory821" in u.get("v71_effects",[]): u.ad+=float(u.get("glory_count821",0))
 if u.get("shrine980",0.)>match_time:
  if u.get("shrine_stat981","")=="ap": u.ap+=30.
  else: u.ad+=18.
 u.size979=1.
 if "pulse951" in u.get("v71_effects",[]):
  u.maxhp+=float(u.get("heart_growth979",0.))
  u.hp=u.maxhp if full else (0. if u.dead else clampf(old_hp+u.maxhp-old_maxhp,1.,u.maxhp))
  u.size979=1.+clampf(u.maxhp*.00003,0.,.30)
 u.magic_pct83=.30 if "voidpen83" in u.get("v71_effects",[]) else 0.0
 if u["range"]>3.0 and "longshot89" in u.get("v71_effects",[]): u["range"]+=.55
 var mana_item=mana_item977(u) if u.kind=="hero" and u.hero!=0 else -1
 if mana_item>=0:
  u.maxmp+=clampf(float(u.get("mana_stack977",0)),0.,300.)
  if mana_item==272: u.ad+=u.maxmp*.014
  if mana_item==273: u.ap+=u.maxmp*.018
  u.mp=u.maxmp if full else clampf(old_mp+u.maxmp-old_max,0.,u.maxmp)

func basic_attack(u:Dictionary,v:Dictionary):
 var before=shots.size()
 super.basic_attack(u,v)
 # Only a successfully released ranged basic attack can split.
 if shots.size()<=before or u.kind!="hero" or u["range"]<=3. or "multishot821" not in u.get("v71_effects",[]): return
 if v.kind in ["tower","core"] or shots[before].target!=v.id or shots[before].src!=u.id: return
 var forward:Vector3=v.pos-u.pos
 if forward.length_squared()<.000001: forward=Vector3(sin(u.yaw),0,cos(u.yaw))
 var critical=bool(shots[before].get("crit822",false))
 var bolt=u.ad*.32*(attack_crit_multiplier919(u) if critical else 1.)
 var first=null
 var second=null
 var d1=INF
 var d2=INF
 for id in units:
  var other=units[id]
  if id==v.id or other.team==u.team or other.dead or other.kind in ["tower","core"]: continue
  var offset:Vector3=other.pos-u.pos
  if forward.dot(offset)<0. or other.get("stasis83_until",0.)>match_time: continue
  var d=offset.length_squared()
  var reach=attack_distance(u,other)
  if d>reach*reach: continue
  if d>=d2 or not sees972(u,other): continue
  if d<d1:
   second=first
   d2=d1
   first=other
   d1=d
  else:
   second=other
   d2=d
 if first==null: return
 for other in [first,second]:
  if other==null: break
  projectile(u,other.pos,bolt,"physical",other.id,false,19.,.12)
  shots[-1].crit822=critical
  shots[-1].structure_ok=false
  shots[-1].item_secondary821=true
 item_flash917(u,"multishot821")

func damage(id:int,src:int,raw:float,dtype:String):
 var a:Dictionary=units.get(src,{})
 var v:Dictionary=units.get(id,{})
 if not v.is_empty() and (snow_immune985(v) or float(v.get("stasis83_until",0.0))>match_time): return
 if a.is_empty() or v.is_empty() or a.dead or v.dead or a.team==v.team or raw<=0.0:
  super.damage(id,src,raw,dtype)
  return
 var ef:Array=a.get("v71_effects",[])
 var df:Array=v.get("v71_effects",[])
 var hit=(attack_source or projectile_source) and dtype=="physical"
 var hero_hit=a.kind=="hero" and v.kind=="hero"
 if hero_hit and ("poison822" in ef or "carve821" in ef or "mshred821" in ef or "venom89" in ef): a.last_stack958=id
 var opening951=hero_hit and v.hp>=.70*v.maxhp
 var extra=0.0
 var physical_extra=0.0
 var before=float(v.hp)+float(v.shield)
 # Per-target hits apply to every bolt. Attacker counters and primed effects belong to the main attack.
 if hero_hit and not hit and dtype in ["physical","magic"] and "spellguard821" in df and ready76(v,"spellguard821",40):
  item_flash917(v,"spellguard821")
  v.spellblock_frame821=match_time; v.spellblock_stun821=v.stun; v.spellblock_slow821=v.slow
  effect(v.pos,1.1,Color("b586f5"),.4)
  return
 if hero_hit:
  if (dtype=="magic" and "wound_ap821" in ef) or (dtype=="physical" and ("wound_ad821" in ef or "wound_crit821" in ef)):
   v.wound71=match_time+3.0
   item_flash917(v,"wound_ap821" if dtype=="magic" else ("wound_crit821" if "wound_crit821" in ef else "wound_ad821"))
  if hit and ("thorn821" in df or "bramble83" in df): a.wound71=match_time+3.0
  if hit and "bramble83" in df: item_flash917(a,"bramble83")
  if dtype=="physical" and "shieldcut821" in ef:
   var cut=.50 if a["range"]<=3.0 else .35
   if float(v.get("shieldcut_until821",0.0))<=match_time:
    v.shield*=1.0-cut
    if v.shield>0.: item_flash917(v,"shieldcut821")
   v.shieldcut_until821=match_time+3.0; v.shieldcut_rate821=cut; v.shieldcut_seen821=v.shield
  if hit and "anticrit821" in df and item_crit822: raw*=.75; item_flash917(v,"anticrit821")
  if dtype=="physical" and "impact979" in df:
   var effective_armor=maxf(0.,v.armor*(1.-a.get("armor_pct83",0.))-a.get("armor_pen",0.))
   if raw*100./(100.+effective_armor)>=v.maxhp*.10 and ready76(v,"impact979",10.):
    raw*=.70
    item_flash917(v,"impact979")
  if hit and "pulse951" in ef and not item_secondary821 and a.get("heart_ready979_"+str(id),0.)>=2.9999 and match_time<=a.get("heart_linger979_"+str(id),-1.) and ready76(a,"pulse951_"+str(id),30.):
   var burst=70.+a.maxhp*.06
   raw+=burst
   var gain=burst*.05
   a.heart_growth979=float(a.get("heart_growth979",0.))+gain
   a.maxhp+=gain
   a.hp=minf(a.maxhp,a.hp+gain)
   a.size979=1.+clampf(a.maxhp*.00003,0.,.30)
   a["heart_ready979_"+str(id)]=0.
   a["heart_linger979_"+str(id)]=-1.
   emit_fx81("gear958_0",a.pos,3)
   item_flash917(a,"pulse951")

  if dtype=="magic" and "spellward821" in df:
   item_flash917(v,"spellward821")
   var key="spellward821_"+str(src)
   var previous:Dictionary=v.get(key,{})
   var n=mini(4,int(previous.get("count",0))+1) if float(previous.get("until",0.0))>match_time else 1
   v[key]={"count":n,"until":match_time+5.0}
   raw*=1.0-.04*n
  var bonus_ad=maxf(0.0,a.ad-D.HEROES[a.hero].ad-(a.level-1)*3.8)
  var lifeline=("lifeline821" in df or ("maw821" in df and dtype=="magic"))
  var defense=v.armor if dtype=="physical" else (v.mr if dtype=="magic" else 0.0)
  var predicted=raw*100.0/(100.0+maxf(0.0,defense))-v.shield
  if "tideblade977" in ef and dtype=="physical" and not item_secondary821 and ready76(a,"tideblade977",1.6):
   raw+=12.+a.maxmp*.012
   item_flash917(v,"manaedge83")
  if predicted>0. and "starbook977" in df and v.hp-predicted<v.maxhp*.30 and ready76(v,"starbook977",60.):
   v.shield=maxf(v.shield,70.+v.maxmp*.09)
   v.shield_time=maxf(v.shield_time,3.)
   item_flash917(v,"manashield821")
  if predicted>0. and "deepward977" in df and v.hp-predicted<v.maxhp*.70 and v.pos.distance_to(a.pos)<=5. and ready76(v,"deepward977",12.):
   v.shield=maxf(v.shield,55.+v.maxmp*.055)
   v.shield_time=maxf(v.shield_time,2.5)
   item_flash917(v,"lifeline821")
  if lifeline and predicted>0.0 and v.hp-predicted<v.maxhp*.30 and ready76(v,"lifeline821",60):
   var bonus_hp=maxf(0.0,v.maxhp-D.HEROES[v.hero].hp-(v.level-1)*79.0)
   var vad=maxf(0.0,v.ad-D.HEROES[v.hero].ad-(v.level-1)*3.8)
   v.shield=maxf(v.shield,160.0+vad*.65 if "maw821" in df and dtype=="magic" else 140.0+bonus_hp*.12)
   v.shield_time=maxf(v.shield_time,3.0)
   effect(v.pos,1.0,Color("b398f9"),.35)
   item_flash917(v,"maw821" if "maw821" in df and dtype=="magic" else "lifeline821")
  if "manashield821" in df and v.hero!=0 and v.hp-predicted<v.maxhp*.30 and ready76(v,"manashield821",60):
   item_flash917(v,"manashield821")
   var spent=v.mp*.20; v.mp-=spent
   v.shield=maxf(v.shield,80.0+spent); v.shield_time=maxf(v.shield_time,3.0)
  if dtype=="physical" and not hit and "glacier821" in ef and v.hp<v.maxhp*.5: v.slow=maxf(v.slow,1.2); item_flash917(v,"glacier821")
  if not hit and dtype in ["physical","magic"] and "focus821" in ef:
   item_flash917(a,"focus821")
   var focus=int(a.get("focus_stack821",0)) if float(a.get("focus_until821",0.0))>match_time else 0
   raw*=1.0+.03*focus
   if ready76(a,"focus821",.25): a.focus_stack821=mini(4,focus+1)
   a.focus_until821=match_time+4.0
  if dtype=="physical" and "carve821" in ef:
   item_flash917(v,"carve821")
   var carve=int(v.get("carve_stack821",0)) if float(v.get("carve_until821",0.0))>match_time else 0
   v.carve_stack821=mini(5,carve+1); v.carve_until821=match_time+4.0
  if dtype=="magic" and "mshred821" in ef:
   item_flash917(v,"mshred821")
   var shred=int(v.get("mshred_stack821",0)) if float(v.get("mshred_until821",0.0))>match_time else 0
   v.mshred_stack821=mini(4,shred+1); v.mshred_until821=match_time+4.0
  if "eclipse821" in ef and dtype in ["physical","magic"]:
   var key="eclipse821_"+str(id)
   var prev:Dictionary=a.get(key,{})
   if float(prev.get("until",0.0))>match_time and bool(prev.get("hit",hit))!=hit and ready76(a,"eclipse821",8):
    raw+=v.maxhp*.05 if dtype=="physical" else 0.0
    if dtype!="physical": physical_extra+=v.maxhp*.05
    a.shield=maxf(a.shield,100.0+bonus_ad*.30); a.shield_time=maxf(a.shield_time,2.0)
    a.erase(key)
    item_flash917(a,"eclipse821")
   else: a[key]={"until":match_time+2.0,"hit":hit}
 if hit and a.kind=="hero" and v.kind not in ["tower","core"]:
  var phantom=false
  if not item_secondary821 and "phantom821" in ef:
   var stacks=int(a.get("phantom_stack821",0)) if float(a.get("phantom_until821",0.0))>match_time else 0
   a.phantom_stack821=mini(4,stacks+1); a.phantom_until821=match_time+4.0
   if a.phantom_stack821>=4:
    a.phantom_hits821=int(a.get("phantom_hits821",0))+1
    phantom=a.phantom_hits821%3==0
    if phantom: item_flash917(v,"phantom821")
   else: a.phantom_hits821=0
  if "blade821" in ef:
   item_flash917(v,"blade821")
   var bonus=v.hp*(.06 if a["range"]<=3.0 else .04)
   raw+=(bonus if hero_hit else minf(60.0,bonus))*(2.0 if phantom else 1.0)
  if not item_secondary821 and "third821" in ef:
   a.third_hits821=int(a.get("third_hits821",0))+1
   if a.third_hits821%3==0:
    item_flash917(v,"third821")
    var bonus=45.0+a.ad*.25+(v.maxhp-v.hp)*.02
    raw+=bonus if hero_hit else minf(100.0,bonus)
  if "balance821" in ef:
   item_flash917(v,"balance821")
   extra+=15.0*(2.0 if phantom else 1.0)
   if hero_hit and not item_secondary821:
    var balance=int(a.get("balance_stack821",0)) if float(a.get("balance_until821",0.0))>match_time else 0
    a.balance_stack821=mini(6,balance+1); a.balance_until821=match_time+5.0
  if "sunder821" in ef and hero_hit and ready76(a,"sunder821_"+str(id),8):
   item_flash917(a,"sunder821")
   raw+=a.ad*.35; heal(a,20.0+(a.maxhp-a.hp)*.07)
  if phantom and "magic_hit" in ef: extra+=35.0
  if phantom and "arcbolt89" in ef: extra+=24.0+a.ap*.12
 if hero_hit and hit and "poison822" in ef:
  item_flash917(v,"poison822")
  var poison_key="poison:"+str(src)+":"+str(id)
  var previous:Dictionary=item_burn821.get(poison_key,{})
  var count=mini(4,int(previous.get("count",0))+1)
  a["poison958_"+str(id)]=[count,match_time+3.]
  item_burn821[poison_key]={"src":src,"id":id,"left":6,"raw":(6.0+a.ad*.03)*count*.5,"count":count}
 if hero_hit and hit and not item_secondary821 and "solar822" in ef and item_crit822 and ready76(a,"solar822",1): a.cd[3]=maxf(0.0,a.cd[3]-.5); item_flash917(a,"solar822")
 if hero_hit and dtype=="magic" and not hit and "apburn821" in ef:
  item_flash917(v,"apburn821")
  var burn_key=str(src)+":"+str(id)
  if item_burn821.has(burn_key):
   item_burn821[burn_key].left=6
  else: item_burn821[burn_key]={"src":src,"id":id,"left":6,"raw":(v.maxhp*.045+a.ap*.15)/6.0}
 if hero_hit:
  if "shieldspell976" in ef and dtype=="magic" and v.shield>0: raw+=minf(70.,minf(raw*.20,v.shield))
  if "helm976" in df:
   var count=0
   for foe in neighbors78(v.pos,5.0):
    if foe.kind=="hero" and foe.team!=v.team and not foe.dead and foe.pos.distance_to(v.pos)<=5.0: count+=1
   if count>=2: raw*=.92
  if v.hp/v.maxhp<.35:
   for ally in neighbors78(v.pos,5.0):
    if ally.id==v.id or ally.dead or ally.team!=v.team or ally.kind!="hero" or not "honey976" in ally.get("v71_effects",[]): continue
    if ready76(ally,"honey976",25.):
     v.shield=maxf(v.shield,75.+maxf(0.,ally.maxhp-D.HEROES[ally.hero].hp-(ally.level-1)*79.)*.08)
     v.shield_time=maxf(v.shield_time,2.)
     item_flash917(v,"lifeline821")
     break
  for unit in [a,v]:
   if match_time-float(unit.get("combat_end83",-100.0))>2.5: unit.combat_start83=match_time
   unit.combat_end83=match_time
  if dtype=="magic" and raw>0 and not item_secondary821:
   if "gala975" in ef: raw*=1.+clampf((v.maxhp-a.maxhp)/10000.,0.,.1)
   if "vortex975" in ef and a.pos.distance_to(v.pos)>=7.: raw*=1.09
   if "plume975" in ef and opening951 and ready76(a,"plume975",12):
    raw+=45.+a.ap*.12
    item_flash917(v,"ember83")
  if "fortress83" in df and match_time-float(v.get("combat_start83",match_time))>=4.0: raw*=.90; item_flash917(v,"fortress83")
  if hit and "plate83" in df: raw*=.92; item_flash917(v,"plate83")
  if dtype=="magic" and "veil83" in df and ready76(v,"veil83",12): raw*=.75; item_flash917(v,"veil83")
  if dtype=="magic" and "shockguard83" in df and ready76(v,"shockguard83",15):
   item_flash917(v,"shockguard83")
   v.shield=maxf(v.shield,75+v.level*3.0); v.shield_time=maxf(v.shield_time,2.0)
  if dtype=="magic" and "hexfinish83" in ef and v.hp<v.maxhp*.4: raw*=1.15; item_flash917(v,"hexfinish83")
  if dtype=="physical" and "giant83" in ef:
   var base_hp=D.HEROES[v.hero].hp+(v.level-1)*79.0
   if v.maxhp>base_hp: item_flash917(v,"giant83")
   raw*=1.0+clampf((v.maxhp-base_hp)/1250.0,0,1)*.12
  if hit:
   if not item_secondary821 and "salvo83" in ef and ready76(a,"salvo83",8): raw+=30+a.ad*.15; item_flash917(v,"salvo83")
   if "opening83" in ef and ready76(a,"opening83_"+str(id),10): raw+=a.ad*.35; item_flash917(v,"opening83")
   if not item_secondary821 and "fleet83" in ef and ready76(a,"fleet83",5): a.buff=maxf(a.buff,1.2); item_flash917(a,"fleet83")
   if not item_secondary821 and "manaedge83" in ef and ready76(a,"manaedge83",4): a.mp=minf(a.maxmp,a.mp+16); item_flash917(a,"manaedge83")
 if hit and a.kind=="hero" and v.kind not in ["tower","core"]:
  if "rapid83" in ef: extra+=18.0; item_flash917(v,"rapid83")
  if not item_secondary821 and "charged89" in ef and float(a.get("charge89",0.0))>=99.9:
   item_flash917(v,"charged89")
   a.charge89=0.0
   extra+=70+a.ad*.20
  if "moonhunt89" in ef and hero_hit and v.hp<v.maxhp*.4: raw*=1.12; item_flash917(v,"moonhunt89")
  if "tankbolt89" in ef: raw+=v.maxhp*.022 if hero_hit else minf(55.0,v.maxhp*.022); item_flash917(v,"tankbolt89")
  if "shieldshot89" in ef and v.shield>0: raw*=1.25; item_flash917(v,"shieldshot89")
  if "arcbolt89" in ef: extra+=24+a.ap*.12; item_flash917(v,"arcbolt89")
  if "venom89" in ef and hero_hit:
   var counter="venom89_"+str(id)
   a[counter]=int(a.get(counter,0))+1
   if int(a[counter])>=3:
    item_flash917(v,"venom89")
    a[counter]=0
    extra+=45+a.ad*.20
 if hero_hit and dtype=="magic" and not attack_source and not projectile_source and "ember83" in ef and ready76(a,"ember83_"+str(id),5):
  item_flash917(v,"ember83")
  burn83[id]={"src":src,"left":4,"damage":(v.maxhp*.02+a.ap*.12)/4.0}
 super.damage(id,src,raw,dtype)
 var dealt=maxf(0.0,before-float(v.hp)-float(v.shield))
 if dealt<=0.0: return
 if hero_hit and not item_secondary821 and match_time<=float(a.get("mana_hit_until977",-1.)):
  a.mana_hit_until977=-1.
  mana_advance977(a,2)
 if hero_hit and not hit and not item_secondary821 and "bloom976" in ef:
  var target={}
  for ally in neighbors78(a.pos,6.):
   if ally.kind!="hero" or ally.team!=a.team or ally.id==a.id or ally.dead or ally.hp>=ally.maxhp: continue
   if target.is_empty() or ally.hp/ally.maxhp<target.hp/target.maxhp: target=ally
  if not target.is_empty() and ready76(a,"bloom976",8.):
   heal(target,32.+a.ap*.12)
   item_flash917(target,"reap76")
 if hero_hit and hit and not v.dead and not item_secondary821 and "arm976" in ef and ready76(a,"arm976",4.):
  item_damage821(id,src,25.+a.armor*.12,"magic")
  item_flash917(v,"salvo83")
 if hero_hit and dtype=="magic" and not item_secondary821:
  if "jade975" in ef and not a.dead: heal(a,dealt*.07)
  if "snow975" in ef and not v.dead and ready76(a,"snow975",4):
   v.slow=maxf(v.slow,.8)
   item_flash917(v,"glacier821")
  if "wing975" in ef and not a.dead and ready76(a,"wing975",6):
   a.buff=maxf(a.buff,1.2)
   item_flash917(a,"fleet83")
 if hero_hit and not a.dead and dtype in ["physical","magic"] and not item_secondary821 and ("pulse951" in ef or "hammer951" in ef or "chime951" in ef or "crescent951" in ef):
  var melee=a["range"]<=3.
  var hp_bonus=maxf(0.,a.maxhp-D.HEROES[a.hero].hp-(a.level-1)*79.)
  var ad_bonus=maxf(0.,a.ad-D.HEROES[a.hero].ad-(a.level-1)*3.8)
  if melee and "hammer951" in ef:
   var mark="hammer_pair951_"+str(id)
   var last=a.get(mark,{})
   if last.get("until",0.)>match_time and last.hit!=hit and ready76(a,"hammer951_"+str(id),7.):
    physical_extra+=45.+ad_bonus*.45+hp_bonus*.04
    a.erase(mark)
    item_flash917(v,"hammer951")
   else: a[mark]={"until":match_time+4.,"hit":hit}
  if not hit and dtype=="magic" and "chime951" in ef and ready76(a,"chime951",9.):
   extra+=40.+a.ap*.2
   var friend=null
   for ally in units.values():
    if ally.team!=a.team or ally.kind!="hero" or ally.id==a.id or ally.dead or ally.hp>=ally.maxhp or ally.pos.distance_squared_to(a.pos)>36.: continue
    if friend==null or ally.hp/ally.maxhp<friend.hp/friend.maxhp: friend=ally
   if friend!=null:
    heal(friend,60.+a.ap*.25)
    item_flash917(friend,"lotus958")
   item_flash917(v,"chime951")
  if melee and not hit and dtype=="physical" and "crescent951" in ef and opening951 and ready76(a,"crescent951",10.):
   physical_extra+=45.+ad_bonus*.55
   item_flash917(v,"crescent951")
 if hero_hit and not hit and dtype in ["physical","magic"] and not v.dead and a["range"]<=3. and "furnace821" in ef and ready76(a,"furnace821_"+str(id),6.):
  extra+=35.+.04*maxf(0.,a.maxhp-D.HEROES[a.hero].hp-(a.level-1)*79.)
  item_flash917(v,"furnace821")
 if hero_hit and hit and "thorn821" in df and not a.dead:
  var extra_armor=maxf(0.0,v.armor-D.HEROES[v.hero].armor-(v.level-1)*3.0)
  item_damage821(src,id,10.0+extra_armor*.15,"magic")
  item_flash917(a,"thorn821")
 if hero_hit and "execute821" in ef:
  if not v.dead and not v.get("practice_dummy87",false) and v.shield<=0.0 and v.hp<v.maxhp*.05:
   v.hp=0.0; kill(v,src)
   item_flash917(v,"execute821")
   effect(v.pos,1.0,Color("f5c354"),.4)
 if hero_hit and dtype=="magic" and not hit and "echo821" in ef and ready76(a,"echo821",10):
  item_flash917(v,"echo821")
  var count=1
  if not v.dead: item_damage821(id,src,45.0+a.ap*.18,"magic")
  for other in neighbors78(v.pos,2.5):
   if other.id==id or other.pos.distance_squared_to(v.pos)>6.25: continue
   if other.dead or other.team==a.team or other.kind in ["tower","core"]: continue
   item_damage821(other.id,src,45.0+a.ap*.18,"magic"); count+=1
   if count>=4: break
 if hit and a.kind=="hero" and v.kind not in ["tower","core"]:
  if "hydra821" in ef or "raven821" in ef:
   var splash=0.0
   if "hydra821" in ef: splash+=a.ad*.25+a.maxhp*.012; item_flash917(v,"hydra821")
   if "raven821" in ef: splash+=a.ad*.35; item_flash917(v,"raven821")
   for other in neighbors78(v.pos,2.0):
    if other.id==id or other.dead or snow_immune985(other) or other.team==a.team or other.kind in ["tower","core"]: continue
    if other.pos.distance_squared_to(v.pos)>4.: continue
    item_damage821(other.id,src,splash,"physical")
    if "raven821" in ef and other.kind=="hero": heal(a,splash*.12)
 if hero_hit and hit and not a.dead and "siphon83" in ef and a.hp<a.maxhp*.5 and ready76(a,"siphon83",4): heal(a,25); item_flash917(a,"siphon83")
 if hero_hit and dtype=="physical" and not a.dead and "sustain83" in ef and a.hp<a.maxhp*.5: heal(a,dealt*.05); item_flash917(a,"sustain83")
 if physical_extra>0 and not v.dead: item_damage821(id,src,physical_extra,"physical")
 if extra>0 and not v.dead: item_damage821(id,src,extra,"magic")
 if hit and a.kind=="hero" and "cleave83" in ef and v.kind not in ["tower","core"]:
  for other in neighbors78(v.pos,2.0):
   if other.id!=id and not other.dead and not snow_immune985(other) and other.team!=a.team and other.pos.distance_to(v.pos)<=1.85:
    super.damage(other.id,src,a.ad*.30+a.maxhp*.01,"physical")
    item_flash917(v,"cleave83")

# Only timers created by a previous hit can enter this path. During flight,
# retain normal damage mitigation but do not trigger new hit/on-hit debuffs.
func periodic_damage985(id:int,src:int,raw:float,dtype:String,mode:int=0):
 if not units.has(id): return
 var target=units[id]
 if not snow_immune985(target):
  if mode==1: item_damage821(id,src,raw,dtype)
  elif mode==2: super.damage(id,src,raw,dtype)
  else: damage(id,src,raw,dtype)
  return
 var old_periodic=periodic_target985
 var old_attack=attack_source
 var old_projectile=projectile_source
 periodic_target985=id
 attack_source=false
 projectile_source=false
 super.damage(id,src,raw,dtype)
 attack_source=old_attack
 projectile_source=old_projectile
 periodic_target985=old_periodic

func item_damage821(id:int,src:int,raw:float,dtype:String):
 if units.has(id) and snow_immune985(units[id]): return
 var old_attack=attack_source; var old_proj=projectile_source
 attack_source=false; projectile_source=false
 super.damage(id,src,raw,dtype)
 attack_source=old_attack; projectile_source=old_proj

func item_ult821(u:Dictionary):
 if "ultdrive821" in u.get("v71_effects",[]) and ready76(u,"ultdrive821",25):
  u.ultdrive_until821=match_time+6.0; u.buff=maxf(u.buff,6.0)
  item_flash917(u,"ultdrive821")

func kill(v:Dictionary,src:int):
 var was_alive=not v.dead
 super.kill(v,src)
 if not was_alive or not v.dead or v.kind!="hero" or v.get("practice_dummy87",false): return
 for a in units.values():
  if a.kind!="hero" or a.dead or a.team==v.team: continue
  var ef:Array=a.get("v71_effects",[])
  if a.id==src and "execute821" in ef: a.gold+=25.0
  if a.id!=src and a.id not in v.get("assist975",[]): continue
  if "whip976" in ef:
   a.buff=maxf(a.buff,2.)
  if "study975" in ef:
   if a.hero!=0: a.mp=minf(a.maxmp,a.mp+a.maxmp*.12)
   for j in 3: a.cd[j]*=.85
   item_flash917(a,"manaedge83")
  if "glory821" in ef:
   item_flash917(a,"glory821")
   var gain=mini(2 if a.id==src else 1,30-int(a.get("glory_count821",0)))
   a.glory_count821=int(a.get("glory_count821",0))+gain; a.ad+=gain

func cast(u:Dictionary,i:int,p:Vector3):
 if i<0 or i>=6 or float(u.get("stasis83_until",0.0))>match_time: return
 var before=float(u.cd[i])
 super.cast(u,i,p)
 if i<4 and u.cd[i]>before: on_cast961(u,i)

func on_cast961(u,i):
 if i==3: item_ult821(u)
 if i==3 and "time975" in u.get("v71_effects",[]) and ready76(u,"time975",25):
  for j in 3: u.cd[j]*=.75
  item_flash917(u,"manashield821")
 if i<3 and "tide822" in u.get("v71_effects",[]):
  var target:Dictionary={}
  for ally in neighbors78(u.pos,5.0):
   if ally.id==u.id or ally.dead or ally.team!=u.team or ally.kind!="hero": continue
   if target.is_empty() or ally.hp/ally.maxhp<target.hp/target.maxhp: target=ally
  if not target.is_empty() and ready76(u,"tide822",10):
   target.tide_until822=match_time+4.0
   item_flash917(target,"tide822")
   effect(target.pos,.8,Color("73e9de"),.35)
 if "reservoir83" in u.get("v71_effects",[]) and u.mp<u.maxmp*.35 and ready76(u,"reservoir83",18):
  u.mp=minf(u.maxmp,u.mp+50)
  item_flash917(u,"reservoir83")

func item_active(u:Dictionary,i:int):
 if i<0 or i>=6 or u.dead or snow_immune985(u) or u.item_cd[i]>0 or inv(u)[i]<0: return
 var ef=item_spec(inv(u)[i])[3]
 if float(u.get("stasis83_until",0.0))>match_time: return
 if ef=="stasis":
  cancel_attack(u); cancel_skill75(u); pending_casts.erase(u.id)
  u.stasis83_until=match_time+2.0; u.stun=maxf(u.stun,2.0); u.target=0; u.dest=u.pos; u.attack_move=false
  u.item_cd[i]=90.0; effect(u.pos,1.2,Color("f5d985"),2.0)
  item_flash917(u,"stasis")
  return
 if ef not in ["groupward83","teamrush83","cleanse83"]:
  super.item_active(u,i)
  return
 var target:Dictionary=u
 var worst=-INF
 for v in neighbors78(u.pos,5.0):
  if v.kind!="hero" or v.dead or v.team!=u.team or v.pos.distance_to(u.pos)>5.0: continue
  if ef!="cleanse83": item_flash917(v,ef)
  if ef=="groupward83":
   v.shield=maxf(v.shield,100+u.maxhp*.04); v.shield_time=maxf(v.shield_time,3.0)
  elif ef=="teamrush83": v.buff=maxf(v.buff,3.0)
  else:
   var urgency=1.0-v.hp/v.maxhp+float(v.stun>0)*2.0+float(v.ignite>0)*.5
   if urgency>worst: worst=urgency; target=v
 if ef=="groupward83":
  u.shield=maxf(u.shield,100+u.maxhp*.04); u.shield_time=maxf(u.shield_time,3.0)
 elif ef=="teamrush83": u.buff=maxf(u.buff,3.0)
 else:
  target.stun=air_left980(target); target.slow=0.0; target.ignite=0.0
  heal(target,100+u.ap*.2)
 u.item_cd[i]=40.0 if ef=="teamrush83" else 45.0
 item_flash917(target if ef=="cleanse83" else u,ef)
 effect(u.pos,5.0,Color("b5e8bc"),.35)

func simulate(dt:float):
 # Recheck portal decisions during approach and channel; players are unaffected.
 for bot in units.values():
  if bot.dead or bot.kind!="hero" or bot.owner!=0: continue
  if not bot.get("portal70",false) and float(bot.get("portal_until",0.0))<=0.0: continue
  var finishes_now=float(bot.get("portal_until",0.0))>0.0 and float(bot.get("portal_until",0.0))<=match_time+dt
  if not finishes_now and float(bot.get("portal_check829",0.0))>match_time: continue
  bot.portal_check829=match_time+.35
  if not bot_portal829(bot):
   bot.portal70=false; bot.portal_until=0.0
   bot.dest=bot.pos; bot.target=0; bot.attack_move=false
   bot.portal_retry829=match_time+3.0
 # Capture previous CC before the simulation, so tenacity reduces applications once, not every frame.
 var cc={}
 for v in units.values():
  if v.kind=="hero" and not v.dead and "tenacity83" in v.get("v71_effects",[]): cc[v.id]=[v.stun,v.slow]
 super.simulate(dt)
 item_tick821-=dt
 var tick=item_tick821<=0.0
 if tick: item_tick821=.5
 for hero in units.values():
  if hero.kind!="hero" or hero.dead: continue
  if float(hero.get("spellblock_frame821",-1.0))==match_time:
   hero.stun=minf(hero.stun,float(hero.get("spellblock_stun821",0.0))); hero.slow=minf(hero.slow,float(hero.get("spellblock_slow821",0.0)))
  if float(hero.get("shieldcut_until821",0.0))>match_time:
   var seen=float(hero.get("shieldcut_seen821",0.0))
   if hero.shield>seen: hero.shield=seen+(hero.shield-seen)*(1.0-float(hero.get("shieldcut_rate821",.5)))
   hero.shieldcut_seen821=hero.shield
  var ef:Array=hero.get("v71_effects",[])
  # Charge each opponent independently; do not charge during the cooldown.
  if "pulse951" in ef:
   for enemy in units.values():
    if enemy.kind!="hero" or enemy.team==hero.team: continue
    var key="heart_ready979_"+str(enemy.id)
    var linger="heart_linger979_"+str(enemy.id)
    if enemy.dead or match_time<float(hero.get("item76_pulse951_"+str(enemy.id),-1.)):
     hero[key]=0.; hero[linger]=-1.
     continue
    if enemy.pos.distance_squared_to(hero.pos)<=49. and sees972(hero,enemy):
     hero[key]=minf(3.,float(hero.get(key,0.))+dt)
     hero[linger]=match_time+3.
    elif match_time>float(hero.get(linger,-1.)): hero[key]=0.
  if tick and "furnace821" in ef and match_time-float(hero.get("combat_end83",-100.0))<5.0:
   var extra_hp=maxf(0.0,hero.maxhp-D.HEROES[hero.hero].hp-(hero.level-1)*79.0)
   for enemy in neighbors78(hero.pos,3.5):
    if enemy.pos.distance_squared_to(hero.pos)>12.25: continue
    if enemy.dead or enemy.team==hero.team or enemy.kind in ["tower","core"]: continue
    item_damage821(enemy.id,hero.id,(15.0+extra_hp*.025)*.5,"magic")
    item_flash917(hero,"furnace821")
 if tick:
  for key in item_burn821.keys():
   var burn:Dictionary=item_burn821[key]
   if not units.has(burn.id) or units[burn.id].dead or not units.has(burn.src):
    item_burn821.erase(key); continue
   periodic_damage985(burn.id,burn.src,burn.raw,"magic",1)
   burn.left-=1
   if burn.left<=0:
    if key.begins_with("poison:") and units.has(burn.src): units[burn.src].erase("poison958_"+str(burn.id))
    item_burn821.erase(key)
 for hero in units.values():
  if hero.kind=="hero" and not hero.get("shop_undo86",[]).is_empty() and not shop_undo_valid86(hero):
   hero.shop_undo86=[]
 for id in cc:
  if not units.has(id): continue
  var v=units[id]
  if float(v.get("stasis83_until",0.0))>match_time: continue
  if v.stun>cc[id][0]+.005 or v.slow>cc[id][1]+.005: item_flash917(v,"tenacity83")
  if v.stun>cc[id][0]+.005: v.stun=maxf(air_left980(v),v.stun*.8)
  if v.slow>cc[id][1]+.005: v.slow*=.8
 burn_clock83-=dt
 if burn_clock83<=0.0:
  burn_clock83=.5
  for id in burn83.keys():
   var b=burn83[id]
   if not units.has(id) or units[id].dead or not units.has(b.src):
    burn83.erase(id)
    continue
   if float(units[id].get("stasis83_until",0.0))<=match_time: periodic_damage985(id,b.src,b.damage,"magic",2)
   b.left-=1
   if b.left<=0: burn83.erase(id)
 bot83_shop_clock-=dt
 if bot83_shop_clock<=0.0:
  bot83_shop_clock=1.0
  for u in units.values():
   if u.kind=="hero" and u.owner==0 and u.dead: bot_shop(u)

func clear_match():
 burn83.clear()
 item_burn821.clear(); item_tick821=0.0
 burn_clock83=0.0
 bot83_shop_clock=0.0
 super.clear_match()

func recommended73(hero:int)->Array:
 if hero in [1,10]: return [163,154,140,176,193,142]
 if hero in [4,8]: return [195,185,177,205,162,181]
 if hero in [3,9]: return [144,153,187,145,157,146]
 if hero in [2,6]: return [200,155,166,149,148,147]
 if hero in [5,11]: return [203,160,169,170,207,150]
 return [196,155,197,198,167,199]

func role_build951(u:Dictionary)->Array:
 var role=u.get("role951","")
 if u.hero==2 and role=="전사": return [197,155,251,196,166,149]
 if u.hero==0 and role=="암살자": return [253,185,179,177,162,198]
 if u.hero in [2,6]: return [250,155,166,189,149,200]
 if u.hero in [0,7]: return [196,155,251,198,167,199]
 if u.hero in [4,8]: return [195,185,253,177,162,181]
 var plan=recommended73(int(u.hero))
 if u.hero in [5,11]: plan[3]=252
 return plan

func bot_shop(u:Dictionary):
 if not shop_allowed(u): return
 var plan=role_build951(u)
 var magic=0
 var tank=0
 for v in units.values():
  if v.kind!="hero" or v.team==u.team: continue
  if v.hero in [3,5,9,11]: magic+=1
  if v.get("role951","") in ["전사","탱커"] or (not v.has("role951") and v.hero in [2,6,7]): tank+=1
 if u.hero in [5,11]:
  plan[2]=187 if tank>=2 or u.hero==11 else 144
  if magic>=3: plan[4]=170
 if u.hero in [2,6] and magic==0: plan[5 if u.get("role951","")=="전사" else 4]=147
 if u.hero in [2,6,0,7] and u.get("role951","")!="암살자" and magic>=3 and not 155 in inv(u): plan[1]=156
 if u.hero in [1,10]:
  # Keep core choices stable while components are being bought.
  if tank<2: plan[2]=211
  if u.hero==10 and tank>=2: plan[3]=141
  plan[4]=176 if tank>=2 else (151 if magic>=2 else 193)
 if u.hero in [3,9]:
  plan=plan.duplicate()
  plan[2]=259 if tank>=2 else (261 if u.hero==3 else 254)
 if u.hero in [3,9] and magic>=3 and not 146 in inv(u): plan[5]=202
 if u.hero in [5,11]: plan[4]=263 if tank>=2 else 264
 if u.get("role951","")=="탱커" and tank>=2: plan[5]=267
 if u.get("role951","")=="암살자" and tank<2: plan[5]=265
 if u.hero in [3,9,2,6,1,7,10] and (u.id+u.hero)%3==0:
  plan=plan.duplicate()
  plan[0]=270 if u.hero in [3,9] else (271 if u.hero in [2,6] else 269)
  if match_time<450. and mana_item977(u)<0 and u.gold>=450 and inv(u).has(-1): purchase(u,268)
 # Do not change a completed slot or buy multiple types of boots.
 for id in plan:
  if id in inv(u) or (MANA_AWAKEN977.has(id) and MANA_AWAKEN977[id] in inv(u)): continue
  if item_spec(id)[5]==4:
   var has_boot=false
   for held in inv(u):
    if held>=0 and held!=109 and item_spec(held)[5]==4: has_boot=true
   if has_boot: continue
  purchase_path75(u,id)
  return

# Current usable abilities, not just maximum mana or HP. Account for shared
# resource budgets and champion-specific ammunition without disabling autos.
func combat_readiness984(v:Dictionary)->float:
 var resource=maxf(0.,float(v.mp))+(12. if v.hero==0 else 0.)
 var ready=0.
 var maximum=0.
 for i in [0,2,1,3]:
  if skill_rank(v,i)<=0: continue
  var weight=1.5 if i==3 else (1.15 if i==0 else 1.)
  maximum+=weight
  var cost=float(D.HEROES[v.hero].cost[i])
  if v.cd[i]>1.6 or resource<cost: continue
  resource-=cost
  ready+=weight*(1.-clampf(v.cd[i],0.,1.6)*.3)
 var value=ready/maxf(1.,maximum)
 if v.hero==1:
  var ammo=float(v.get("ammo",6))/6.
  value=value*.62+ammo*.38
 return clampf(value,0.,1.)

func bot_power83(v:Dictionary)->float:
 var bulk=clampf((v.maxhp-600.-79.*(v.level-1))*.00018+(v.armor+v.mr-50.-4.5*(v.level-1))*.0015,0.,.65)
 var ready=combat_readiness984(v)
 var spell_weight=.42 if v.hero in [0,3,5,9,11] else (.17 if v.hero in [1,10] else .27)
 var resource_factor=(1.-spell_weight)+spell_weight*ready
 if v.hero==1 and v.get("ammo",6)==0 and v.cd[2]>1.6: resource_factor*=.75
 var control=1.-clampf(v.stun*.14,0.,.30)
 return (.40+.60*clampf((v.hp+v.shield)/maxf(v.maxhp,1.0),0,1.2))*(.65+v.level*.035+v.ad*.003+v.ap*.0017+bulk)*resource_factor*control

func bot_move83(u:Dictionary,p:Vector3,state:String):
 var goal=clamp_pos(p)
 var old_state=str(u.get("bot83_state",""))
 var stable=["대형 유지","웨이브 동행","포탑 진입 준비","공성 대기","아군 전진","후열 재정렬","아군 합류","교전 대기","안전 합류","안전 대기","전열 전개","지원 전개"]
 var emergency=state in ["안전 후퇴","포탑 이탈","후퇴","회피"]
 var old_emergency=old_state in ["안전 후퇴","포탑 이탈","후퇴","회피"]
 var side=1. if u.team==0 else -1.
 if emergency:
  # Maintain the chosen escape direction for at least one second unless
  # a newly chosen point is substantially safer.
  if old_emergency and match_time<u.get("intent981",0.) and u.pos.distance_to(u.dest)>1.1 and u.dest.distance_to(goal)<5.:
   return
  u.retreat981=maxf(u.get("retreat981",0.),match_time+1.55)
 elif old_emergency and match_time<u.get("retreat981",0.) and u.pos.distance_to(u.dest)>.7:
  return
 if state in stable and old_state in stable:
  if u.target==0 and match_time<u.get("intent981",0.) and u.pos.distance_to(u.dest)>.70 and unsafe_tower(u,u.dest).is_empty(): return
  # No pointless reverse towards the reference ally: hold position and let
  # the formation catch up, unless retreating for a specific threat.
  if (goal.x-u.pos.x)*side<-.45 and state not in ["후열 재정렬"]:
   goal.x=u.pos.x
   if u.dest.distance_to(u.pos)>.75 and (u.dest.x-u.pos.x)*side>.65 and unsafe_tower(u,u.dest).is_empty(): return
  if u.dest.distance_to(goal)<.85 and u.target==0: return
 if old_state!=state or u.dest.distance_to(goal)>1.25:
  u.intent981=match_time+(1.15 if state in stable or emergency else .65)
 u.target=0
 u.attack_move=false
 if u.dest.distance_to(goal)>3.5:
  u.nav_stuck827=0.
  u.nav_obstacle827=0
 u.dest=u.pos if u.pos.distance_to(goal)<.45 else goal
 u.bot83_state=state

func bot_attack83(u:Dictionary,v:Dictionary,state:String):
 if v.dead: return
 if v.kind=="hero" and not siege_champion_safe984(u,v):
  if u.target==v.id: cancel_attack(u); u.target=0; u.dest=u.pos
  return
 if v.kind=="hero" and sees972(u,v):
  u.seen978={"id":v.id,"p":v.pos,"time":match_time}
 if u.target!=v.id:
  # Keep a viable farming target until its windup or approach completes;
  # champion engagements and urgent retreats may always interrupt it.
  var current=units.get(u.target,{})
  if v.kind in MINIONS72 and current.get("kind") in MINIONS72 and not current.dead and u.pos.distance_to(current.pos)<attack_distance(u,current)+2. and match_time<u.get("farm_hold981",0.) and u.get("nav_stuck827",0.)<.65:
   return
  u.nav_stuck827=0.
  u.nav_obstacle827=0
  if v.kind in MINIONS72: u.farm_hold981=match_time+.85
 u.target=v.id
 u.attack_move=false
 u.dest=u.pos if u.pos.distance_to(v.pos)<=attack_distance(u,v) else v.pos
 u.bot83_state=state

func bot_ready83(u:Dictionary,i:int)->bool:
 return not u.dead and u.cd[i]<=0 and not u.has("cast75") and (i>=4 or (skill_rank(u,i)>0 and u.mp>=D.HEROES[u.hero].cost[i]))

func bot_cast83(u:Dictionary,i:int,p:Vector3)->bool:
 if not bot_ready83(u,i) or float(u.get("stasis83_until",0.0))>match_time: return false
 var before=float(u.cd[i])
 cast(u,i,clamp_pos(p))
 return u.has("cast75") or u.cd[i]>before

func bot_use_spell83(u:Dictionary,sp:int,p:Vector3)->bool:
 for i in range(2):
  if u.spells[i]==sp and bot_cast83(u,i+4,p): return true
 return false

func bot_item83(u:Dictionary,allies:Array,enemy:Dictionary):
 var hp=u.hp/u.maxhp
 for i in range(6):
  var id=int(inv(u)[i])
  if id<0 or u.item_cd[i]>0: continue
  var ef=item_spec(id)[3]
  var urgent=0
  var wounded=0
  for v in allies:
   if v.pos.distance_to(u.pos)>4.5: continue
   if v.hp/v.maxhp<.6: wounded+=1
   if v.hp/v.maxhp<.35 or v.stun>.3: urgent+=1
  if (ef=="stasis" and hp<.16 and not enemy.is_empty()) or (ef in ["heal","barrier"] and hp<.40) or (ef=="teamheal76" and (wounded>=2 or hp<.38)) or (ef=="groupward83" and (urgent>=1 or hp<.42) and not enemy.is_empty()) or (ef=="cleanse83" and urgent>=1) or (ef=="teamrush83" and not enemy.is_empty() and hp<.40):
   item_active(u,i)
   return

# Decisions use only visible enemies, allied units and actual incoming attacks.
func bot_threat829(u:Dictionary,window:float=.65)->Dictionary:
 var best={}
 var soon=window+.001
 for shot in shots:
  if int(shot.get("team",u.team))==u.team or float(shot.get("life",0.0))<=0.0: continue
  var speed=maxf(.1,float(shot.get("speed",16.0)))
  var offset:Vector3=u.pos-shot.pos
  var eta=offset.length()/speed
  if eta>soon or eta>float(shot.life): continue
  if int(shot.get("target",0))==u.id or (offset.dot(shot.dir)>=0.0 and (offset-shot.dir*offset.dot(shot.dir)).length()<radius(u)+float(shot.width)+.18):
   best={"point":shot.pos,"eta":eta,"raw":float(shot.damage)}
   soon=eta
 for v in neighbors78(u.pos,9.0):
  if v.dead or v.team==u.team or not sees972(u,v): continue
  if pending.has(v.id):
   var attack:Dictionary=pending[v.id]
   if int(attack.target)==u.id and float(attack.time)<=soon:
    var travel=v.pos.distance_to(u.pos)/16.0 if v["range"]>3.0 else 0.0
    var eta=maxf(0.0,float(attack.time))+travel
    if eta<=soon:
     best={"point":v.pos,"eta":eta,"raw":float(v.ad)}
     soon=eta
  if v.kind=="hero" and v.has("cast75"):
   var cast_info:Dictionary=v.cast75
   var slot=int(cast_info.i)
   var eta=maxf(0.0,float(cast_info.end)-match_time)
   if slot<0 or slot>=4 or eta>soon: continue
   var mode=str(AIM_KIND[v.hero][slot])
   var r=float(RANGES[v.hero][slot])
   var hit=int(cast_info.target)==u.id
   if mode=="area": hit=hit or u.pos.distance_to(cast_info.p)<2.4
   elif mode=="line":
    var dir:Vector3=(cast_info.p-v.pos).normalized()
    hit=hit or (dir.length_squared()>.1 and segment_dist(u.pos,v.pos,v.pos+dir*r)<radius(u)+.55)
   elif mode=="cone": hit=hit or (u.pos.distance_to(v.pos)<=r and (u.pos-v.pos).normalized().dot((cast_info.p-v.pos).normalized())>.65)
   elif mode=="self" and r>0: hit=hit or u.pos.distance_to(v.pos)<r
   if hit:
    best={"point":v.pos,"eta":eta,"raw":v.ad+v.ap*.5+55.0}
    soon=eta
 return best

# Return to the lane quickly unless a real defensive or landing risk overrides it.
func bot_base_threat830(u:Dictionary,landing:Vector3)->Dictionary:
 var side=1.0 if u.team==0 else -1.0
 var core:Dictionary={}
 var twins_alive=0
 for v in units.values():
  if v.team!=u.team: continue
  if v.kind=="core": core=v
  elif v.kind=="tower" and not v.dead and tier81(v)==3: twins_alive+=1
 var best:Dictionary={}
 var best_score=-INF
 for v in units.values():
  if v.dead or v.team==u.team or v.kind not in ["hero","melee","caster","siege"] or not sees972(u,v): continue
  var behind_exit=(v.pos.x-landing.x)*side< -2.0
  var core_dist=INF if core.is_empty() else v.pos.distance_to(core.pos)
  var near_base=core_dist<(18.0 if twins_alive==0 else 10.0)
  # Enemy units behind the destination should not be skipped during a push into base.
  if not near_base and not (behind_exit and absf(v.pos.z)<12.0 and v.pos.distance_to(u.pos)<16.0): continue
  var score=20.0-minf(20.0,core_dist)*.55-v.pos.distance_to(u.pos)*.18
  if v.kind=="hero": score+=5.0
  if v.kind=="siege": score+=2.0
  if score>best_score: best=v; best_score=score
 return best

func bot_portal829(u:Dictionary)->bool:
 if u.dead or u.stun>0 or not portal_access(u) or portals.size()<=u.team or not is_instance_valid(portals[u.team]): return false
 if u.hp/u.maxhp<.40: return false
 var landing=portal_destination(u.team)
 var gate:Vector3=portals[u.team].position
 if not unsafe_tower(u,landing).is_empty() or not unsafe_tower(u,gate).is_empty(): return false
 var side=1.0 if u.team==0 else -1.0
 var forward=(landing.x-u.pos.x)*side
 if forward<5.0: return false
 if not bot_base_threat830(u,landing).is_empty(): return false
 var friendly=bot_power83(u)
 var hostile=0.0
 var nearest_enemy=INF
 var nearest_minion=INF
 var enemy_wave=0
 var allied_wave=0
 var enemy_ahead=0
 var allies_ahead=0
 var frontline=-INF
 for v in units.values():
  if v.dead or v.id==u.id: continue
  var at_landing=v.pos.distance_to(landing)
  var ahead=(v.pos.x-landing.x)*side
  var exit_zone=ahead>=-4.0 and ahead<=15.0 and absf(v.pos.z-landing.z)<9.0
  if v.team==u.team:
   if v.kind=="hero" and (at_landing<11.0 or exit_zone):
    friendly+=bot_power83(v)
    allies_ahead+=1
   if v.kind in MINIONS72:
    frontline=maxf(frontline,v.pos.x*side)
    if at_landing<12.0 or exit_zone: allied_wave+=1
  elif sees972(u,v):
   if v.kind=="hero":
    if v.pos.distance_to(u.pos)<6.0 or v.pos.distance_to(gate)<5.0: return false
    nearest_enemy=minf(nearest_enemy,at_landing)
    if at_landing<11.0 or exit_zone:
     hostile+=bot_power83(v)
     enemy_ahead+=1
   elif v.kind in MINIONS72:
    nearest_minion=minf(nearest_minion,at_landing)
    if at_landing<9.0 or exit_zone: enemy_wave+=1
 # An enemy at the exit requires a favorable local fight, not an automatic ban.
 if nearest_enemy<3.5 and (allies_ahead==0 or hostile>friendly*.75): return false
 if enemy_ahead>allies_ahead+1 and nearest_enemy<10.: return false
 if enemy_ahead>0 and (hostile>friendly*1.10 or (allies_ahead==0 and allied_wave==0 and u.hp/u.maxhp<.70)): return false
 if enemy_wave>allied_wave+3 and enemy_ahead>0 and hostile>friendly*.7: return false
 if nearest_minion<2.4 and enemy_wave>=5 and allied_wave==0 and u.hp/u.maxhp<.65: return false
 # Empty exit: advance directly even before the first allied wave reaches it.
 # A friendly wave behind the exit is not a reason to walk the entire lane.
 var goal=landing+Vector3(side*8.0,0,0)
 if frontline>landing.x*side: goal.x=maxf(goal.x*side,frontline-1.5)*side
 if enemy_wave>0 or enemy_ahead>0: goal.x=landing.x+side*4.0
 goal=clamp_pos(goal)
 var speed=maxf(1.0,float(u.speed))
 var walk=u.pos.distance_to(goal)/speed
 var remaining=2.0
 var channel=float(u.get("portal_until",0.0))
 if channel>0.0: remaining=maxf(0.0,channel-match_time)
 var teleport=(0.0 if channel>0.0 else u.pos.distance_to(gate)/speed)+remaining+landing.distance_to(goal)/speed
 return walk-teleport>.25

func bot_support83(u:Dictionary,allies:Array,enemies:Array)->bool:
 if u.hero not in [5,11]: return false
 var target:Dictionary={}
 var shield_target:Dictionary={}
 var heal_score=0.0
 var shield_score=0.0
 var injured=0
 var pressured=0
 var critical=false
 var missing=0.0
 for v in allies:
  if v.dead: continue
  var dist=u.pos.distance_to(v.pos)
  if dist>7.0: continue
  var loss=1.0-v.hp/v.maxhp
  var enemy_near=false
  for e in enemies:
   if e.pos.distance_to(v.pos)<maxf(3.8,attack_distance(e,v)+.4): enemy_near=true; break
  var threat=bot_threat829(v,.6)
  var pressure=enemy_near or not threat.is_empty()
  if dist<=6.0:
   if loss>.32: injured+=1
   if pressure: pressured+=1
   missing+=maxf(0.0,v.maxhp-v.hp)
   if (loss>.60 and pressure) or v.stun>.5: critical=true
  var hs=loss+(.18 if pressure else 0.0)+(.1 if v.id!=u.id else 0.0)
  if loss>.16 and hs>heal_score:
   heal_score=hs; target=v
  var ss=loss*.7+(.55 if pressure else 0.0)+(.15 if v.id!=u.id else 0.0)
  if pressure and v.shield<35 and ss>shield_score:
   shield_score=ss; shield_target=v
 if u.hero==5 and (critical or (injured>=2 and missing>360.0)) and bot_cast83(u,3,u.pos): return true
 if u.hero==11 and (critical or pressured>=2) and bot_cast83(u,3,u.pos): return true
 if not target.is_empty() and heal_score>.30 and bot_cast83(u,1,target.pos): return true
 if u.hero==5 and not shield_target.is_empty() and shield_score>.64 and bot_cast83(u,2,shield_target.pos): return true
 if u.hero==11:
  for e in enemies:
   if e.pos.distance_to(u.pos)<3.3 and (u.hp/u.maxhp<.6 or not shield_target.is_empty() or e["range"]<3.0):
    if bot_cast83(u,2,u.pos): return true
 return false

func bot_dash_safe829(u:Dictionary,point:Vector3,distance:float,enemies:Array,advantage:float)->bool:
 var landing=clamp_pos(u.pos.move_toward(point,distance))
 if not enemy_tower_zone984(u,landing).is_empty(): return false
 if not unsafe_tower(u,landing).is_empty() or not hard_clear78(u,landing): return false
 if u.hero not in [0,1] and sweep_solid980(u,u.pos,landing).distance_to(landing)>.15: return false
 if u.hero in [0,1] and wall_dash_landing985(u,landing).distance_to(landing)>.15: return false
 var friendly=1
 var hostile=0
 var friendly_power=bot_power83(u)
 var hostile_power=0.
 for v in enemies:
  if v.dead or v.pos.distance_to(landing)>maxf(4.,attack_distance(v,u))+v.speed*.8: continue
  hostile+=1; hostile_power+=bot_power83(v)
 for v in neighbors78(landing,8.):
  if v.dead or v.kind!="hero" or v.team!=u.team or v.id==u.id or v.hp<v.maxhp*.4 or v.stun>.3: continue
  if v.pos.distance_to(landing)>minf(7.,maxf(4.,v["range"])+v.speed*.8): continue
  friendly+=1; friendly_power+=bot_power83(v)
 return friendly>=hostile and friendly_power>=hostile_power*.95 and u.hp/u.maxhp>.52 and advantage>-.35

func bot_aim829(u:Dictionary,e:Dictionary,i:int)->Vector3:
 var dist=u.pos.distance_to(e.pos)
 var speed=31.0 if u.hero==1 and i==0 else (26.0 if u.hero==10 else (22.0 if u.hero in [1,8] else (17.0 if u.hero==5 else (18.0 if u.hero==11 else 16.0))))
 var mode=str(AIM_KIND[u.hero][i])
 var lead=skill_cast_time75(int(u.hero),i)
 if mode in ["line","cone"] and (u.hero not in [0,2] or mode=="line"): lead+=dist/speed
 var aim:Vector3=e.pos
 if e.moving and e.stun<=0 and difficulty>=1:
  aim+=Vector3(sin(e.yaw),0,cos(e.yaw))*e.speed*clampf(lead,.03,.80)*.80
 return clamp_pos(aim)

func bot_line_clear829(u:Dictionary,e:Dictionary,aim:Vector3)->bool:
 # Non-piercing Q skills should not be wasted on an intervening minion.
 if u.hero not in [1,3,6]: return true
 for v in neighbors78(u.pos,u.pos.distance_to(aim)+1.0):
  if v.dead or v.team==u.team or v.id==e.id or v.kind in ["tower","core"]: continue
  if v.pos.distance_to(u.pos)<e.pos.distance_to(u.pos)-.6 and segment_dist(v.pos,u.pos,aim)<radius(v)+.30:
   if u.hero==6 and v.pos.distance_squared_to(aim)<=2.25*2.25: continue
   return false
 return true

func bot_aoe829(u:Dictionary,e:Dictionary,enemies:Array,i:int,r:float)->Dictionary:
 var best={"point":bot_aim829(u,e,i),"count":0,"score":-INF}
 for v in enemies:
  if v.dead: continue
  var center=bot_aim829(u,v,i)
  if u.hero==2 and i==3: center=u.pos.move_toward(center,7.49)
  elif center.distance_to(u.pos)>float(RANGES[u.hero][i]): continue
  var count=0
  var score=0.0
  for other in enemies:
   if not other.dead and bot_aim829(u,other,i).distance_to(center)<=r:
    count+=1; score+=1.0+(1.0-other.hp/other.maxhp)*.35
  if score>float(best.score): best={"point":center,"count":count,"score":score}
 return best

func bot_escape83(u:Dictionary,enemy:Dictionary,allies:Array,danger:Dictionary):
 var side=1.0 if u.team==0 else -1.0
 var p=u.pos+Vector3(-side*5.0,0,clampf(u.pos.z*.15,-1,1))
 if not enemy.is_empty() and u.pos.distance_to(enemy.pos)<7.0:
  var away=(u.pos-enemy.pos).normalized()
  p=u.pos+(away+Vector3(-side*.9,0,0)).normalized()*5.0
 if not danger.is_empty():
  p=danger.pos+(u.pos-danger.pos+Vector3(-side*.1,0,0)).normalized()*(danger["range"]+2.2)
 # Prefer the ally-side route, but never stop next to a threat to regroup.
 var best=clamp_pos(p)
 var best_score=-INF
 for offset in [Vector3.ZERO,Vector3(0,0,2.8),Vector3(0,0,-2.8),Vector3(-side*3.0,0,0)]:
  var q=clamp_pos(p+offset)
  if not unsafe_tower(u,q).is_empty(): continue
  var score=(u.pos.x-q.x)*side*.35
  if not enemy.is_empty(): score+=q.distance_to(enemy.pos)
  if score>best_score: best_score=score; best=q
 if u.hp/u.maxhp<.30 or (not danger.is_empty() and danger.target==u.id):
  if bot_use_spell83(u,3,u.pos): return
  if bot_use_spell83(u,1,u.pos): return
 if not enemy.is_empty() and u.pos.distance_to(enemy.pos)<4.0:
  if bot_use_spell83(u,6,enemy.pos): return
 if u.hero in [0,1,2,3,4,6,7,8,10] and (not enemy.is_empty() or not danger.is_empty()):
  var landing=clamp_pos(u.pos.move_toward(best,float(RANGES[u.hero][2])))
  if not blocked(u,landing,u.pos) and unsafe_tower(u,landing).is_empty() and (enemy.is_empty() or landing.distance_to(enemy.pos)>u.pos.distance_to(enemy.pos)+.9):
   var aim_at=u.pos-(best-u.pos) if u.hero==10 else best
   if bot_cast83(u,2,aim_at): return
 if u.hp/u.maxhp<.18 and (not enemy.is_empty() or not danger.is_empty()):
  if bot_use_spell83(u,0,best): return
 bot_move83(u,best,"후퇴")

# The roll always travels the full distance. Score the actual endpoint, not the cursor.
func reload_angle934(u,e,enemies,reach):
 if not bot_ready83(u,2) or u.get("reload_end",0.)>match_time and u.reload_end-match_time<=.5:return false
 var aim=(e.pos-u.pos).normalized()
 var best=INF
 var goal=u.pos
 for angle in [1.13,-1.13,1.52,-1.52,1.90,-1.90,PI]:
  var dir=aim.rotated(Vector3.UP,angle)
  var landing=kane_landing913(u,dir)
  var distance=landing.distance_to(e.pos)
  if distance<3.2 or distance>reach-.16 or landing.distance_to(u.pos)<1.:continue
  var score=absf(distance-(reach-.8))+.07*absf(landing.z)
  if score>=best or not unsafe_tower(u,landing).is_empty():continue
  var clear=true
  for foe in enemies:
   if foe.dead:continue
   if foe.pos.distance_squared_to(landing)<9. or segment_dist(foe.pos,u.pos,landing)<1.1:
    clear=false
    break
  if clear:
   best=score
   goal=landing
 return best<INF and bot_cast83(u,2,goal)

func bot_fight83(u:Dictionary,e:Dictionary,enemies:Array,advantage:float)->bool:
 var dist=u.pos.distance_to(e.pos)
 var hp=u.hp/u.maxhp
 var target_hp=e.hp/e.maxhp
 var hero=int(u.hero)
 var attack_range=attack_distance(u,e)
 var approach=e.pos+(u.pos-e.pos).normalized()*maxf(.4,attack_range-.15)
 var safe=unsafe_tower(u,approach).is_empty()
 var threat=bot_threat829(u)
 var pressure=not threat.is_empty() or (dist<=attack_distance(e,u)+.4 and e.target==u.id)
 var close_count=0
 for v in enemies:
  if v.pos.distance_to(u.pos)<maxf(3.5,float(RANGES[hero][3])): close_count+=1
 var finish=target_hp<.26
 var aim_at=bot_aim829(u,e,0)
 var resource=float(u.mp)/maxf(1.0,float(u.maxmp))
 if finish and safe and hero in [2,6] and dist<=RANGES[hero][0] and bot_ready83(u,0):
  if bot_line_clear829(u,e,aim_at) and bot_cast83(u,0,aim_at): return true
 if hero==2 and safe and dist<=attack_range and u.get("bash_until924",0.)>match_time and (u.atk<=.12 or pending.has(u.id)):
  bot_attack83(u,e,"선봉의 맹세")
  return true
 # The banner can cover the front line and the enemy back line from a single cast.
 if hero==2 and dist<=11. and bot_ready83(u,3):
  var banner=bot_aoe829(u,e,enemies,3,D.K_BANNER930)
  if banner.count>=2 or (banner.count==1 and (finish or pressure)):
   if bot_cast83(u,3,banner.point): return true
 # Engage within allied reach before spending a defensive cast at range.
 if hero in [2,6,7] and dist>attack_range+.45 and dist<=RANGES[hero][2]+.5 and hp>.55 and resource>.32 and safe and bot_ready83(u,2) and bot_dash_safe829(u,e.pos,RANGES[hero][2],enemies,advantage):
  if bot_cast83(u,2,e.pos): return true
 # Defensive abilities only when damage is imminent or the fight is committed.
 if hero==6 and dist<4.85 and hp>.22 and safe and (close_count>=2 or finish) and bot_cast83(u,3,u.pos): return true
 if hero in [2,4,6,8] and pressure and dist<7.0 and u.shield<30 and u.guard<=0 and (hp<.78 or advantage<.1 or not threat.is_empty()):
  if bot_cast83(u,1,u.pos): return true
 if hero==7 and dist<3.7 and (hp<.58 or close_count>=2) and bot_cast83(u,3,u.pos): return true
 if safe and target_hp<.18 and e.ignite<=0 and dist<5.3 and bot_use_spell83(u,2,e.pos): return true
 if pressure and hp<.52 and dist<5.3 and e.exhaust<=0 and bot_use_spell83(u,6,e.pos): return true
 if hero==1 and safe and dist<=attack_range and not pending.has(u.id):
  if u.get("fan_end",0.)>match_time and u.get("ammo",6)>0:
   bot_attack83(u,e,"패닝")
   return true
  if u.get("ammo",6)==0 and reload_angle934(u,e,enemies,attack_range): return true
  if u.get("ammo",6)>=3 and not (dist<2.7 and pressure) and bot_cast83(u,1,u.pos):
   bot_attack83(u,e,"패닝")
   return true
 # Ultimate use is role-specific: engage, burst, execute, or sustain.

 if hero==6 and dist<=float(RANGES[hero][3]) and safe and hp>.22 and pressure:
  if bot_cast83(u,3,u.pos): return true
 if hero==3 and hp>.30:
  var aoe=bot_aoe829(u,e,enemies,3,4.3)
  if int(aoe.count)>=2 or (int(aoe.count)>=1 and (finish or e.stun>.35)):
   if bot_cast83(u,3,aoe.point): return true
 if hero==9 and dist<=5.2 and hp>.22 and (close_count>=2 or hp<.55 or finish):
  if bot_cast83(u,3,u.pos): return true
 if hero==4 and dist<=6.0 and (finish or (target_hp<.48 and advantage>.5)) and bot_dash_safe829(u,e.pos,6.0,enemies,advantage):
  if bot_cast83(u,3,e.pos): return true
 if hero==8 and dist<=8.0 and hp>.27 and (target_hp<.45 or (advantage>.4 and u.stack%3==2)):
  if bot_cast83(u,3,e.pos): return true
 if hero in [1,10] and hp>.23 and dist<=float(RANGES[hero][3]) and (finish or e.stun>.25 or (hero==1 and close_count>=2 and dist<10.0)):
  if bot_cast83(u,3,bot_aim829(u,e,3)): return true
 # Crowd control sets up damage instead of being cast blindly.
 if hero in [3,9,10] and dist<=float(RANGES[hero][1]) and (pressure or e.stun>.08 or advantage>-.05):
  var cc=bot_aoe829(u,e,enemies,1,2.7 if hero==3 else (2.2 if hero==9 else 1.7))
  if int(cc.count)>=1 and (e.stun<.6 or int(cc.count)>=2):
   if bot_cast83(u,1,cc.point): return true
 if hero==2 and (e.stun<.25 or finish or e.stun>.52):
  if dist<D.K_SWEEP925-.05 and bot_cast83(u,0,e.pos): return true
  if (finish or e.stun>.52 or not bot_ready83(u,2)) and dist<D.K_JAB925-.10 and bot_cast83(u,0,aim_at): return true
 if hero==1 and dist<=attack_range and safe and u.atk>0. and not pending.has(u.id) and bot_line_clear829(u,e,aim_at) and bot_cast83(u,0,aim_at):
  bot_attack83(u,e,"더블 액션")
  return true
 if hero==9 and dist<=6.0 and e.slow<.45 and (pressure or advantage>-.1):
  var slow_aoe=bot_aoe829(u,e,enemies,2,2.6)
  if int(slow_aoe.count)>0 and bot_cast83(u,2,slow_aoe.point): return true
 if hero==11 and dist<3.2 and (pressure or e["range"]<3.0) and bot_cast83(u,2,u.pos): return true
 if hero==7 and dist<9.5 and e.slow<.5 and bot_cast83(u,1,bot_aim829(u,e,1)): return true
 # Keep escape skills for a threat; only commit if the landing and team support are good.
 if hero in [2,4,6,7,8] and safe and dist>attack_range+.45 and bot_ready83(u,2) and dist<=float(RANGES[hero][2])+.9 and bot_dash_safe829(u,e.pos,float(RANGES[hero][2]),enemies,advantage) and (resource>.32 or finish):
  if bot_cast83(u,2,e.pos): return true
 if hero in [1,3,10] and dist<2.7 and pressure:
  var away:Vector3=(u.pos-e.pos).normalized()
  var landing=clamp_pos(u.pos+away*float(RANGES[hero][2]))
  if not blocked(u,landing,u.pos) and unsafe_tower(u,landing).is_empty() and landing.distance_to(e.pos)>dist+1.0:
   if bot_cast83(u,2,e.pos if hero==10 else landing): return true
 # Reserve mana for an escape/heal if already in a poor fight.
 if (hero!=1 or (dist>attack_range and not pending.has(u.id))) and dist<=float(RANGES[hero][0]) and (safe or hero in [1,3,5,9,10,11]) and (resource>.24 or finish or dist<=attack_range) and bot_line_clear829(u,e,aim_at):
  if bot_cast83(u,0,aim_at if AIM_KIND[hero][0]=="line" else e.pos): return true
 if u["range"]>3.5 and dist<2.35 and u.atk>.35 and float(u.get("kite_lock827",0.0))<=match_time:
  var away:Vector3=(u.pos-e.pos).normalized()
  var lane_side=1.0 if u.team==0 else -1.0
  var kite=clamp_pos(u.pos+(away+Vector3(-lane_side*.45,0,0)).normalized()*1.6)
  if unsafe_tower(u,kite).is_empty() and hard_clear78(u,kite):
   u.kite_lock827=match_time+.7
   bot_move83(u,kite,"카이팅")
   return true
 if dist<=attack_range and safe:
  bot_attack83(u,e,"교전")
  return true
 if safe and hp>.38 and (advantage>-.15 or target_hp<.20) and dist<attack_range+(.55 if rear975(u) else 3.0):
  bot_attack83(u,e,"추격")
  return true
 return false

func rear975(u):
 return u.get("role951","") in ["원거리 딜러","마법사","서포터"] or (u["range"]>3.5 and u.get("role951","") not in ["탱커","전사"])

func withdraw975(u):
 if not indexed78: rebuild_cells78()
 var side=1.0 if u.team==0 else -1.0
 var exit_x=INF
 for t in structures78:
  if t.dead or t.team==u.team or t.kind!="tower" or t.get("inhibitor",false): continue
  if t.pos.distance_to(u.pos)>t["range"]+.95: continue
  var cover=0.
  if t.target!=u.id and not t.get("fountain",false):
   for m in neighbors78(t.pos,t["range"]):
    if m.team==u.team and not m.dead and m.kind in MINIONS72 and t.pos.distance_to(m.pos)<t["range"]-.3:
     cover+=minf(1.,m.hp/m.maxhp*2.)*(2 if m.kind=="siege" else 1)
  if cover<(.65 if u.hp>u.maxhp*.55 else 1.45):
   exit_x=minf(exit_x,t.pos.x*side-t["range"]-2.4)
 if exit_x<INF:
  u.exit975=Vector3(side*exit_x,0,clampf(u.pos.z,-3.,3.))
  u.back975=match_time+1.25
 if match_time<u.get("back975",0.) and (u.pos.x-u.exit975.x)*side>.1:
  cancel_attack(u); pending_casts.erase(u.id)
  bot_move83(u,u.exit975,"포탑 이탈")
  return true
 return false

# Enemy turret threat is independent of whether minions are tanking.
# A minion screen allows structure attacks, NOT a free champion dive.
func enemy_tower_zone984(u,p:Vector3,buffer:float=.28)->Dictionary:
 for t in structures78:
  if t.dead or t.team==u.team or t.kind!="tower" or t.get("inhibitor",false): continue
  if t.pos.distance_to(p)<=float(t["range"])+buffer: return t
 return {}

func siege_champion_safe984(u,e)->bool:
 if not enemy_tower_zone984(u,u.pos).is_empty(): return false
 if not enemy_tower_zone984(u,e.pos).is_empty():
  var raw=u.ad*100./(100.+maxf(0.,e.armor-u.get("armor_pen",0.)))
  return u["range"]>3. and u.pos.distance_to(e.pos)<=attack_distance(u,e)-.1 and e.hp+e.shield<raw*.92 and (u.hero!=1 or u.get("ammo",6)>0)
 var stand=u.pos if u.pos.distance_to(e.pos)<=attack_distance(u,e) else e.pos.move_toward(u.pos,maxf(.4,attack_distance(u,e)-.1))
 return enemy_tower_zone984(u,stand).is_empty()

func wave_cover984(u,t)->float:
 var tank=units.get(t.target,{})
 if t.get("fountain",false) or t.target==u.id or (t.id in u.get("aggro_towers",[]) and u.get("hero_aggro_until",0.)>match_time): return 0.
 if not tank.is_empty() and not tank.dead and tank.kind=="hero": return 0.
 var total=0.
 for m in neighbors78(t.pos,t["range"]):
  if m.dead or m.team!=u.team or m.kind not in MINIONS72 or m.pos.distance_to(t.pos)>float(t["range"])-.22: continue
  var armor=100./(100.+maxf(0.,m.armor))
  total+=m.hp/maxf(1.,armor)
 if total<=0.: return 0.
 # Seconds of cover from actual remaining allied minion HP, not merely their presence.
 return total/maxf(1.,t.ad*t["as"])*.78

func siege_path984(u,stand:Vector3)->bool:
 if not open_ground981(u,stand) or not unsafe_tower(u,stand).is_empty(): return false
 var n=clampi(ceili(u.pos.distance_to(stand)/1.4),1,15)
 for k in range(n+1):
  var p=u.pos.lerp(stand,float(k)/n)
  for t in structures78:
   if t.dead or t.team==u.team or t.kind!="tower" or t.get("inhibitor",false) or p.distance_to(t.pos)>float(t["range"])+.3: continue
   var remaining=wave_cover984(u,t)
   var eta=u.pos.distance_to(p)/maxf(1.,u.speed)
   if remaining<eta+.85: return false
 return true

func siege_exit984(u,side:float,enemies:Array)->bool:
 var goal=u.pos
 var best=-INF
 # All overlapping turret circles must be exited, including the twin turrets.
 for d in [4.,7.,11.,15.]:
  for z in [0.,2.8,-2.8]:
   var p=clamp_pos(u.pos+Vector3(-side*d,0,z))
   if not open_ground981(u,p) or not enemy_tower_zone984(u,p,.65).is_empty(): continue
   var value=-u.pos.distance_to(p)+minf(6.,margin979(u,p,enemies,.75))*.4
   if value>best: best=value; goal=p
 if goal==u.pos:
  goal=recovery_escape983(u,enemies,side)
 if goal.distance_to(u.pos)<.5: return false
 cancel_attack(u); pending_casts.erase(u.id)
 u.focus_end977=0.
 bot_move83(u,goal,"포탑 이탈")
 return true

func siege_priority984(u,allies:Array,enemies:Array,near_dist:float,hp:float,side:float)->bool:
 var inside=not enemy_tower_zone984(u,u.pos).is_empty()
 var best={}
 var best_value=-INF
 var objective={}
 var objective_value=INF
 var attackers=0
 for e in enemies:
  if e.pos.distance_to(u.pos)<=maxf(5.,attack_distance(e,u)+.6) and (e.target==u.id or e.pos.distance_to(u.pos)<3.2): attackers+=1
 var cover_allies=0
 for a in allies:
  if a.id!=u.id and not a.dead and a.hp>a.maxhp*.38 and a.pos.distance_to(u.pos)<7.5: cover_allies+=1
 for t in structures78:
  if t.dead or t.team==u.team or t.kind not in ["tower","core"] or t.get("fountain",false) or protected_structure(t) or (t.kind=="core" and protected_core(t.team)): continue
  var d=u.pos.distance_to(t.pos)
  if d>18.: continue
  var reach=attack_distance(u,t)
  var stand=u.pos if d<=reach else t.pos.move_toward(u.pos,maxf(.4,reach-.12))
  if d<objective_value: objective_value=d; objective=t
  if hp<.32 or d>reach+5.8: continue
  if attackers>cover_allies+1 or (attackers>0 and hp<.58): continue
  # Do not attempt a solo siege directly into a defender who is attacking us.
  if attackers>0 and cover_allies==0 and t.hp>maxf(1.,u.ad*1.2): continue
  if not siege_path984(u,stand): continue
  var safe=true
  for foe in enemies:
   if foe.pos.distance_to(stand)<attack_distance(foe,u)+.55 and foe.target==u.id and hp<.72: safe=false; break
  if not safe: continue
  var value=(1.-t.hp/t.maxhp)*3.5-d*.16+float(t.id==u.target)*.7
  if value>best_value: best_value=value; best=t
 if not best.is_empty():
  if u.target!=best.id:
   cancel_attack(u); pending_casts.erase(u.id)
  u.caution979=false
  u.focus_end977=0.
  bot_attack83(u,best,"포탑 집중 공성" if best.kind=="tower" and not best.get("inhibitor",false) else "구조물 파괴")
  return true
 # If we cannot safely keep hitting structures, leave the firing zone before
 # any champion-combat decision. Do not stand waiting inside the turret.
 if inside:
  return siege_exit984(u,side,enemies)
 # Outside the zone, enemies that have stepped forward can still be fought.
 # Otherwise clear their wave and stage with our minions, rather than stare
 # at the defending champion.
 if objective.is_empty() or objective.kind!="tower" or objective.get("inhibitor",false) or hp<.34: return false
 for e in enemies:
  if e.pos.distance_to(u.pos)<8.5 and siege_champion_safe984(u,e): return false
 var d=u.pos.distance_to(objective.pos)
 if d>float(objective["range"])+5.2: return false
 var farm={}
 var value=-INF
 for m in neighbors78(u.pos,9.):
  if m.dead or m.team==u.team or m.kind not in MINIONS72 or not sees972(u,m): continue
  var p=u.pos if m.pos.distance_to(u.pos)<=attack_distance(u,m) else m.pos.move_toward(u.pos,maxf(.4,attack_distance(u,m)-.12))
  if not open_ground981(u,p) or not enemy_tower_zone984(u,p).is_empty() or not safe_route979(u,p,enemies,.45): continue
  var score=-u.pos.distance_to(m.pos)+float(m.hp<=u.ad)*4.
  if score>value: value=score; farm=m
 if not farm.is_empty():
  bot_attack83(u,farm,"공성로 정리")
  return true
 # A safe waiting position at the edge is purposeful, with a route into
 # range the moment our wave provides cover. Avoid a fixed coordinate
 # inside the defender's attack range.
 var stage=clamp_pos(Vector3(objective.pos.x-side*(float(objective["range"])+1.65),0,clampf(objective.pos.z+float(u.id%5-2)*.92,-6.,6.)))
 if stage.distance_to(u.pos)>1.0 and enemy_tower_zone984(u,stage).is_empty() and open_ground981(u,stage) and safe_route979(u,stage,enemies,.85):
  bot_move83(u,stage,"공성 준비 이동")
  return true
 return false

# Tower target lock is separate from AI champion decision-making.
func tower_target_valid984(t,v)->bool:
 if v.is_empty() or v.dead or v.team==t.team or v.kind=="shrine": return false
 if t.get("fountain",false) and v.kind!="hero": return false
 if v.kind!="hero" and v.kind not in MINIONS72: return false
 return t.pos.distance_to(v.pos)<=float(t["range"])

func tower_ai(u:Dictionary):
 if u.dead or u.get("inhibitor",false):
  if u.target!=0: cancel_attack(u)
  u.target=0
  return
 var current=units.get(u.target,{})
 var valid=tower_target_valid984(u,current)
 # Champions already taking turret fire remain locked. The normal champion
 # damage aggro exception can override a MINION, never another locked hero.
 if valid and current.kind=="hero": return
 var aggro={}
 var aggro_score=INF
 var best={}
 var best_score=INF
 for v in units.values():
  if not tower_target_valid984(u,v): continue
  var d=v.pos.distance_to(u.pos)
  if v.kind=="hero" and u.id in v.get("aggro_towers",[]) and v.get("hero_aggro_until",0.)>match_time:
   if d<aggro_score: aggro_score=d; aggro=v
  var score=d+(35. if v.kind=="hero" else 0.)
  if score<best_score: best_score=score; best=v
 if valid and aggro.is_empty(): return
 var next=aggro if not aggro.is_empty() else best
 var id=int(next.get("id",0))
 if u.target!=id:
  cancel_attack(u)
  u.target=id

func act_unit(u:Dictionary,dt:float):
 # A windup still aimed at a departed/dead unit must not launch. An
 # already fired projectile is unchanged and may hit as before.
 if u.kind=="tower" and u.target!=0 and not tower_target_valid984(u,units.get(u.target,{})):
  cancel_attack(u)
  u.target=0
  tower_ai(u)
 super.act_unit(u,dt)

func siege975(u,allies,enemies,near_dist,hp,side):
 return siege_priority984(u,allies,enemies,near_dist,hp,side)

# Estimate short-horizon opportunity using currently visible opponents and reachable allies.
# This is a heuristic rating, not a calibrated probability.
func combat_value977(u,e,allies,enemies):
 if not siege_champion_safe984(u,e): return -1.
 var range_now=attack_distance(u,e)
 var dist=u.pos.distance_to(e.pos)
 var approach=e.pos.move_toward(u.pos,maxf(.5,range_now-.15))
 if not unsafe_tower(u,approach).is_empty(): return -1.0
 var effective=float(e.hp)+float(e.shield)
 var output=0.
 var focus=0.
 for a in allies:
  var d=a.pos.distance_to(e.pos)
  var delay=maxf(0.,d-attack_distance(a,e))/maxf(a.speed,1.)
  var window=clampf(2.6-delay,0.,2.6)
  if window<=0.: continue
  var auto_dps=a.ad*a["as"]*100./(100.+maxf(0.,e.armor-a.get("armor_pen",0.)))
  var spell=0.
  var budget=float(a.mp)
  for i in 4:
   if a.cd[i]<1.1 and skill_rank(a,i)>0 and budget>=D.HEROES[a.hero].cost[i] and d<=float(RANGES[a.hero][i])+a.speed*.8:
    budget-=D.HEROES[a.hero].cost[i]
    spell+=((45.+a.level*6.+maxf(a.ap*.42,a.ad*.30))*100./(100.+maxf(0.,minf(e.armor,e.mr))))*.70
  output+=auto_dps*window+spell
  if a.id!=u.id and (a.target==e.id or int(a.get("focus977",0))==e.id): focus+=.07
 var incoming=0.
 for foe in enemies:
  var d=foe.pos.distance_to(approach)
  var reach=attack_distance(foe,u)
  var delay=maxf(0.,d-reach)/maxf(foe.speed,1.)
  var ready=0.
  var budget=float(foe.mp)
  for i in 4:
   if foe.cd[i]<1.1 and skill_rank(foe,i)>0 and budget>=D.HEROES[foe.hero].cost[i] and d<=float(RANGES[foe.hero][i])+foe.speed*.8:
    budget-=D.HEROES[foe.hero].cost[i]
    ready+=1.35 if i==3 else 1.
  incoming+=foe.ad*foe["as"]*clampf(2.2-delay,0.,2.2)*100./(100.+maxf(0.,u.armor-foe.get("armor_pen",0.)))+ready*(32.+foe.level*4.+maxf(foe.ap*.27,foe.ad*.25))*100./(100.+maxf(0.,minf(u.armor,u.mr)))
 var allied_bulk=0.
 for a in allies:
  if a.id!=u.id and not rear975(a) and a.pos.distance_to(approach)<5.5: allied_bulk+=.25
 var survival=clampf(1.-incoming/maxf(1.,u.hp+u.shield)/(1.+allied_bulk),0.,1.)
 var kill_value=clampf(output/maxf(effective,1.),0.,1.)
 var ready_value=.04 if u.cd[0]<.6 else 0.
 var isolated=.06 if enemies.size()==1 and allies.size()>1 else 0.
 var score=kill_value*.52+survival*.34+minf(focus,.14)+ready_value+isolated
 if e.stun>.25: score+=.10
 if dist>range_now: score-=clampf((dist-range_now)*.018,0.,.16)
 if rear975(u) and dist>range_now and allies.size()<2 and enemies.size()>1: score-=.25
 if u.get("role951","")=="암살자" and e["range"]>3.5: score+=.055
 return clampf(score,0.,1.)

func active_front981(a:Dictionary,foe:Dictionary)->bool:
 if a.dead or a.hp/a.maxhp<.32 or a.stun>.7 or rear975(a): return false
 if a.pos.distance_to(foe.pos)>maxf(3.8,attack_distance(a,foe)+1.1): return false
 return a.target==foe.id or a.attack_anim>0. or a.has("combo923") or a.has("akane_dash831") or (a.has("cast75") and a.cast75.get("p",a.pos).distance_to(foe.pos)<3.0) or (a.moving and (a.dest-a.pos).dot(foe.pos-a.pos)>0.5)

func support_entry981(u,allies,enemies)->bool:
 if u.hp/u.maxhp<.26 or enemies.is_empty(): return false
 var best={}
 var front={}
 var score=-INF
 for a in allies:
  if a.id==u.id or a.pos.distance_to(u.pos)>10.5: continue
  for foe in enemies:
   if not active_front981(a,foe) or not siege_champion_safe984(u,foe): continue
   var local_allies=1
   var local_enemies=0
   var power=bot_power83(u)
   var threat=0.
   for ally in allies:
    if ally.id==u.id or ally.dead or ally.hp/ally.maxhp<.28 or ally.pos.distance_to(foe.pos)>9.5: continue
    local_allies+=1
    power+=bot_power83(ally)
   for hostile in enemies:
    if hostile.dead or hostile.pos.distance_to(foe.pos)>8.5: continue
    local_enemies+=1
    threat+=bot_power83(hostile)
   # Do not follow a hopeless dive. A frontliner already holding the enemy
   # permits ranged support from the safe side with fewer healthy allies.
   if local_enemies>local_allies+1 or power<maxf(.1,threat)*.73: continue
   var stand=foe.pos.move_toward(u.pos,maxf(.5,attack_distance(u,foe)-.15))
   if not unsafe_tower(u,stand).is_empty(): continue
   var value=power/maxf(.1,threat)+float(a.owner!=0)*.5+(1.-foe.hp/foe.maxhp)*.5-u.pos.distance_to(stand)*.06
   if value>score: score=value; best=foe; front=a
 if best.is_empty(): return false
 var dist=u.pos.distance_to(best.pos)
 var other=enemies.filter(func(e):return e.id!=best.id)
 var stand=best.pos.move_toward(u.pos,maxf(.5,attack_distance(u,best)-.12))
 if rear975(u):
  if dist<=attack_distance(u,best) and margin979(u,u.pos,other,.75)>.15:
   bot_attack83(u,best,"아군 지원")
   return true
  if poke980(u,best,other): return true
  # Approach behind the engaging ally, never past them.
  var approach=u.pos.move_toward(stand,3.1)
  if safe_route979(u,approach,other,1.35) and approach.distance_to(best.pos)>maxf(2.2,attack_distance(best,u)*.8):
   bot_move83(u,approach,"지원 전개")
   return true
 else:
  var odds=odds980(u,best,allies,enemies)
  if odds.friendly>=odds.hostile and odds.ratio>=.76 and u.hp/u.maxhp>.34:
   if bot_fight83(u,best,enemies,odds.ratio-1.): return true
   bot_attack83(u,best,"동반 진입")
   return true
 return false

func odds980(u,e,allies,enemies)->Dictionary:
 var stand=u.pos if u.pos.distance_to(e.pos)<=attack_distance(u,e) else e.pos.move_toward(u.pos,maxf(.4,attack_distance(u,e)-.1))
 var friendly=1
 var hostile=0
 var ally_power=bot_power83(u)
 var foe_power=0.
 for a in allies:
  if a.id==u.id or a.dead or (a.hp<a.maxhp*.40 and not active_front981(a,e)) or a.stun>.35 or a.get("stasis83_until",0.)>match_time: continue
  var travel=maxf(0.,a.pos.distance_to(e.pos)-attack_distance(a,e))/maxf(1.,a.speed)
  if a.pos.distance_to(stand)>9. or travel>1.7 or not unsafe_tower(a,stand).is_empty(): continue
  # A rear ally moving away or currently fighting elsewhere is not reliable cover.
  if a.owner==0 and (a.dest-a.pos).dot(stand-a.pos)<-2. and a.pos.distance_to(stand)>6.5: continue
  friendly+=1
  ally_power+=bot_power83(a)
 for foe in enemies:
  if foe.dead: continue
  var d=foe.pos.distance_to(stand)
  var threat=maxf(attack_distance(foe,u),4.0)+foe.speed*1.2
  if foe.id!=e.id and d>threat: continue
  hostile+=1
  foe_power+=bot_power83(foe)
 var score=combat_value977(u,e,allies,enemies)
 var mine=combat_readiness984(u)
 var theirs=combat_readiness984(e)
 var defender=0.
 for t in structures78:
  if t.dead or t.team!=u.team or t.kind!="tower" or t.get("inhibitor",false) or t.get("fountain",false): continue
  if e.pos.distance_to(t.pos)>float(t["range"]) or stand.distance_to(t.pos)>float(t["range"])+1.25: continue
  # Firing upon the attacker is much stronger evidence than a nearby tower.
  defender=maxf(defender,.65 if t.target==e.id else (.38 if e.target==t.id or t.id in e.get("aggro_towers",[]) else .15))
 var ratio=(ally_power+defender)/maxf(.1,foe_power)
 var supporting=allies.any(func(a):return a.id!=u.id and active_front981(a,e))
 var hp=u.hp/u.maxhp
 var limit=.55 if not rear975(u) else .58
 if friendly==1: limit=.64
 elif friendly>=hostile and ratio>=.92 and hp>.58: limit=.46 if not rear975(u) else .49
 if friendly>hostile and ratio>1.10: limit-=.055
 if ratio<.85: limit+=.10
 if supporting and friendly>=hostile: limit-=.10
 # Out-of-mana champions can't deliver the same spell burst. Still respect
 # their auto attacks, shields and nearby teammates; only waive one extra
 # enemy when effective power or actual defensive turret support justifies it.
 score+=clampf((mine-theirs)*.15,-.10,.15)
 if defender>.0: score+=defender*.14; limit-=.045
 if defender>=.6: limit=minf(limit,.48)
 if mine-theirs>.38 and ratio>1.20 and friendly>=hostile: limit-=.075
 var numerical=friendly>=hostile or (friendly+1>=hostile and hp>.55 and ratio>=1.22 and (theirs<.45 or supporting or defender>.3))
 var floor_ratio=.72 if supporting or defender>.3 else .83
 var min_hp=.33 if supporting or defender>.3 else .43
 var commit=siege_champion_safe984(u,e) and numerical and ratio>=floor_ratio and score>=limit and hp>=min_hp and unsafe_tower(u,stand).is_empty()

 return {"commit":commit,"score":score,"friendly":friendly,"hostile":hostile,"ratio":ratio,"stand":stand}

func free_hit980(u,e,enemies)->bool:
 if not siege_champion_safe984(u,e): return false
 if u.pos.distance_to(e.pos)>attack_distance(u,e) or not unsafe_tower(u,u.pos).is_empty(): return false
 var hit=u.ad*100./(100.+maxf(0.,e.armor*(1.-u.get("armor_pct83",0.))-u.get("armor_pen",0.)))
 if u.hero==1 and u.get("ammo",6)<=0: return false
 var lethal=e.hp+e.shield<=hit*.94
 var margin=margin979(u,u.pos,enemies,.9)
 # A guaranteed last hit or meaningful free damage from a stationary safe position.
 return (lethal and margin>=-.1) or (margin>1.7 and hit>=e.maxhp*.045 and u.hp>u.maxhp*.58)

func poke980(u,e,enemies)->bool:
 if not siege_champion_safe984(u,e): return false
 if u.hero not in [1,3,5,6,7,9,10,11] or not bot_ready83(u,0): return false
 if u.mp<maxf(D.HEROES[u.hero].cost[0]+D.HEROES[u.hero].cost[2],u.maxmp*.35): return false
 if margin979(u,u.pos,enemies,.7)<.5 or not unsafe_tower(u,u.pos).is_empty(): return false
 var distance=u.pos.distance_to(e.pos)
 if distance>float(RANGES[u.hero][0])*.92: return false
 if e.moving and e.stun<.15 and distance>float(RANGES[u.hero][0])*.68: return false
 var aim_at=bot_aim829(u,e,0)
 if not bot_line_clear829(u,e,aim_at): return false
 # Do not burn mana for negligible damage or on an enemy whose shield absorbs it.
 var raw=u.ad if u.hero in [1,10] else 48.+u.level*5.+u.ap*.45
 var hit=raw*100./(100.+maxf(0.,e.armor if u.hero in [1,10] else e.mr))
 if hit-e.shield<maxf(24.,e.maxhp*.045): return false
 return bot_cast83(u,0,aim_at)

func stage980(u,allies,enemies,side)->bool:
 if u.hp/u.maxhp<.60 or enemies.is_empty(): return false
 var healthy=[]
 for ally in allies:
  if ally.id!=u.id and ally.hp>ally.maxhp*.5 and ally.stun<.25 and ally.pos.distance_to(u.pos)<7.5: healthy.append(ally)
 if healthy.is_empty(): return false
 var near=enemies.filter(func(e): return e.pos.distance_to(u.pos)<13.)
 if near.size()>healthy.size()+1: return false
 var team_power=bot_power83(u)
 var foe_power=0.
 for ally in healthy: team_power+=bot_power83(ally)
 for foe in near: foe_power+=bot_power83(foe)
 if team_power<foe_power*.9: return false
 var best=u.pos
 var score=-INF
 for dist in [2.0,3.5]:
  for z in [0.,-1.5,1.5]:
   var q=clamp_pos(u.pos+Vector3(side*dist,0,z))
   # Advance to a staging position outside hostile attacks. Frontline may
   # hold closer to the wave only when allies are genuinely available.
   if not safe_route979(u,q,enemies,2.15): continue
   var value=dist-.25*absf(z)
   if value>score: score=value; best=q
 if best==u.pos: return false
 bot_move83(u,best,"전열 전개")
 return true

func select_fight977(u,allies,enemies):
 var best={}
 var value=-1.
 var last=int(u.get("focus977",0))
 for e in enemies:
  var score=combat_value977(u,e,allies,enemies)
  if score<0.: continue
  if e.id==last and match_time<float(u.get("focus_end977",0.)): score+=.12
  if score>value: best=e; value=score
 return [best,value]

func group_goal977(u,allies,side):
 # Use the forward hero as the formation anchor. Do not walk backwards just
 # because a fresh wave has spawned behind the group.
 var front={}
 for a in allies:
  if a.id==u.id or a.dead or a.hp<a.maxhp*.30: continue
  if front.is_empty() or a.pos.x*side>front.pos.x*side: front=a
 if front.is_empty(): return {}
 var depth=2.8 if rear975(u) else -1.0
 var anchor=Vector3(front.pos.x-side*depth,0,clampf(front.pos.z+(u.id%3-1)*1.2,-6.,6.))
 if anchor.x*side<u.pos.x*side+1.4 or not unsafe_tower(u,anchor).is_empty(): return {}
 return {"p":anchor,"front":front}

# Bounded search of the last observed route into cover. We never inspect an
# unseen target's position, health, direction or current brush ID.
func search978(u,near_dist,allies):
 var memory=u.get("seen978",{})
 if memory.is_empty(): return false
 var known=units.get(int(memory.id),{})
 if known.is_empty() or known.dead or sees972(u,known): return false
 if match_time-float(memory.time)>3.2 or u.hp/u.maxhp<.46 or near_dist<8.:
  u.erase("seen978")
  return false
 var p:Vector3=memory.p
 var terrain=preload("res://scripts/terrain978.gd")
 var chosen=-1
 var best=2.5
 var entry=Vector3.ZERO
 var center=Vector3.ZERO
 for i in brush_regions.size():
  var r:Rect2=brush_regions[i]
  var x=clampf(p.x,r.position.x,r.end.x)
  var span=terrain.brush_span982(i,x)
  var q=Vector2(x,clampf(p.z,span.x,span.y))
  var d=q.distance_to(Vector2(p.x,p.z))
  if d>=best: continue
  best=d; chosen=i
  x=clampf(p.x,r.position.x+.65,r.end.x-.65)
  span=terrain.brush_span982(i,x)
  entry=Vector3(x,0,clampf(p.z,span.x+.65,span.y-.65))
  var cx=r.get_center().x
  var cs=terrain.brush_span982(i,cx)
  center=Vector3(cx,0,(cs.x+cs.y)*.5)
 if chosen<0: return false
 # Checking the entry and then the interior allows a real reacquisition.
 var goal=entry
 if u.pos.distance_to(entry)<1.0 or brush_index(u.pos)==brush_index(center): goal=center
 if u.pos.distance_to(goal)<.7 or not unsafe_tower(u,goal).is_empty() or (rear975(u) and allies.size()<2 and u.hp/u.maxhp<.78):
  u.erase("seen978")
  return false
 bot_move83(u,goal,"수풀 수색")
 return true

# Conservative movement: evaluate enemy reach along the route, not just the destination.
func margin979(u,p,enemies,buffer=.9)->float:
 var margin=100.
 for foe in enemies:
  margin=minf(margin,p.distance_to(foe.pos)-attack_distance(foe,u)-buffer)
 return margin

func safe_route979(u,p,enemies,buffer=.9)->bool:
 if not unsafe_tower(u,p).is_empty(): return false
 var n=maxi(1,ceili(u.pos.distance_to(p)/1.3))
 for k in range(n+1):
  var q=u.pos.lerp(p,float(k)/n)
  if margin979(u,q,enemies,buffer)<0. or not unsafe_tower(u,q).is_empty(): return false
 return true

func safe_siege980(u,enemies)->bool:
 if u.hp/u.maxhp<.34: return false
 var obj=objective81(u,true)
 if obj.is_empty() or obj.get("fountain",false): return false
 var reach=attack_distance(u,obj)
 var d=u.pos.distance_to(obj.pos)
 if d>reach+4.: return false
 var stand=u.pos if d<=reach else obj.pos.move_toward(u.pos,maxf(.5,reach-.12))
 if not safe_route979(u,stand,enemies,1.25) or not siege_path984(u,stand): return false
 if obj.kind=="tower" and not obj.get("inhibitor",false):
  var tank=units.get(obj.target,{})
  if tank.is_empty() or tank.dead or tank.team!=u.team or tank.kind not in MINIONS72: return false
 bot_attack83(u,obj,"안전 공성")
 return true

# Critical health is a strategic recovery state, not a failed attack decision.
# Only visible combatants, allied structures and public relic timers are used.
func recovery_margin983(u,p:Vector3,threats:Array)->float:
 var margin=25.
 for v in threats:
  var reach=attack_distance(v,u)+(.85 if v.kind=="hero" else .35)
  if v.kind=="hero": reach=maxf(reach,5.25)
  margin=minf(margin,p.distance_to(v.pos)-reach)
 return margin

func recovery_route983(u,p:Vector3,threats:Array,escape:bool=false)->bool:
 if not open_ground981(u,p) or not unsafe_tower(u,p).is_empty(): return false
 var start=recovery_margin983(u,u.pos,threats)
 var floor_margin=minf(-.25,start-.35) if escape else .85
 if not escape and start<floor_margin: return false
 var steps=clampi(ceili(u.pos.distance_to(p)/1.9),1,24)
 for k in range(1,steps+1):
  var q=u.pos.lerp(p,float(k)/steps)
  if recovery_margin983(u,q,threats)<floor_margin: return false
  var tower=unsafe_tower(u,q)
  if not tower.is_empty() and (not escape or q.distance_to(tower.pos)<u.pos.distance_to(tower.pos)-.1): return false
 return true

func recovery_move983(u,p:Vector3,state:String):
 var goal=clamp_pos(p)
 if u.target!=0 or (u.pos.distance_to(goal)>.45 and pending.has(u.id)): cancel_attack(u)
 if u.pos.distance_to(goal)>.45: pending_casts.erase(u.id)
 u.target=0
 u.attack_move=false
 if u.dest.distance_to(goal)>1.1:
  u.nav_obstacle827=0
  u.nav_stuck827=0.
  u.erase("nav_way979")
 u.dest=goal if u.pos.distance_to(goal)>.25 else u.pos
 u.bot83_state=state

func recovery_escape983(u,threats:Array,side:float)->Vector3:
 var best=u.pos
 var best_score=-INF
 var start=recovery_margin983(u,u.pos,threats)
 var away=Vector3(-side,0,0)
 for foe in threats:
  var d=u.pos.distance_to(foe.pos)
  if d<9. and d>.05: away+=(u.pos-foe.pos).normalized()*(9.-d)*.22
 if away.length_squared()<.05: away=Vector3(-side,0,0)
 away=away.normalized()
 for direction in [Vector3(-side,0,0),away,away.rotated(Vector3.UP,.7),away.rotated(Vector3.UP,-.7),Vector3(0,0,1),Vector3(0,0,-1),Vector3(side,0,0)]:
  for distance in [3.3,6.0]:
   var q=clamp_pos(u.pos+direction*distance)
   if q.distance_to(u.pos)<.9 or not recovery_route983(u,q,threats,true): continue
   var end=recovery_margin983(u,q,threats)
   var score=clampf(end,-10.,12.)*1.4+(u.pos.x-q.x)*side*.4-q.distance_to(u.pos)*.12
   if end<start-.25: continue
   if score>best_score: best_score=score; best=q
 if best==u.pos:
  # When already surrounded, no route may satisfy the normal safety margin.
  # Choose the least exposed walkable step instead of freezing.
  for direction in [away,Vector3(-side,0,0),Vector3(0,0,1),Vector3(0,0,-1),Vector3(side,0,0)]:
   var q=clamp_pos(u.pos+direction*2.5)
   if q.distance_to(u.pos)<.65 or not open_ground981(u,q) or not unsafe_tower(u,q).is_empty(): continue
   var score=recovery_margin983(u,q,threats)+(u.pos.x-q.x)*side*.18
   if score>best_score: best_score=score; best=q
 return best

func recovery_shelter983(u,threats:Array,side:float)->Dictionary:
 var best={}
 var best_score=-INF
 for tower in structures78:
  if tower.dead or tower.team!=u.team or tower.kind!="tower" or tower.get("inhibitor",false): continue
  for dz in [-2.2,2.2,0.]:
   var p=clamp_pos(tower.pos+Vector3(-side*(3.8 if not tower.get("fountain",false) else 2.8),0,dz))
   if (p.x-u.pos.x)*side>4.5 or not recovery_route983(u,p,threats,true): continue
   if recovery_margin983(u,p,threats)<1.3: continue
   var score=-u.pos.distance_to(p)*.55+minf(10.,recovery_margin983(u,p,threats))*.26
   if tower.get("fountain",false): score-=4.
   if u.get("recovery_tower983",0)==tower.id: score+=2.5
   if u.id%2==0 and dz>0. or u.id%2!=0 and dz<0.: score+=.28
   if score>best_score: best_score=score; best={"p":p,"tower":tower.id}
 return best

func recovery983(u,allies:Array,enemies:Array,nearby:Array,side:float)->bool:
 var hp=u.hp/u.maxhp
 var active=bool(u.get("recovering983",false))
 var healthy=0
 for ally in allies:
  if ally.id!=u.id and not ally.dead and ally.hp>ally.maxhp*.60 and ally.pos.distance_to(u.pos)<8.: healthy+=1
 var entry_hp=.27 if rear975(u) else .24
 var safe_group=healthy>=2 and healthy+1>=enemies.size() and margin979(u,u.pos,enemies,1.4)>1.2 and unsafe_tower(u,u.pos).is_empty()
 if hp>=.42 or (hp>=.34 and safe_group):
  u.erase("recovering983")
  u.erase("recovery_tower983")
  u.erase("recovery_goal983")
  return false
 if not active and hp>entry_hp: return false
 u.recovering983=true
 u.caution979=true
 u.focus_end977=0.
 u.erase("seen978")
 var threats=enemies.duplicate()
 for other in nearby:
  if other.dead or other.team==u.team or other.kind not in MINIONS72 or not sees972(u,other): continue
  if other.target==u.id or other.pos.distance_to(u.pos)<9.: threats.append(other)
 var incoming=bot_threat829(u,.6)
 var danger=not unsafe_tower(u,u.pos).is_empty()
 var margin=recovery_margin983(u,u.pos,threats)
 if danger or margin<.65 or not incoming.is_empty():
  var escape=recovery_escape983(u,threats,side)
  # Heal or shield against actual imminent damage, then keep retreating.
  if (danger or margin<0. or not incoming.is_empty()) and hp<.23:
   if bot_use_spell83(u,1,u.pos) or bot_use_spell83(u,3,u.pos):
    recovery_move983(u,escape,"위기 후퇴")
    return true
  if hp<.17 and escape.distance_to(u.pos)>1.5 and (danger or margin<-.8):
   if bot_use_spell83(u,0,escape):
    u.bot83_state="위기 후퇴"
    return true
  if escape.distance_to(u.pos)>.6:
   var previous:Vector3=u.get("recovery_goal983",u.pos)
   if u.get("recovery_mode983","")=="escape" and match_time<u.get("recovery_hold983",0.) and previous.distance_to(u.pos)>.8 and recovery_route983(u,previous,threats,true) and recovery_margin983(u,previous,threats)>=recovery_margin983(u,escape,threats)-1.3:
    escape=previous
   else: u.recovery_hold983=match_time+1.15
   u.recovery_goal983=escape
   u.recovery_mode983="escape"
   recovery_move983(u,escape,"위기 후퇴")
   return true
 # A healing pack or active healing pulse is worth detouring for if it is
 # reachable before it expires. Do not wait on an enemy-controlled pickup.
 var relic_goal={}
 var relic_score=-INF
 for i in range(mini(4,relics.size())):
  var p:Vector3=relic_nodes[i].position
  var travel=u.pos.distance_to(p)/maxf(.5,u.speed)
  if relics[i]>travel+2.5 or travel>8. or (p.x-u.pos.x)*side>6.5 and not enemies.is_empty(): continue
  var candidate=p
  if relics[i]<0.:
   if u.pos.distance_to(p)<=7.8: candidate=u.pos
   else: candidate=p.move_toward(u.pos,6.7)
   if u.pos.distance_to(candidate)/maxf(.5,u.speed)>-relics[i]-.15: continue
  if not recovery_route983(u,candidate,threats) or recovery_margin983(u,candidate,threats)<1.8: continue
  var score=12.-travel-minf(4.,maxf(0.,relics[i]))*.5
  if score>relic_score: relic_score=score; relic_goal={"p":candidate,"i":i}
 if not relic_goal.is_empty():
  u.recovery_mode983="relic"
  u.recovery_goal983=relic_goal.p
  recovery_move983(u,relic_goal.p,"회복 유물 확보")
  return true
 # A badly wounded champion can use a ready self-heal safely too.
 if hp<.20 and bot_use_spell83(u,1,u.pos):
  u.bot83_state="응급 회복"
  return true
 # Support champions can heal themselves and friends without entering combat.
 if bot_support83(u,allies,enemies): return true
 # Move to a nearby allied healer only if their location is safe.
 for friend in allies:
  if friend.id==u.id or friend.dead or friend.hero not in [5,11] or friend.hp<friend.maxhp*.38 or friend.cd[1]>2.5: continue
  var d=u.pos.distance_to(friend.pos)
  if d<4.5 or d>9.5: continue
  var p=clamp_pos(friend.pos+Vector3(-side*2.1,0,float(u.id%3-1)))
  if recovery_route983(u,p,threats) and recovery_margin983(u,p,threats)>2.:
   recovery_move983(u,p,"아군 회복 합류")
   return true
 var shelter=recovery_shelter983(u,threats,side)
 if shelter.is_empty():
  var p=recovery_escape983(u,threats,side)
  if p.distance_to(u.pos)>.55:
   recovery_move983(u,p,"안전 지대 이동")
   return true
  # No valid immediate escape: use defensive resources rather than advance
  # into a known enemy. Re-evaluate next AI tick.
  recovery_move983(u,u.pos,"방어 대기")
  return true
 var anchor:Vector3=shelter.p
 var tower=units.get(shelter.tower,{})
 var previous:Vector3=u.get("recovery_goal983",anchor)
 var mode=str(u.get("recovery_mode983",""))
 if u.get("recovery_tower983",0)==shelter.tower and mode in ["shelter","patrol"] and previous.distance_to(u.pos)>.6 and recovery_route983(u,previous,threats,true) and recovery_margin983(u,previous,threats)>1.5:
  recovery_move983(u,previous,"포탑 후방 이동" if mode=="shelter" else "포탑 후방 경계")
  return true
 if u.get("recovery_tower983",0)!=shelter.tower:
  u.recovery_tower983=shelter.tower
  u.recovery_anchor983=anchor
  u.recovery_patrol983=match_time+2.8
  u.recovery_patrol_index983=u.id%4
 var home:Vector3=u.get("recovery_anchor983",anchor)
 if not recovery_route983(u,home,threats,true) or recovery_margin983(u,home,threats)<1.5:
  home=anchor
  u.recovery_anchor983=home
 # Never treat a forward formation point as the low-HP retreat destination.
 if u.pos.distance_to(home)>3.9:
  u.recovery_goal983=home
  u.recovery_mode983="shelter"
  recovery_move983(u,home,"포탑 후방 이동")
  return true
 if mode in ["shelter","patrol"] and previous.distance_to(u.pos)<=.6:
  u.recovery_patrol983=maxf(u.get("recovery_patrol983",0.),match_time+4.5+float(u.id%4)*.65)
  u.recovery_mode983="rest"
 # Safe, useful attacks from the turret's rear may restore health through
 # lifesteal. Do not step forward or chase for these attacks.
 if hp>.20 and margin>2.0 and not danger:
  for v in nearby:
   if v.dead or v.team==u.team or v.kind not in MINIONS72 or not sees972(u,v) or u.pos.distance_to(v.pos)>attack_distance(u,v)-.05: continue
   var lethal=v.hp<=u.ad*100./(100.+maxf(0.,v.armor))
   if lethal or u.lifesteal>.04:
    bot_attack83(u,v,"포탑 후방 막타")
    return true
 # Briefly guard a safe point, then check another protected angle. Use a
 # persistent waypoint and a substantial pause: no per-frame jitter.
 if match_time>=u.get("recovery_patrol983",0.):
  # Check a sequence of different positions instead of bouncing between the
  # two farthest points. All four are behind the tower, never in enemy reach.
  var offsets=[Vector3(-side*1.1,0,-2.1),Vector3(-side*2.8,0,-.6),Vector3(-side*1.6,0,2.4),Vector3(-side*.4,0,.8)]
  var start=int(u.get("recovery_patrol_index983",u.id%4))
  var goal=u.pos
  for k in range(offsets.size()):
   var i=posmod(start+k,offsets.size())
   var p=clamp_pos(home+offsets[i])
   if p.distance_to(u.pos)<1.4 or p.distance_to(tower.pos)>float(tower["range"])-.5 or not recovery_route983(u,p,threats) or recovery_margin983(u,p,threats)<2.: continue
   goal=p
   u.recovery_patrol_index983=(i+1)%offsets.size()
   break
  u.recovery_patrol983=match_time+5.0+float(u.id%4)*.65
  if goal.distance_to(u.pos)>1.:
   u.recovery_goal983=goal
   u.recovery_mode983="patrol"
   recovery_move983(u,goal,"포탑 후방 경계")
   return true
 u.recovery_goal983=u.pos
 u.recovery_mode983="rest"
 recovery_move983(u,u.pos,"포탑 후방 회복")
 return true

# If there is no good engagement, choose a real regroup or route out of an
# isolated flank rather than using the current position as a default goal.
func regroup984(u,allies:Array,enemies:Array,nearby:Array,side:float)->bool:
 if enemies.is_empty(): return false
 var old:Vector3=u.get("regroup_goal984",u.pos)
 if u.get("regroup_until984",0.)>match_time and old.distance_to(u.pos)>1. and recovery_route983(u,old,enemies,true) and u.get("nav_stuck827",0.)<.75:
  recovery_move983(u,old,"전열 재합류")
  return true
 var peers=[]
 for ally in units.values():
  if ally.dead or ally.team!=u.team or ally.id==u.id: continue
  if ally.kind=="hero" and ally.hp>ally.maxhp*.35 and ally.pos.distance_to(u.pos)<28.:
   peers.append({"p":ally.pos-Vector3(side*(3. if rear975(u) else 1.8),0,float(u.id%3-1)*.9),"weight":6.0})
  elif ally.kind in MINIONS72 and ally.pos.distance_to(u.pos)<22.:
   peers.append({"p":ally.pos-Vector3(side*2.8,0,float(u.id%3-1)*.95),"weight":3.0})
  elif ally.kind=="tower" and not ally.get("inhibitor",false):
   peers.append({"p":ally.pos+Vector3(-side*3.2,0,float(u.id%3-1)*1.8),"weight":.5})
 var best=u.pos
 var score=-INF
 var current_margin=margin979(u,u.pos,enemies,1.1)
 for entry in peers:
  var p=clamp_pos(entry.p)
  if p.distance_to(u.pos)<1.4 or (p.x-u.pos.x)*side>3.0: continue
  if not enemy_tower_zone984(u,p).is_empty() or not recovery_route983(u,p,enemies,true): continue
  var safety=margin979(u,p,enemies,1.1)
  if safety<maxf(.9,current_margin-.25): continue
  var value=entry.weight-p.distance_to(u.pos)*.25+minf(7.,safety)*.6
  if value>score: score=value; best=p
 if best==u.pos:
  # Local path search for the case where the bot is stranded beside the
  # shrine walls or has no nearby group. Select a clear, safer flank.
  for dx in [-5.,-3.,0.,2.]:
   for dz in [-3.,0.,3.]:
    var p=clamp_pos(u.pos+Vector3(side*dx,0,dz))
    if p.distance_to(u.pos)<1.3 or not enemy_tower_zone984(u,p).is_empty() or not recovery_route983(u,p,enemies,true): continue
    if sweep_solid980(u,u.pos,p).distance_to(p)>.16: continue
    var safety=margin979(u,p,enemies,1.1)
    if safety<current_margin+.15: continue
    var value=minf(safety,9.)*.8-dx*.3-p.distance_to(u.pos)*.12
    if value>score: score=value; best=p
 if best==u.pos: return false
 cancel_attack(u)
 u.regroup_goal984=best
 u.regroup_until984=match_time+2.15
 recovery_move983(u,best,"전열 재합류")
 return true

# Explicit alternate waypoint selection for bots that fail to make progress
# along the same route for more than two decision intervals.
func stalled_route984(u,enemies:Array,side:float)->bool:
 if match_time<u.get("motion_time984",0.): return false
 var prior:Vector3=u.get("motion_pos984",u.pos)
 u.motion_pos984=u.pos
 u.motion_time984=match_time+1.15
 var target=units.get(u.target,{})
 var attacking=not target.is_empty() and not target.dead and u.pos.distance_to(target.pos)<=attack_distance(u,target)+.15
 if attacking or pending.has(u.id) or pending_casts.has(u.id) or u.has("cast75") or u.get("recovering983",false):
  u.motion_stall984=0
  return false
 var goal:Vector3=target.pos if not target.is_empty() and not target.dead else u.dest
 if prior.distance_to(u.pos)>.55 or goal.distance_to(u.pos)<.8:
  u.motion_stall984=0
  return false
 u.motion_stall984=int(u.get("motion_stall984",0))+1
 if u.motion_stall984<2 and u.get("nav_stuck827",0.)<1.0: return false
 var best=u.pos
 var score=-INF
 var direction=(goal-u.pos).normalized()
 for angle in [0.,45.,-45.,90.,-90.,135.,-135.,180.]:
  for d in [2.,3.9]:
   var p=clamp_pos(u.pos+direction.rotated(Vector3.UP,deg_to_rad(angle))*d)
   if p.distance_to(u.pos)<1.0 or not open_ground981(u,p) or not enemy_tower_zone984(u,p).is_empty(): continue
   if sweep_solid980(u,u.pos,p).distance_to(p)>.10 or not recovery_route983(u,p,enemies,true): continue
   var safety=margin979(u,p,enemies,.85)
   if safety<minf(.3,margin979(u,u.pos,enemies,.85)-.25): continue
   var value=(u.pos.distance_to(goal)-p.distance_to(goal))*.6+minf(safety,7.)*.35
   if value>score: score=value; best=p
 if best==u.pos: return false
 u.motion_stall984=0
 u.regroup_goal984=best
 u.regroup_until984=match_time+1.2
 recovery_move983(u,best,"우회 경로 재탐색")
 return true

func survival979(u,allies,enemies,nearby,side,advantage,forced=false)->bool:
 var hp=u.hp/u.maxhp
 var healthy=0
 for ally in allies:
  if ally.id!=u.id and not ally.dead and ally.hp>ally.maxhp*.4 and ally.pos.distance_to(u.pos)<9.: healthy+=1
 var close=0
 for foe in enemies:
  if foe.pos.distance_to(u.pos)<11.5: close+=1
 var cautious=forced or hp<.45 or (close>healthy+1) or (hp<.65 and healthy==0 and close>0 and advantage<.1)
 u.caution979=cautious
 if not cautious: return false
 var margin=margin979(u,u.pos,enemies,1.25)
 var unsafe=not unsafe_tower(u,u.pos).is_empty()
 if margin<.25 or unsafe:
  u.erase("seen978"); cancel_attack(u); pending_casts.erase(u.id)
  u.focus_end977=0.
  var best=u.pos
  var score=-INF
  # Retreat toward our own side or an open flank; a tower is not a shield against autos.
  for distance in [3.,6.,9.]:
   for z in [0.,-2.8,2.8]:
    var q=clamp_pos(u.pos+Vector3(-side*distance,0,z))
    if not unsafe_tower(u,q).is_empty(): continue
    var improvement=margin979(u,q,enemies,1.25)
    var value=improvement-.28*u.pos.distance_to(q)+.13*(u.pos.x-q.x)*side
    if value>score and improvement>margin+.15:
     score=value; best=q
  if best==u.pos: best=clamp_pos(u.pos-Vector3(side*6.,0,0))
  bot_move83(u,best,"안전 후퇴")
  if hp<.22:
   bot_use_spell83(u,4,u.pos)
  return true
 if safe_siege980(u,enemies): return true
 # Collect a relic or stand in its pending pulse only if its path is safe.
 var best_relic=INF
 var goal=u.pos
 if hp<.75:
  for i in range(mini(4,relics.size())):
   if relics[i]>0.: continue
   var q:Vector3=relic_nodes[i].position
   if relics[i]<0. and u.pos.distance_to(q)<=8.: q=u.pos
   var d=u.pos.distance_to(q)
   if d<best_relic and d<12. and safe_route979(u,q,enemies,1.25):
    best_relic=d; goal=q
 if best_relic<INF:
  bot_move83(u,goal,"안전 회복")
  return true
 var farm={}
 var value=-INF
 for v in nearby:
  if v.dead or v.team==u.team or v.kind not in MINIONS72 or not sees972(u,v): continue
  var d=u.pos.distance_to(v.pos)
  var reach=attack_distance(u,v)
  if d>reach+3.: continue
  var q=u.pos if d<=reach else v.pos.move_toward(u.pos,maxf(.4,reach-.12))
  if (q.x-u.pos.x)*side>2.7 and healthy==0: continue
  if not safe_route979(u,q,enemies,1.25): continue
  var enemy_minions=0
  for other in nearby:
   if other.kind in MINIONS72 and other.team!=u.team and not other.dead and q.distance_to(other.pos)<attack_distance(other,u)+.3: enemy_minions+=1
  if hp<.35 and healthy==0 and enemy_minions>=3: continue
  var last=v.hp<=u.ad*100./(100.+maxf(0.,v.armor))
  var score=float(last)*5.-d*.4+float(u.target==v.id)*.7
  if score>value: value=score; farm=v
 if not farm.is_empty():
  bot_attack83(u,farm,"안전 막타")
  return true
 # A safe objective with minion cover is a meaningful action even at lower HP.
 if close==0 and hp>.30 and siege975(u,allies,enemies,INF,hp,side): return true
 # Instead of freezing in a turret, advance to a safe formation or regroup.
 var anchor=u.pos
 var best_score=-INF
 for ally in allies:
  if ally.id==u.id or ally.dead or ally.hp<ally.maxhp*.40: continue
  var q=clamp_pos(ally.pos-Vector3(side*(2.8 if rear975(u) else 1.1),0,0))
  if (q.x-u.pos.x)*side<-.35 or q.distance_to(u.pos)<1.3 or not safe_route979(u,q,enemies,1.95): continue
  var score=6.-q.distance_to(u.pos)*.35+clampf((q.x-u.pos.x)*side,-4.,4.)*.25
  if score>best_score: best_score=score; anchor=q
 for minion in nearby:
  if minion.dead or minion.team!=u.team or minion.kind not in MINIONS72: continue
  var q=clamp_pos(minion.pos-Vector3(side*(3.2 if rear975(u) else 1.7),0,(u.id%3-1)*.65))
  var advance=(q.x-u.pos.x)*side
  if advance<1.5 or not safe_route979(u,q,enemies,2.15): continue
  var score=advance*.65-q.distance_to(u.pos)*.18
  if score>best_score: best_score=score; anchor=q
 # If opponents are far, use a safe opening to move toward the fight.
 if anchor==u.pos and close==0 and hp>.20:
  var q=clamp_pos(u.pos+Vector3(side*4.,0,0))
  if safe_route979(u,q,enemies,1.4): anchor=q
 if anchor==u.pos and healthy==0 and hp<.32:
  for tower in structures78:
   if tower.kind!="tower" or tower.dead or tower.team!=u.team or tower.get("fountain",false) or tower.get("inhibitor",false): continue
   var q=clamp_pos(tower.pos-Vector3(side*2.5,0,0))
   if (q.x-u.pos.x)*side<-2. and u.pos.distance_to(q)<16. and safe_route979(u,q,enemies,1.25):
    if anchor==u.pos or u.pos.distance_to(q)<u.pos.distance_to(anchor): anchor=q
 if anchor.distance_to(u.pos)<1.1 and regroup984(u,allies,enemies,nearby,side): return true
 bot_move83(u,anchor,"안전 후퇴" if (anchor.x-u.pos.x)*side<-.45 else ("안전 합류" if anchor.distance_to(u.pos)>1. else "안전 대기"))
 return true

# A wounded bot compares a real walkable escape to a short-horizon counterattack.
# No hidden enemy information or unlimited chase; reassess on every AI tick.
func travel_speed988(u)->float:
 return maxf(0.,float(u.speed)*move_slow923(u)*(1.30 if u.buff>0. else 1.0))

func pursuit_speed988(u,v)->float:
 var pursuit=1.
 if v.stun>.3 or v.get("root961",0.)>match_time: pursuit=.35
 elif v.target!=0 and v.target!=u.id and not v.moving: pursuit=.55
 elif v.target!=u.id and not v.moving: pursuit=.72
 return travel_speed988(v)*pursuit*.88

func escape_option988(u,p:Vector3,enemies:Array,allies:Array,eta:float,instant:bool=false)->Dictionary:
 var dist=u.pos.distance_to(p)
 if dist<1.25 or not open_ground981(u,p) or not enemy_tower_zone984(u,p,.4).is_empty(): return {}
 var start_gap=INF
 var end_gap=INF
 var predicted=INF
 var damage_risk=0.
 var cover=0.
 for v in enemies:
  var reach=attack_distance(v,u)+.3
  var initial=u.pos.distance_to(v.pos)
  var finish=p.distance_to(v.pos)
  var gap=initial-reach
  start_gap=minf(start_gap,gap)
  end_gap=minf(end_gap,finish-reach)
  predicted=minf(predicted,finish-reach-maxf(0.,eta-v.stun)*pursuit_speed988(u,v))
  if not instant:
   # Never plan through a pursuer or a physically blocked enemy body.
   if (p-u.pos).dot(v.pos-u.pos)>0. and segment_dist(v.pos,u.pos,p)<radius(v)+radius(u)+.30: return {}
   for k in [0.25,.5,.75,1.]:
    var q=u.pos.lerp(p,k)
    var d=q.distance_to(v.pos)
    if d<initial-.35 and d<reach+.9: return {}
    if d<=reach+maxf(0.,eta*k-v.stun)*pursuit_speed988(u,v):
     var physical=v.ad*100./(100.+maxf(0.,u.armor-v.get("armor_pen",0.)))
     var spell=(24.+v.level*4.+maxf(v.ap*.3,v.ad*.18))*combat_readiness984(v)
     damage_risk+=(physical*v["as"]+spell)*eta*.25
  else:
   if finish<radius(v)+radius(u)+.30: return {}
 for a in allies:
  if a.id==u.id or a.dead or a.hp/a.maxhp<.43:continue
  if p.distance_to(a.pos)<5. and p.distance_to(a.pos)<u.pos.distance_to(a.pos)-.5:cover+=.8
 for t in structures78:
  if t.dead or t.team!=u.team or t.kind!="tower" or t.get("inhibitor",false):continue
  if p.distance_to(t.pos)<t["range"]-1.0 and p.distance_to(t.pos)<u.pos.distance_to(t.pos)-.45:cover+=1.4
 var hp=u.hp+u.shield
 var credible=end_gap>=start_gap+1.35 and (predicted>.30 or (end_gap>1.1 and damage_risk<hp*.48 and cover>=.8) or (end_gap>2.0 and damage_risk<hp*.33 and predicted>start_gap-.20))
 if damage_risk>hp*.85:credible=false
 return {"p":p,"safe":credible,"score":predicted*1.35+minf(8.,end_gap)*.6+cover*.55-damage_risk/maxf(1.,hp)*3.-eta*.22}

func counter_target988(u,enemies:Array)->Dictionary:
 var best={}
 var value=-INF
 for e in enemies:
  var d=u.pos.distance_to(e.pos)
  var reach=attack_distance(u,e)
  var has_hit=d<=reach+.08 and (u.hero!=1 or u.get("ammo",6)>0)
  var skill_reach=0.
  for i in 4:
   if bot_ready83(u,i) and AIM_KIND[u.hero][i]!="self" and not (i==2 and u.hero in [0,1,2,4,6,7,8,10]) and not (u.hero in [5,11] and i==1): skill_reach=maxf(skill_reach,float(RANGES[u.hero][i]))
  var can_close=d<=reach+3.5 and d<=attack_distance(e,u)+1.1 and (e.target==u.id or e.pos.distance_to(u.pos)<=attack_distance(e,u)+.3) and travel_speed988(u)>.1
  if not has_hit and not can_close and d>skill_reach:continue
  if not siege_champion_safe984(u,e) and (not has_hit or not enemy_tower_zone984(u,u.pos).is_empty() and enemy_tower_zone984(u,u.pos).get("fountain",false)):continue
  var hit=u.ad*100./(100.+maxf(0.,e.armor*(1.-u.get("armor_pct83",0.))-u.get("armor_pen",0.)))
  var lethal=has_hit and e.hp+e.shield<=hit*.93 and u.atk<=.16
  var score=(3.4 if lethal else 0.)+(2.0 if has_hit else 0.)+(1.25 if e.target==u.id else 0.)+(1.-clampf((e.hp+e.shield)/e.maxhp,0.,1.))*1.7-d*.18
  if e.stun>.2:score+=.35
  if e.id==u.get("counter_target988",0):score+=.22
  if score>value:
   value=score;best={"e":e,"lethal":lethal,"hit":has_hit}
 return best

func counterattack988(u,pick:Dictionary,enemies:Array,allies:Array)->bool:
 if pick.is_empty():return false
 var e=pick.e
 var dist=u.pos.distance_to(e.pos)
 var reach=attack_distance(u,e)
 u.counter_target988=e.id
 u.counter_until988=match_time+.55
 u.retreat981=0.;u.back975=0.;u.recovery_hold983=0.
 u.erase("recovery_goal983");u.erase("nav_way979")
 u.bot83_state="위기 반격"
 # Let an already-started attack actually land instead of canceling each AI tick.
 if pending.has(u.id):
  var victim=units.get(pending[u.id].target,{})
  if not victim.is_empty() and not victim.dead and victim.kind=="hero" and sees972(u,victim):return true
  cancel_attack(u)
 if pending_casts.has(u.id): pending_casts.erase(u.id)
 if pick.lethal:
  u.target=e.id;u.dest=u.pos;u.attack_move=false
  return true
 var pressure=bot_threat829(u,.42)
 if u.hp/u.maxhp<.25:
  if bot_use_spell83(u,1,u.pos) or bot_use_spell83(u,3,u.pos):return true
 if dist<5.4 and e.exhaust<=0 and bot_use_spell83(u,6,e.pos):return true
 if dist<5.4 and e.hp/e.maxhp<.31 and e.ignite<=0 and bot_use_spell83(u,2,e.pos):return true
 # Defensive shields, parries, healing and crowd control can turn a lost fight.
 if u.hero==0 and not pressure.is_empty() and bot_cast83(u,1,pressure.point):return true
 if u.hero in [2,4,6,8] and u.shield<30. and u.guard<=0. and dist<6.0 and bot_cast83(u,1,u.pos):return true
 if bot_support83(u,allies,enemies):return true
 # At critical HP the normal offensive combo's high-HP gate is inappropriate.
 # Only cast at actual ability range; never spend a movement skill on a bad dash.
 if u.hero==0 and dist<=float(RANGES[0][0]) and bot_cast83(u,0,e.pos):return true
 if u.hero==3 and bot_fight83(u,e,enemies,-1.):return true
 if u.hero in [6,7,9,11] and dist<=float(RANGES[u.hero][3]) and bot_cast83(u,3,u.pos):return true
 if u.hero==2 and dist<=7.5 and bot_cast83(u,3,e.pos):return true
 if u.hero in [1,8,10] and dist<=float(RANGES[u.hero][3]) and bot_cast83(u,3,e.pos):return true
 if u.hero==1 and dist<=reach and u.get("ammo",6)>=2 and bot_cast83(u,1,u.pos):return true
 if u.hero in [9,10] and dist<=float(RANGES[u.hero][1]) and bot_cast83(u,1,bot_aim829(u,e,1)):return true
 if u.hero==7 and dist<=float(RANGES[u.hero][1]) and bot_cast83(u,1,bot_aim829(u,e,1)):return true
 if u.hero==11 and dist<=3.4 and bot_cast83(u,2,u.pos):return true
 if dist<=float(RANGES[u.hero][0]) and bot_line_clear829(u,e,bot_aim829(u,e,0)) and bot_cast83(u,0,bot_aim829(u,e,0)):return true
 # Only a bounded step toward a pursuer; no low-HP long chase or tower dive.
 if dist<=reach+.05 and (u.hero!=1 or u.get("ammo",6)>0):
  u.target=e.id;u.dest=u.pos;u.attack_move=false
  return true
 if dist<=reach+3.5 and dist<=attack_distance(e,u)+1.1 and siege_champion_safe984(u,e) and (u.hero!=1 or u.get("ammo",6)>0) and travel_speed988(u)>.1:
  var stand=e.pos.move_toward(u.pos,maxf(.4,reach-.08))
  if sweep_solid980(u,u.pos,stand).distance_to(stand)<.12:
   u.target=e.id;u.dest=stand;u.attack_move=false
   return true
 u.erase("counter_target988");u.counter_until988=0.
 return false

func critical_decision988(u,allies:Array,enemies:Array,side:float)->bool:
 if u.hp/u.maxhp>.34 and not (u.get("recovering983",false) and u.hp/u.maxhp<.42):return false
 if enemies.is_empty():return false
 var threatened=false
 for e in enemies:
  var gap=u.pos.distance_to(e.pos)-attack_distance(e,u)
  if gap<.65 or (e.target==u.id and gap<maxf(2.5,travel_speed988(e)*.8)):
   threatened=true;break
 if not threatened: return false
 var pick=counter_target988(u,enemies)
 # One safe lethal hit can remove the pursuer entirely.
 if not pick.is_empty() and pick.lethal and enemy_tower_zone984(u,u.pos).is_empty():
  return counterattack988(u,pick,enemies,allies)
 var best={}
 var fallback={}
 var direction=Vector3(-side,0,0)
 var speed=travel_speed988(u)
 if speed>.1:
  for deg in [0.,-35.,35.,-65.,65.,-95.,95.,-135.,135.,180.]:
   var heading=direction.rotated(Vector3.UP,deg_to_rad(deg))
   for length in [4.0,7.5]:
    var p=clamp_pos(u.pos+heading*length)
    var distance=u.pos.distance_to(p)
    if distance<1.4 or sweep_solid980(u,u.pos,p).distance_to(p)>.15:continue
    var opt=escape_option988(u,p,enemies,allies,distance/speed)
    if opt.is_empty():continue
    opt.score+=(u.pos.x-p.x)*side*.075
    if fallback.is_empty() or opt.score>fallback.score:fallback=opt
    if opt.safe and (best.is_empty() or opt.score>best.score):best=opt
 if not best.is_empty():
  u.erase("counter_target988");u.counter_until988=0.
  u.recovering983=true
  u.recovery_mode983="escape";u.recovery_goal983=best.p
  if u.hp/u.maxhp<.20 and (bot_use_spell83(u,1,u.pos) or bot_use_spell83(u,3,u.pos)):return true
  recovery_move983(u,best.p,"위기 후퇴")
  return true
 # Escape with a real mobility spell only if the landing gives a defensible gap.
 var flash=false
 for i in 2:
  if u.spells[i]==0 and bot_ready83(u,i+4):flash=true
 var dash_ready=u.hero in [0,1,2,4,6,7,8,10] and bot_ready83(u,2)
 if flash or dash_ready:
  var escape={}
  for deg in [0.,-45.,45.,-90.,90.,-135.,135.,180.]:
   var hd=direction.rotated(Vector3.UP,deg_to_rad(deg))
   for mode in [0,2]:
    if (mode==0 and not flash) or (mode==2 and not dash_ready):continue
    var p=clamp_pos(u.pos+hd*(4.5 if mode==0 else float(RANGES[u.hero][2])))
    if mode==2:
     p=wall_dash_landing985(u,p) if u.hero in [0,1] else sweep_solid980(u,u.pos,p)
    var opt=escape_option988(u,p,enemies,allies,.15 if mode==0 else .4,true)
    if opt.is_empty() or not opt.safe:continue
    opt.mode=mode;opt.score-=.45 if mode==0 else 0.
    if escape.is_empty() or opt.score>escape.score:escape=opt
  if not escape.is_empty():
   var cast_point=u.pos-(escape.p-u.pos) if escape.mode==2 and u.hero==10 else escape.p
   if (bot_use_spell83(u,0,cast_point) if escape.mode==0 else bot_cast83(u,2,cast_point)):
    u.bot83_state="위기 탈출";u.erase("counter_target988");u.counter_until988=0.
    return true
 # There is no credible exit. Fight the opponent who can actually be hit.
 if counterattack988(u,pick,enemies,allies):return true
 if not fallback.is_empty():
  recovery_move983(u,fallback.p,"위기 우회")
  return true
 return false

func hero_ai(u:Dictionary):
 if u.dead or u.has("cast75") or u.get("portal70",false) or u.get("portal_until",0.0)>match_time: return
 if match_time<5.0:
  bot_shop(u); bot_move83(u,u.pos,"준비")
  return
 if u.stun>0:
  if float(u.get("stasis83_until",0.0))<=match_time: bot_use_spell83(u,4,u.pos)
  return
 if in_base(u): bot_shop(u)
 if u.hp/u.maxhp>.62 and portal_access(u) and portals.size()>u.team and is_instance_valid(portals[u.team]):
  if float(u.get("portal_retry829",0.0))<=match_time and bot_portal829(u):
   apply_action(u,"move",portals[u.team].position)
   u.bot83_state="빠른 라인 복귀"
   return
 if not indexed78: rebuild_cells78()
 var allies=[]
 var enemies=[]
 var nearby=neighbors78(u.pos,17.0)
 var own_power=bot_power83(u)
 var enemy_power=0.0
 var side=1.0 if u.team==0 else -1.0
 var e:Dictionary={}
 var best=-INF
 var nearest_enemy:Dictionary={}
 var near_dist=INF
 var frontline:Dictionary={}
 var front=-INF
 for v in nearby:
  if v.dead or v.id==u.id: continue
  var d=u.pos.distance_to(v.pos)
  if v.team==u.team:
   if v.kind=="hero" and d<12.0:
    allies.append(v)
    own_power+=bot_power83(v)*clampf(1.15-d/16.0,.2,1)
   elif v.kind in MINIONS72 and d<13.0 and v.pos.x*side>front:
    front=v.pos.x*side; frontline=v
   continue
  if v.kind!="hero" or snow_immune985(v) or d>15.0 or not sees972(u,v): continue
  enemies.append(v)
  if d<near_dist: near_dist=d; nearest_enemy=v
  if d<11.0: enemy_power+=bot_power83(v)*clampf(1.2-d/16.0,.25,1)
  var score=(1.0-v.hp/v.maxhp)*4.0-d*.24+float(v.id==u.target)*.65
  if u.hero in [0,4,8] and v["range"]>3.5: score+=.45 if u.get("role951","")=="전사" else 1.4
  if v.hero in [1,10] and d<=RANGES[u.hero][2]+.75 and u.hero in [0,2,4,6,7,8]: score+=.75
  if portal_access(u) and v.pos.x*side<portal_destination(u.team).x*side-2.0: score+=2.0
  if u.get("role951","")=="전사" and d<=attack_distance(u,v)+.45: score+=1.05
  if v.stun>.15: score+=.6
  if not unsafe_tower(u,v.pos).is_empty(): score-=2.4
  if score>best: best=score; e=v
 allies.append(u)
 var hp=u.hp/u.maxhp
 var advantage=own_power-enemy_power
 var danger=unsafe_tower(u,u.pos)
 var retreat_threshold=.26 if difficulty>=2 else .20
 if u.hero in [2,6,7] or u.get("role951","")=="전사": retreat_threshold-=.05
 if u.hero in [1,3,5,9,10,11]: retreat_threshold+=.04
 bot_item83(u,allies,nearest_enemy)
 if u.stun>0: return
 if critical_decision988(u,allies,enemies,side): return
 u.erase("counter_target988");u.counter_until988=0.
 if recovery983(u,allies,enemies,nearby,side): return
 if withdraw975(u): return
 if u.get("bot83_state","")=="우회 경로 재탐색" and match_time<u.get("regroup_until984",0.) and u.pos.distance_to(u.dest)>.5 and recovery_route983(u,u.dest,enemies,true): return
 if stalled_route984(u,enemies,side): return
 if siege_priority984(u,allies,enemies,near_dist,hp,side): return
 if match_time<u.get("retreat981",0.) and near_dist<15. and u.pos.distance_to(u.dest)>.65:
  if bot_support83(u,allies,enemies): return
  return
 # Recompute the local head count at the proposed attack position each decision.
 var pick={}
 var confidence=-INF
 var assessment={}
 for foe in enemies:
  var candidate=odds980(u,foe,allies,enemies)
  if not candidate.commit: continue
  if candidate.score>confidence:
   confidence=candidate.score; pick=foe; assessment=candidate
 var can_engage=not pick.is_empty()
 if not can_engage and near_dist<12.:
  # A real allied engage changes the tactical situation. Support from a
  # safe angle even when raw health/counts are unfavorable.
  if danger.is_empty() and not pending.has(u.id) and support_entry981(u,allies,enemies): return
  u.focus_end977=0.
  u.erase("seen978")
  u.caution979=true
  if units.has(u.target) and units[u.target].kind=="hero":
   if pending.has(u.id) and free_hit980(u,units[u.target],enemies): return
   cancel_attack(u); u.target=0; u.dest=u.pos
  if not danger.is_empty() or hp<.30 or margin979(u,u.pos,enemies,1.15)<.20:
   if survival979(u,allies,enemies,nearby,side,advantage,true): return
  if bot_support83(u,allies,enemies): return
  if not pending.has(u.id) and not pending_casts.has(u.id):
   for foe in enemies:
    if free_hit980(u,foe,enemies):
     bot_attack83(u,foe,"안전 견제")
     return
    if poke980(u,foe,enemies): return
  if stage980(u,allies,enemies,side): return
  if survival979(u,allies,enemies,nearby,side,advantage,true): return
 # A low-health bot with no nearby opponents can recover or safely advance.
 if not can_engage and survival979(u,allies,enemies,nearby,side,advantage): return
 if can_engage or near_dist>12.: u.caution979=false
 if pending.has(u.id) or pending_casts.has(u.id): return
 if not danger.is_empty():
  bot_escape83(u,nearest_enemy,allies,danger)
  return
 if bot_support83(u,allies,enemies): return
 if can_engage:
  e=pick
  u.focus977=e.id
  u.focus_end977=match_time+.8
  u.seen978={"id":e.id,"p":e.pos,"time":match_time}
  if bot_fight83(u,e,enemies,advantage): return
  var stand=assessment.stand
  var approach=u.pos.move_toward(stand,2.8)
  if u.pos.distance_to(e.pos)<=maxf(float(RANGES[u.hero][0])+1.5,attack_distance(u,e)+4.5) and unsafe_tower(u,approach).is_empty():
   bot_attack83(u,e,"유리한 교전")
   return
 # One suitable bot can take the crystal if it is safe and no ally is
 # already attacking it. Do not draw the entire team out of the lane.
 var shrine=shrine_object981()
 if not shrine.is_empty() and not shrine.dead and near_dist>9. and hp>.45:
  var closest=true
  for ally in units.values():
   if ally.id==u.id or ally.dead or ally.team!=u.team or ally.kind!="hero": continue
   if ally.target==shrine.id:
    closest=false; break
   if ally.id==local_id or ally.hp<=ally.maxhp*.45 or ally.pos.distance_to(shrine.pos)>22.: continue
   if ally.pos.distance_to(shrine.pos)<u.pos.distance_to(shrine.pos)-.25 or (absf(ally.pos.distance_to(shrine.pos)-u.pos.distance_to(shrine.pos))<=.25 and ally.id<u.id):
    closest=false; break
  if closest and u.pos.distance_to(shrine.pos)<22. and safe_route979(u,shrine.pos,enemies,1.8):
   # Its spawn and timer are public; its actual target must be visible.
   # Issuing an attack on a fog-hidden crystal immediately cancels in
   # act_unit, leaving this bot in place forever at the vision boundary.
   if sees972(u,shrine): bot_attack83(u,shrine,"여명 수정")
   else: bot_move83(u,shrine.pos,"여명 수정 접근")
   return
 # Do not abandon a safe siege just because the enemy's team has more living players.
 if siege975(u,allies,enemies,near_dist,hp,side): return
 # Health relics: heal safely instead of needlessly walking into the enemy.
 if hp<.68 and near_dist>5.5:
  var best_relic=INF
  var goal=u.pos
  for i in range(mini(4,relics.size())):
   if relics[i]>0: continue
   var p:Vector3=relic_nodes[i].position
   var d=u.pos.distance_to(p)
   if d<best_relic and d<12.0 and unsafe_tower(u,p).is_empty():
    best_relic=d; goal=p
  if best_relic<INF:
   bot_move83(u,goal,"회복 유물")
   return
 # Last hit, protect allied structures and clear a wave. Never use fog-hidden targets.
 var farm:Dictionary={}
 var farm_score=-INF
 for v in nearby:
  if v.dead or v.team==u.team or v.kind not in MINIONS72 or not sees972(u,v): continue
  var d=u.pos.distance_to(v.pos)
  if d>11.5: continue
  var approach=v.pos+(u.pos-v.pos).normalized()*maxf(.4,attack_distance(u,v)-.1)
  if not safe_route979(u,approach,enemies,.5): continue
  var damage_est=u.ad*100.0/(100.0+maxf(0.0,v.armor-u.get("armor_pen",0.0)))
  var value=-d*.30+float(v.hp<=damage_est)*4.5+float(v.kind=="siege")*.5
  if portal_access(u) and v.pos.x*side<portal_destination(u.team).x*side-2.0: value+=3.0
  if v.id==u.target: value+=1.25 if d<=attack_distance(u,v) else (-2.0 if float(u.get("nav_stuck827",0.0))>.8 else .55)
  if value>farm_score: farm_score=value; farm=v
 var obj=objective81(u,true)
 if not obj.is_empty() and u.pos.distance_to(obj.pos)<15.0 and near_dist>6.0:
  if (obj.kind=="core" or farm.is_empty() or (u.pos.x*side>48.0 and obj.hp/obj.maxhp<.30)) and siege_path984(u,obj.pos.move_toward(u.pos,minf(u.pos.distance_to(obj.pos),attack_distance(u,obj)-.12))):
   bot_attack83(u,obj,"공성")
   return
 if not farm.is_empty():
  bot_attack83(u,farm,"미니언 정리")
  return
 if not obj.is_empty() and u.pos.distance_to(obj.pos)<18.0 and near_dist>6.0 and siege_path984(u,obj.pos.move_toward(u.pos,minf(u.pos.distance_to(obj.pos),attack_distance(u,obj)-.12))):
  bot_attack83(u,obj,"공성")
  return
 if near_dist>8. and hp>.45:
  var group=group_goal977(u,allies,side)
  if not group.is_empty():
   bot_move83(u,group.p,"아군 전진")
   return
 # Follow the actual allied wave even if it is outside the local search.
 # Keep the next structure as a strategic goal while its firing zone is unsafe.
 var strategic=objective81(u,false)
 var escort=frontline
 var wave_score=-INF
 for v in units.values():
  if v.dead or v.team!=u.team or v.kind not in MINIONS72: continue
  var dx=(v.pos.x-u.pos.x)*side
  if dx>26.0 or dx< -32.0: continue
  var score=-absf(dx)*.20+float(v.kind=="melee")*.7+clampf(dx,-8.0,8.0)*.15
  if not strategic.is_empty() and v.pos.x*side>strategic.pos.x*side+4.0: score-=5.0
  if score>wave_score:
   wave_score=score; escort=v
 var lane_z=float((u.id%5)-2)*.82
 var anchor=Vector3(u.pos.x+side*4.0,0,lane_z)
 var state="대형 유지"
 if not escort.is_empty():
  var lead=float(escort.pos.x)
  var center_z=float(escort.pos.z)
  # Use the front of this wave, not a distant single minion.
  for v in units.values():
   if v.dead or v.team!=u.team or v.kind not in MINIONS72: continue
   if absf(v.pos.x-escort.pos.x)>6.0: continue
   if v.pos.x*side>lead*side:
    lead=v.pos.x; center_z=v.pos.z
  var back=2.9 if rear975(u) else (-.65 if allies.size()>1 and near_dist<12. else .55)
  anchor=Vector3(lead-side*back,0,clampf(center_z+lane_z,-6.0,6.0))
  state="웨이브 동행"
  # The bot should not run back through a nearby enemy just to meet a wave.
  if near_dist>8. and unsafe_tower(u,u.pos+Vector3(side*2.,0,0)).is_empty():
   anchor.x=maxf(anchor.x*side,u.pos.x*side+1.5)*side
  elif near_dist<7.0 and (u.pos.x-anchor.x)*side>4.0: anchor.x=u.pos.x-side*2.0
 elif not strategic.is_empty():
  if strategic.kind=="tower" and not strategic.get("inhibitor",false):
   var staging=strategic.pos.x-side*(float(strategic["range"])+2.1)
   anchor.x=minf(anchor.x*side,staging*side)*side
   state="포탑 진입 준비"
  else: anchor.x=strategic.pos.x-side*3.0
 # Real tower cover is checked at the destination, not merely at the objective.
 if not strategic.is_empty() and strategic.kind=="tower" and not strategic.get("inhibitor",false):
  var cover=false
  for v in units.values():
   if v.dead or v.team!=u.team or v.kind not in MINIONS72: continue
   if v.pos.distance_to(strategic.pos)<float(strategic["range"])-.3:
    cover=true; break
  if cover and near_dist>6.0 and u.pos.distance_to(strategic.pos)<18.0:
   var approach=strategic.pos+(u.pos-strategic.pos).normalized()*maxf(.5,attack_distance(u,strategic)-.1)
   if siege_path984(u,approach):
    bot_attack83(u,strategic,"웨이브 공성")
    return
 var danger_at_goal=unsafe_tower(u,anchor)
 if not danger_at_goal.is_empty():
  anchor.x=danger_at_goal.pos.x-side*(float(danger_at_goal["range"])+1.9)
  state="포탑 진입 준비"
 if near_dist<8.0 and advantage<-.25:
  anchor=Vector3(u.pos.x-side*2.5,0,lane_z)
  state="대형 유지"
 bot_move83(u,anchor,state)


func begin_match(c:Dictionary):
 super.begin_match(c)
 relics=[105.,105.,150.,150.,120.]
 create_shrine981()
 for n in relic_nodes: n.hide()
 relic_nodes[4].show()
