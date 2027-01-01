import os, cairosvg
from PIL import ImageFont

OUT = "/mnt/project-files/ai-flag"
TEAL = "#0B6E66"      # tile colour
SLOT = "#3B4048"      # model-slot grey
LEVELS = [  # key, fill fraction, short label, long label, meaning
    ("none",  0.0,  "none",  "No AI",        "Made by people; no AI beyond spell-check level tools"),
    ("idea",  0.25, "idea",  "AI ideas",     "AI helped with ideas, research or outline; a person wrote it"),
    ("edit",  0.5,  "edit",  "AI edited",    "A person wrote it; AI reviewed, edited or polished it"),
    ("draft", 0.75, "draft", "AI drafted",   "AI wrote the first draft; a person reworked and checked it"),
    ("gen",   1.0,  "gen",   "AI generated", "AI produced it; a person prompted and checked it"),
]
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 11)
fontb = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 11)
def tw(s, bold=False): return (fontb if bold else font).getlength(s)

def lum(h):
    c=[int(h[i:i+2],16)/255 for i in (1,3,5)]
    c=[x/12.92 if x<=0.03928 else ((x+0.055)/1.055)**2.4 for x in c]
    return 0.2126*c[0]+0.7152*c[1]+0.0722*c[2]
def contrast(a,b):
    la,lb=sorted([lum(a),lum(b)],reverse=True); return (la+0.05)/(lb+0.05)

# Flag glyph in a 24x24 box: tall pole + flying flag.
# The flag fills from the pole outward: 0, 1/4, 1/2, 3/4, full. Unfilled part at low opacity.
PX0, PX1, PY0, PY1 = 8.0, 19.5, 4.0, 13.0   # flying flag: tapers from 9 tall at the pole to 6 at the fly
PEN = f"M{PX0} {PY0} L{PX1} 5.5 L{PX1} 11.5 L{PX0} {PY1} Z"
import math
def area_t(a):  # x-fraction whose cloth area share is a (height 9 -> 6)
    return 1.0 if a>=1 else (9-math.sqrt(81-45*a))/3
_clip_n = [0]
def glyph(frac, color, empty_op=0.35):
    _clip_n[0]+=1; cid=f"c{_clip_n[0]}"
    w=(PX1-PX0)*area_t(frac)
    base_op = empty_op if frac>0 else 0.12
    parts=[f'<path d="M7 3.2V20.8" stroke="{color}" stroke-width="2" stroke-linecap="round"/>',
           f'<path d="{PEN}" fill="{color}" fill-opacity="{base_op}" stroke="{color}" stroke-opacity="{empty_op}" stroke-width="0.8" stroke-linejoin="round"/>']
    if frac>0:
        parts.append(f'<clipPath id="{cid}"><rect x="{PX0-1}" y="{PY0-1}" width="{w+1:.3f}" height="{PY1-PY0+2}"/></clipPath>')
        parts.append(f'<path d="{PEN}" fill="{color}" stroke="{color}" stroke-width="0.8" stroke-linejoin="round" clip-path="url(#{cid})"/>')
    else:
        parts.append(f'<path d="{PEN}" fill="none" stroke="{color}" stroke-width="1.1" stroke-linejoin="round"/>')
    return "\n  ".join(parts)

def tile_svg(frac, title):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" role="img" aria-label="{title}">
  <title>{title}</title>
  <rect x="0.5" y="0.5" width="23" height="23" rx="5.5" fill="{TEAL}"/>
  {glyph(frac, "#FFFFFF")}
</svg>
'''
def mono_svg(frac, title):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" role="img" aria-label="{title}">
  <title>{title}</title>
  {glyph(frac, "currentColor", 0.3)}
</svg>
'''

def badge_svg(frac, long_label, model=None):
    # [icon AI][long label][model]  shields-like, 20px tall
    H=20; icon_w=22
    a_txt="AI"; a_w=icon_w+tw(a_txt,True)+8
    b_txt={"No AI":"none","AI ideas":"ideas","AI edited":"edited","AI drafted":"drafted","AI generated":"generated"}[long_label]
    b_w=tw(b_txt)+12
    segs=[]
    title=f"Coflag: {long_label}" + (f", {model}" if model else "")
    x=a_w
    body=[f'<rect width="{a_w:.1f}" height="{H}" fill="{TEAL}"/>',
          f'<g transform="translate(3,1) scale(0.75)">{glyph(frac,"#FFFFFF")}</g>',
          f'<text x="{icon_w+1}" y="14" fill="#fff" font-weight="bold" textLength="{tw(a_txt,True):.1f}">{a_txt}</text>',
          f'<rect x="{x:.1f}" width="{b_w:.1f}" height="{H}" fill="#14857B"/>',
          f'<text x="{x+6:.1f}" y="14" fill="#fff" textLength="{tw(b_txt):.1f}">{b_txt}</text>']
    total=a_w+b_w
    if model:
        m_w=tw(model)+12
        body += [f'<rect x="{total:.1f}" width="{m_w:.1f}" height="{H}" fill="{SLOT}"/>',
                 f'<text x="{total+6:.1f}" y="14" fill="#fff" textLength="{tw(model):.1f}">{model}</text>']
        total+=m_w
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{total:.1f}" height="{H}" viewBox="0 0 {total:.1f} {H}" role="img" aria-label="{title}">
  <title>{title}</title>
  <clipPath id="r"><rect width="{total:.1f}" height="{H}" rx="4"/></clipPath>
  <g clip-path="url(#r)" font-family="DejaVu Sans,Verdana,Geneva,sans-serif" font-size="11">
  {chr(10).join("    "+b for b in body)}
  </g>
</svg>
'''

def banner_svg():
    # large flag artwork: the mark with the name
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 320" width="640" height="320" role="img" aria-label="Coflag">
  <title>Coflag: say how much AI helped</title>
  <rect width="640" height="320" rx="28" fill="{TEAL}"/>
  <g transform="translate(40,40) scale(10)">{glyph(0.75,"#FFFFFF")}</g>
  <g font-family="DejaVu Sans,Verdana,Geneva,sans-serif" fill="#FFFFFF">
    <text x="300" y="150" font-size="64" font-weight="bold">Coflag</text>
    <text x="302" y="196" font-size="24" fill-opacity="0.85">Say how much AI helped.</text>
    <text x="302" y="250" font-size="20" fill-opacity="0.7">none · idea · edit · draft · gen</text>
  </g>
</svg>
'''

def write(path, s):
    full=os.path.join(OUT,path); os.makedirs(os.path.dirname(full),exist_ok=True)
    open(full,"w").write(s); return full

def png(svgpath, pngpath, w=None, scale=None):
    full=os.path.join(OUT,pngpath); os.makedirs(os.path.dirname(full),exist_ok=True)
    kw={}
    if w: kw=dict(output_width=w, output_height=w)
    if scale: kw=dict(scale=scale)
    cairosvg.svg2png(url=svgpath, write_to=full, **kw)

for i,(k,f,short,long,_) in enumerate(LEVELS):
    t=write(f"emoji/coflag-{i}-{k}.svg", tile_svg(f, f"Coflag: {long}"))
    write(f"emoji-mono/coflag-mono-{i}-{k}.svg", mono_svg(f, f"Coflag: {long}"))
    b=write(f"badge/coflag-{k}.svg", badge_svg(f, long))
    bm=write(f"badge/coflag-{k}-model.svg", badge_svg(f, long, "model-name"))
    for sz in (16,24,32,64,128,512):
        png(t, f"png/emoji/coflag-{i}-{k}-{sz}.png", w=sz)
    png(b, f"png/badge/coflag-{k}@2x.png", scale=2)
    png(bm, f"png/badge/coflag-{k}-model@2x.png", scale=2)
bn=write("flag/coflag-banner.svg", banner_svg())
png(bn, "png/flag/coflag-banner.png", scale=2)
print("contrast white/teal", round(contrast("#FFFFFF",TEAL),2),
      "teal/#111", round(contrast(TEAL,"#111111"),2), "teal/#fff bg", round(contrast(TEAL,"#FFFFFF"),2),
      "white/#14857B", round(contrast("#FFFFFF","#14857B"),2), "white/slot", round(contrast("#FFFFFF",SLOT),2))
