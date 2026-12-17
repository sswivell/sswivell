$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

Write-Host "[*] Checking Python..."
$py = Get-Command python -ErrorAction SilentlyContinue
if (-not $py) { $py = Get-Command py -ErrorAction SilentlyContinue }
if (-not $py) {
    Write-Host "[*] Python not found. Installing via winget..."
    winget install -e --id Python.Python.3.12 --accept-source-agreements --accept-package-agreements --silent
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    $py = Get-Command python -ErrorAction SilentlyContinue
    if (-not $py) { $py = Get-Command py -ErrorAction SilentlyContinue }
}
if (-not $py) { throw "Python installation failed." }
Write-Host "[+] Using: $($py.Source)"

Write-Host "[*] Installing aiohttp..."
& $py.Source -m pip install --quiet --upgrade pip aiohttp

Write-Host "[*] Writing g.py..."
$script = @'
#!/usr/bin/env python3
import argparse,math,os,sys,time as tm,json,asyncio,getpass,base64,random,re,uuid
from datetime import datetime,timezone
from collections import Counter
import aiohttp
P1=((56,189,248),(129,140,248),(232,121,249));P2=((34,211,238),(52,211,153),(250,204,21),(244,114,182))
TTY=os.getenv("NO_COLOR") is None and sys.stdout.isatty();TC=os.getenv("COLORTERM","").lower() in {"truecolor","24bit"};CR=" · by swivel (@emptyworth)"
def cl(s):return f"\033[2K\r{s}" if sys.stdout.isatty() else s
def rgb(r,g,b):return f"\033[38;2;{max(0,min(255,r))};{max(0,min(255,g))};{max(0,min(255,b))}m"
def lerp(a,b,t):t=max(0.0,min(1.0,t));return tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))
def pal(p,pos):n=len(p);w=pos%n;s=int(w);return lerp(p[s%n],p[(s+1)%n],w-s)
def grad(txt,p=P1,ph=0.0,b=False):
 if not TTY:return txt
 pre="\033[1m" if b else ""
 if not TC or len(txt)<=1:return f"{pre}\033[96m{txt}\033[0m"
 sp_=max(1,len(txt)-1)
 return pre+"".join(ch if ch.isspace() else f"{rgb(*pal(p,(i/sp_)*(len(p)-1)+ph))}{ch}" for i,ch in enumerate(txt))+"\033[0m"
class Sty:
 def __init__(self,e):self.r="\033[0m" if e else "";self.b="\033[1m" if e else "";self.d="\033[2m" if e else "";self.s="\033[92m" if e else "";self.e="\033[91m" if e else "";self.y="\033[93m" if e else ""
S=Sty(TTY)
class Fmt(argparse.RawDescriptionHelpFormatter):
 def __init__(self,prog):super().__init__(prog,max_help_position=24,width=82)
 def _format_usage(self,u,a,g,p):return super()._format_usage(u,a,g,f"{S.b}Usage:{S.r} " if p is None else p)
 def start_section(self,h):super().start_section(grad(h,b=True))
def creds():print(f"\n  {grad('Credits',b=True)}\n  {S.d}{'─'*42}{S.r}\n  {S.b}{CR}{S.r}\n  {S.d}say hi on discord (@emptyworth){S.r}\n")
def spn(msg,d=0.8):
 if not sys.stdout.isatty():print(msg);return
 fr,dl,i="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏",tm.monotonic()+d,0
 while tm.monotonic()<dl:
  c=fr[i%len(fr)];gl=f"{rgb(*pal(P1,i*.22))}{S.b}{c}{S.r}" if (TTY and TC) else c
  lb=grad(msg,ph=i*.14) if (TTY and TC) else msg
  print(cl(f"{gl} {lb}"),end="",flush=True);tm.sleep(.05);i+=1
 print(cl(f"{S.s}✓{S.r} {msg}"))
def anim_seq(sc=0.6):print();spn("prep",d=.7*sc);spn("scan modules",d=.65*sc);print()
API="https://discord.com/api/v10"
UA_D="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) discord/1.0.9175 Chrome/128.0.6613.186 Electron/32.2.7 Safari/537.36"
UA_A="Discord-Android/280202;RNA"
HB=20;VF=10;VS=7;VI=0.05;BUILD=504649;MBUILD=280202
SUP=["WATCH_VIDEO","WATCH_VIDEO_ON_MOBILE","PLAY_ON_DESKTOP","STREAM_ON_DESKTOP","PLAY_ACTIVITY"]
V1N={"WATCH_VIDEO":"watchVideoTask","WATCH_VIDEO_ON_MOBILE":"watchVideoOnMobileTask","PLAY_ON_DESKTOP":"playOnDesktopTask","STREAM_ON_DESKTOP":"streamOnDesktopTask","PLAY_ACTIVITY":"playActivityTask"}
HDR={};UID=""
def _sig():
 v=uuid.uuid4().int
 for b in (119,108,100,91,84,75,61,55,48,38,24,11):v&=~(1<<b)
 return str(uuid.UUID(int=v))
def _sp_desktop(build):
 return base64.b64encode(json.dumps({"os":"Windows","browser":"Discord Client","release_channel":"stable","client_version":"1.0.9175","os_version":"10.0.26100","os_arch":"x64","app_arch":"x64","system_locale":"en-US","browser_user_agent":UA_D,"browser_version":"32.2.7","client_build_number":build,"native_build_number":59498,"client_event_source":None,"client_launch_id":str(uuid.uuid4()),"launch_signature":_sig(),"client_heartbeat_session_id":str(uuid.uuid4())},separators=(",",":")).encode()).decode()
def _sp_android():
 return base64.b64encode(json.dumps({"os":"Android","browser":"Discord Android","device":"a20e","system_locale":"en-US","has_client_mods":False,"browser_user_agent":"","browser_version":"","os_version":"34","client_build_number":MBUILD,"client_version":"280.2 - rn","release_channel":"stable","native_build_number":0,"client_event_source":None,"client_launch_id":str(uuid.uuid4()),"launch_signature":_sig(),"client_heartbeat_session_id":str(uuid.uuid4())},separators=(",",":")).encode()).decode()
def hdr(tok,a=False):
 if a:return {"Authorization":tok,"Content-Type":"application/json","Accept":"*/*","Accept-Language":"en-US,en;q=0.9","User-Agent":UA_A,"X-Super-Properties":_sp_android(),"X-Discord-Locale":"en-US","X-Discord-Timezone":"UTC","Origin":"https://discord.com","Referer":"https://discord.com/channels/@me"}
 return {"Authorization":tok,"Content-Type":"application/json","Accept":"*/*","Accept-Language":"en-US,en;q=0.9","User-Agent":UA_D,"X-Super-Properties":_sp_desktop(BUILD),"X-Discord-Locale":"en-US","X-Discord-Timezone":"UTC","Origin":"https://discord.com","Referer":"https://discord.com/channels/@me"}
def _g(d,*ks):
 if not isinstance(d,dict):return None
 for k in ks:
  if k in d and d[k] is not None:return d[k]
 return None
def tcfg(q):return _g(q.get("config") or {},"taskConfig","task_config","taskConfigV2","task_config_v2")
def qname(q):
 cfg=q.get("config") or {};msgs=cfg.get("messages") or {}
 return str(_g(msgs,"questName","quest_name") or _g(msgs,"gameTitle","game_title") or (cfg.get("application") or {}).get("name") or f"quest#{q.get('id','?')}").strip()
def qexp(q):return _g(q.get("config") or {},"expiresAt","expires_at")
def qaid(q):
 cfg=q.get("config") or {}
 for k in ("applicationId","application_id"):
  if cfg.get(k):return str(cfg[k])
 app=cfg.get("application") or {}
 if app.get("id"):return str(app["id"])
 tc=tcfg(q) or {}
 for t in SUP:
  td=(tc.get("tasks") or {}).get(t) or {}
  apps=td.get("applications") or []
  if apps and apps[0].get("id"):return str(apps[0]["id"])
  n=V1N.get(t)
  if n and isinstance(tc.get(n),dict):
   apps=tc[n].get("applications") or []
   if apps and apps[0].get("id"):return str(apps[0]["id"])
 return ""
def ust(q):
 us=_g(q,"userStatus","user_status");return us if isinstance(us,dict) else {}
def enrolled(q):return bool(_g(ust(q),"enrolledAt","enrolled_at"))
def completed(q):return bool(_g(ust(q),"completedAt","completed_at"))
def expired(q):
 e=qexp(q)
 if not e:return False
 try:return datetime.fromisoformat(str(e).replace("Z","+00:00"))<=datetime.now(timezone.utc)
 except Exception:return False
def ttype(q):
 tc=tcfg(q)
 if not tc:return None
 tasks=tc.get("tasks")
 if isinstance(tasks,dict):
  for t in SUP:
   if tasks.get(t) is not None:return t
 for t in SUP:
  if tc.get(V1N[t]) is not None:return t
 flat=json.dumps(q.get("config") or {},default=str).upper()
 for t in SUP:
  if t in flat:return t
 return None
def sneed(q):
 t=ttype(q)
 if not t:return 0
 tc=tcfg(q) or {}
 for src in ((tc.get("tasks") or {}).get(t),tc.get(V1N[t])):
  if isinstance(src,dict):
   try:return int(src.get("target",0) or 0)
   except (TypeError,ValueError):pass
 return 0
def sdone(q):
 us=ust(q)
 if us.get("streamProgressSeconds") is not None:
  try:return float(us["streamProgressSeconds"])
  except (TypeError,ValueError):pass
 t=ttype(q)
 if not t:return 0
 try:return float(((us.get("progress") or {}).get(t) or {}).get("value",0))
 except (TypeError,ValueError):return 0.0
def ets(q):
 e=_g(ust(q),"enrolledAt","enrolled_at")
 if e:
  try:return datetime.fromisoformat(str(e).replace("Z","+00:00")).timestamp()
  except Exception:pass
 return tm.time()
def isdone(q):return completed(q) or (sneed(q)>0 and sdone(q)>=sneed(q))
async def once(sess,m,u,h,b,dbg):
 try:
  async with sess.request(m,u,headers=h,json=b) as r:
   st=r.status
   try:data=await r.json()
   except Exception:data=await r.text()
   if dbg and st>=400:print(f"    {S.d}dbg {m} {u.split('discord.com')[-1]} → {st} {str(data)[:220]}{S.r}")
   return st,data
 except (aiohttp.ClientError,asyncio.TimeoutError) as e:return 0,{"error":str(e)}
async def req(sess,m,p,body=None,dbg=False):
 st,d=await once(sess,m,f"{API}{p}",HDR,body,dbg)
 if st in (401,403,404,405):st,d=await once(sess,m,f"https://discord.com/api/v9{p}",HDR,body,dbg)
 return st,d
async def fquests(sess,tok,dbg=False):
 bk={};ex=[];blk=None;ex_ids=[]
 async def _fetch(lb,a):
  st,d=await once(sess,"GET",f"{API}/quests/@me",hdr(tok,a),None,dbg)
  if st!=200:st,d=await once(sess,"GET",f"https://discord.com/api/v9/quests/@me",hdr(tok,a),None,dbg)
  if st!=200:
   if dbg:print(f"    {S.d}fetch[{lb}] {st} · {str(d)[:140]}{S.r}")
   return None
  return (lb,d)
 for r in await asyncio.gather(_fetch("desktop",False),_fetch("android",True),return_exceptions=True):
  if not isinstance(r,tuple):continue
  lb,d=r
  qs=d.get("quests") if isinstance(d,dict) else (d if isinstance(d,list) else [])
  for q in qs or []:
   if isinstance(q,dict) and q.get("id"):bk[(q["id"],ttype(q) or "?")]=q
  e=d.get("excluded_quests") if isinstance(d,dict) else []
  for x in e or []:
   if isinstance(x,dict) and x.get("id"):
    if tcfg(x):bk[(x["id"],ttype(x) or "?")]=x
    else:ex_ids.append(x["id"])
  b=_g(d,"quest_enrollment_blocked_until","questEnrollmentBlockedUntil") if isinstance(d,dict) else None
  if b:blk=b
 ids=list(dict.fromkeys(ex_ids))
 if ids:
  sem=asyncio.Semaphore(40)
  async def _pull(qid):
   async with sem:
    st,d=await once(sess,"GET",f"{API}/quests/{qid}",HDR,None,dbg)
   if st==200 and isinstance(d,dict) and tcfg(d):bk[(qid,ttype(d) or "?")]=d
   else:ex.append(qid)
  await asyncio.gather(*(_pull(q) for q in ids),return_exceptions=True)
 return list(bk.values()),{"excluded":ex,"blocked":blk}
async def enroll(sess,tok,q,dbg=False):
 qid=q.get("id")
 pl={"location":11,"is_targeted":False,"metadata_raw":None,"metadata_sealed":None,"traffic_metadata_raw":q.get("traffic_metadata_raw"),"traffic_metadata_sealed":q.get("traffic_metadata_sealed")}
 for body in (pl,{"location":11}):
  st,d=await once(sess,"POST",f"{API}/quests/{qid}/enroll",HDR,body,dbg)
  if st in (200,201,204):return True
  if st==400 and "already" in str(d).lower():return True
  if st==429:
   ra=5.0
   if isinstance(d,dict):
    try:ra=float(d.get("retry_after",5000))/1000.0
    except (TypeError,ValueError):ra=5.0
   await asyncio.sleep(min(ra,3));continue
 return False
async def svid(sess,q,ts,dbg=False):return await once(sess,"POST",f"{API}/quests/{q['id']}/video-progress",HDR,{"timestamp":ts},dbg)
async def cvid(sess,q,dbg=False):
 n=sneed(q);done=sdone(q);nm=qname(q)
 if n<=0:return False
 comp=False;ea=ets(q);lp=0
 while True:
  ma=int(tm.time()-ea)+VF;diff=ma-done;ts0=done+VS
  if diff>=VS:
   ts=min(n,ts0+random.random())
   st,d=await svid(sess,q,ts,dbg)
   if st==429:
    ra=5.0
    if isinstance(d,dict):
     try:ra=float(d.get("retry_after",5000))/1000.0
     except (TypeError,ValueError):ra=5.0
    await asyncio.sleep(max(ra,0.3));continue
   if st>=400:print(f"\n  {S.e}✗ video · {nm} · {st} · {str(d)[:140]}{S.r}");return False
   if isinstance(d,dict) and d.get("completed_at"):comp=True
   done=min(n,ts0)
   now=tm.time()
   if now-lp>=1:print(cl(f"  {S.d}·{S.r} video · {nm} · {done:.0f}/{n}s"),end="",flush=True);lp=now
  if ts0>=n:break
  await asyncio.sleep(VI)
 if not comp:
  for _ in range(5):
   st,d=await svid(sess,q,n,dbg)
   if st==429:
    ra=5.0
    if isinstance(d,dict):
     try:ra=float(d.get("retry_after",5000))/1000.0
     except (TypeError,ValueError):ra=5.0
    await asyncio.sleep(max(ra,0.3));continue
   break
  if st>=400:print(f"\n  {S.e}✗ video final · {nm} · {st}{S.r}");return False
 print(cl(f"  {S.s}✓{S.r} video · {nm} · {n}s"))
 return True
async def shb(sess,q,term=False,dbg=False):
 aid=qaid(q) or "0";t=ttype(q);uid=UID or "0"
 if t=="PLAY_ACTIVITY":pl={"stream_key":f"call:{uid}:1","terminal":term,"application_id":aid}
 else:pl={"stream_key":f"call:{q['id']}:1","terminal":term,"application_id":aid}
 return await once(sess,"POST",f"{API}/quests/{q['id']}/heartbeat",HDR,pl,dbg)
async def chb(sess,q,dbg=False):
 t=ttype(q);n=sneed(q);done=sdone(q);nm=qname(q)
 if n<=0 or not t:return False
 while done<n:
  st,d=await shb(sess,q,False,dbg)
  if st==200 and isinstance(d,dict):
   pr=d.get("progress") or {}
   if t in pr:
    try:done=float(pr[t].get("value",done))
    except (TypeError,ValueError):pass
   print(cl(f"  {S.d}·{S.r} {nm} {done:.0f}/{n}s"),end="",flush=True)
   if d.get("completed_at") or done>=n:break
  elif st==429:
   ra=10.0
   if isinstance(d,dict):
    try:ra=float(d.get("retry_after",10000))/1000.0
    except (TypeError,ValueError):ra=10.0
   await asyncio.sleep(min(ra,10));continue
  elif st>=400:print(f"\n  {S.e}✗ heartbeat · {nm} · {st} · {str(d)[:140]}{S.r}");return False
  await asyncio.sleep(HB)
 await shb(sess,q,True,dbg)
 print(cl(f"  {S.s}✓{S.r} {t.lower()} · {nm} · {n}s"))
 return True
async def doq(sess,tok,q,dry=False,dbg=False):
 t=ttype(q);nm=qname(q);n=sneed(q);dn=sdone(q)
 if not t:print(f"  {S.d}- skip · {nm}{S.r}");return
 if isdone(q):print(f"  {S.d}- done · {nm}{S.r}");return
 if dry:print(f"  · {S.y}dry{S.r} · {t:22s} · {nm} · {dn:.0f}/{n}s · {'enrolled' if enrolled(q) else 'not enrolled'}");return
 if not enrolled(q):
  if not await enroll(sess,tok,q,dbg):print(f"  {S.e}✗ enroll · {nm}{S.r}");return
  print(f"  {S.s}✓{S.r} enrolled · {nm}")
 if t in ("WATCH_VIDEO","WATCH_VIDEO_ON_MOBILE"):await cvid(sess,q,dbg)
 elif t in ("PLAY_ON_DESKTOP","STREAM_ON_DESKTOP","PLAY_ACTIVITY"):await chb(sess,q,dbg)
async def run(tok,dry=False,dbg=False):
 global HDR,UID
 async with aiohttp.ClientSession(connector=aiohttp.TCPConnector(limit=200,ttl_dns_cache=300),timeout=aiohttp.ClientTimeout(total=60)) as sess:
  t0=tm.time();spn("connect",d=0.15);HDR=hdr(tok)
  st,me=await req(sess,"GET","/users/@me",dbg=dbg)
  if st!=200:print(f"  {S.e}token invalid · {st}{S.r}");return 1
  UID=str(me.get("id","?"));spn(f"logged in · {me.get('username','?')} ({UID})",d=0.05)
  spn("fetch quests",d=0.05);qs,meta=await fquests(sess,tok,dbg)
  rs=Counter();ok=[]
  for q in qs:
   if isdone(q):rs["done"]+=1;continue
   if expired(q):rs["expired"]+=1;continue
   if not ttype(q):rs["no-task"]+=1;continue
   rs["usable"]+=1;ok.append(q)
  print(f"  {S.d}fetched {len(qs)} in {tm.time()-t0:.2f}s · excluded {len(meta.get('excluded') or [])} · {dict(rs)}{S.r}")
  if meta.get("blocked"):print(f"  {S.y}enrollment blocked until {meta['blocked']}{S.r}")
  if not ok:print(f"  {S.d}nothing usable{S.r}");return 0
  kn=Counter(ttype(q) or "?" for q in ok)
  print(f"  {S.b}processing {len(ok)} quests{S.r}")
  for k,n in kn.items():print(f"  {S.s}✓{S.r} {k:22s} × {n}")
  print()
  await asyncio.gather(*(doq(sess,tok,q,dry,dbg) for q in ok),return_exceptions=True)
  print(f"\n  {S.s}done in {tm.time()-t0:.1f}s{S.r}")
  return 0
def ptok():
 print(f"  {S.d}user token (hidden · ctrl-c to abort){S.r}")
 try:t=getpass.getpass(prompt=f"  {grad('token',b=True)} › ")
 except (EOFError,KeyboardInterrupt):print();return None
 return (t or "").strip() or None
def main():
 p=argparse.ArgumentParser(prog="_ui",description=f"{S.d}{CR}{S.r}",formatter_class=Fmt,add_help=False,allow_abbrev=False)
 p.add_argument("--help",action="help",help="help");p.add_argument("--no-anim",action="store_true",help="no anim");p.add_argument("--dry",action="store_true",help="list only");p.add_argument("--debug",action="store_true",help="verbose 4xx");p.add_argument("args",nargs="*",help="args")
 a,_=p.parse_known_args()
 if not a.no_anim:anim_seq(0.15)
 tok=ptok()
 if not tok:print(f"  {S.e}no token · aborting{S.r}");return 1
 try:rc=asyncio.run(run(tok,dry=a.dry,dbg=a.debug))
 except KeyboardInterrupt:print(f"\n  {S.d}stopped{S.r}");rc=0
 creds();return rc
if __name__=="__main__":sys.exit(main())
'@

$path = Join-Path (Get-Location) "g.py"
[System.IO.File]::WriteAllText($path, $script, [System.Text.Encoding]::UTF8)
Write-Host "[+] Wrote $path"

Write-Host "[*] Launching g.py..."
& $py.Source $path(qid)
  await asyncio.gather(*(_pull(q) for q in ids),return_exceptions=True)
 return list(bk.values()),{"excluded":ex,"blocked":blk}
async def enroll(sess,tok,q,dbg=False):
 qid=q.get("id")
 pl={"location":11,"is_targeted":False,"metadata_raw":None,"metadata_sealed":None,"traffic_metadata_raw":q.get("traffic_metadata_raw"),"traffic_metadata_sealed":q.get("traffic_metadata_sealed")}
 for body in (pl,{"location":11}):
  st,d=await once(sess,"POST",f"{API}/quests/{qid}/enroll",HDR,body,dbg)
  if st in (200,201,204):return True
  if st==400 and "already" in str(d).lower():return True
  if st==429:
   ra=5.0
   if isinstance(d,dict):
    try:ra=float(d.get("retry_after",5000))/1000.0
    except (TypeError,ValueError):ra=5.0
   await asyncio.sleep(min(ra,3));continue
 return False
async def svid(sess,q,ts,dbg=False):return await once(sess,"POST",f"{API}/quests/{q['id']}/video-progress",HDR,{"timestamp":ts},dbg)
async def cvid(sess,q,dbg=False):
 n=sneed(q);done=sdone(q);nm=qname(q)
 if n<=0:return False
 comp=False;ea=ets(q);lp=0
 while True:
  ma=int(tm.time()-ea)+VF;diff=ma-done;ts0=done+VS
  if diff>=VS:
   ts=min(n,ts0+random.random())
   st,d=await svid(sess,q,ts,dbg)
   if st==429:
    ra=5.0
    if isinstance(d,dict):
     try:ra=float(d.get("retry_after",5000))/1000.0
     except (TypeError,ValueError):ra=5.0
    await asyncio.sleep(max(ra,0.3));continue
   if st>=400:print(f"\n  {S.e}✗ video · {nm} · {st} · {str(d)[:140]}{S.r}");return False
   if isinstance(d,dict) and d.get("completed_at"):comp=True
   done=min(n,ts0)
   now=tm.time()
   if now-lp>=1:print(cl(f"  {S.d}·{S.r} video · {nm} · {done:.0f}/{n}s"),end="",flush=True);lp=now
  if ts0>=n:break
  await asyncio.sleep(VI)
 if not comp:
  for _ in range(5):
   st,d=await svid(sess,q,n,dbg)
   if st==429:
    ra=5.0
    if isinstance(d,dict):
     try:ra=float(d.get("retry_after",5000))/1000.0
     except (TypeError,ValueError):ra=5.0
    await asyncio.sleep(max(ra,0.3));continue
   break
  if st>=400:print(f"\n  {S.e}✗ video final · {nm} · {st}{S.r}");return False
 print(cl(f"  {S.s}✓{S.r} video · {nm} · {n}s"))
 return True
async def shb(sess,q,term=False,dbg=False):
 aid=qaid(q) or "0";t=ttype(q);uid=UID or "0"
 if t=="PLAY_ACTIVITY":pl={"stream_key":f"call:{uid}:1","terminal":term,"application_id":aid}
 else:pl={"stream_key":f"call:{q['id']}:1","terminal":term,"application_id":aid}
 return await once(sess,"POST",f"{API}/quests/{q['id']}/heartbeat",HDR,pl,dbg)
async def chb(sess,q,dbg=False):
 t=ttype(q);n=sneed(q);done=sdone(q);nm=qname(q)
 if n<=0 or not t:return False
 while done<n:
  st,d=await shb(sess,q,False,dbg)
  if st==200 and isinstance(d,dict):
   pr=d.get("progress") or {}
   if t in pr:
    try:done=float(pr[t].get("value",done))
    except (TypeError,ValueError):pass
   print(cl(f"  {S.d}·{S.r} {nm} {done:.0f}/{n}s"),end="",flush=True)
   if d.get("completed_at") or done>=n:break
  elif st==429:
   ra=10.0
   if isinstance(d,dict):
    try:ra=float(d.get("retry_after",10000))/1000.0
    except (TypeError,ValueError):ra=10.0
   await asyncio.sleep(min(ra,10));continue
  elif st>=400:print(f"\n  {S.e}✗ heartbeat · {nm} · {st} · {str(d)[:140]}{S.r}");return False
  await asyncio.sleep(HB)
 await shb(sess,q,True,dbg)
 print(cl(f"  {S.s}✓{S.r} {t.lower()} · {nm} · {n}s"))
 return True
async def doq(sess,tok,q,dry=False,dbg=False):
 t=ttype(q);nm=qname(q);n=sneed(q);dn=sdone(q)
 if not t:print(f"  {S.d}- skip · {nm}{S.r}");return
 if isdone(q):print(f"  {S.d}- done · {nm}{S.r}");return
 if dry:print(f"  · {S.y}dry{S.r} · {t:22s} · {nm} · {dn:.0f}/{n}s · {'enrolled' if enrolled(q) else 'not enrolled'}");return
 if not enrolled(q):
  if not await enroll(sess,tok,q,dbg):print(f"  {S.e}✗ enroll · {nm}{S.r}");return
  print(f"  {S.s}✓{S.r} enrolled · {nm}")
 if t in ("WATCH_VIDEO","WATCH_VIDEO_ON_MOBILE"):await cvid(sess,q,dbg)
 elif t in ("PLAY_ON_DESKTOP","STREAM_ON_DESKTOP","PLAY_ACTIVITY"):await chb(sess,q,dbg)
async def run(tok,dry=False,dbg=False):
 global HDR,UID
 async with aiohttp.ClientSession(connector=aiohttp.TCPConnector(limit=200,ttl_dns_cache=300),timeout=aiohttp.ClientTimeout(total=60)) as sess:
  t0=tm.time();spn("connect",d=0.15);HDR=hdr(tok)
  st,me=await req(sess,"GET","/users/@me",dbg=dbg)
  if st!=200:print(f"  {S.e}token invalid · {st}{S.r}");return 1
  UID=str(me.get("id","?"));spn(f"logged in · {me.get('username','?')} ({UID})",d=0.05)
  spn("fetch quests",d=0.05);qs,meta=await fquests(sess,tok,dbg)
  rs=Counter();ok=[]
  for q in qs:
   if isdone(q):rs["done"]+=1;continue
   if expired(q):rs["expired"]+=1;continue
   if not ttype(q):rs["no-task"]+=1;continue
   rs["usable"]+=1;ok.append(q)
  print(f"  {S.d}fetched {len(qs)} in {tm.time()-t0:.2f}s · excluded {len(meta.get('excluded') or [])} · {dict(rs)}{S.r}")
  if meta.get("blocked"):print(f"  {S.y}enrollment blocked until {meta['blocked']}{S.r}")
  if not ok:print(f"  {S.d}nothing usable{S.r}");return 0
  kn=Counter(ttype(q) or "?" for q in ok)
  print(f"  {S.b}processing {len(ok)} quests{S.r}")
  for k,n in kn.items():print(f"  {S.s}✓{S.r} {k:22s} × {n}")
  print()
  await asyncio.gather(*(doq(sess,tok,q,dry,dbg) for q in ok),return_exceptions=True)
  print(f"\n  {S.s}done in {tm.time()-t0:.1f}s{S.r}")
  return 0
def ptok():
 print(f"  {S.d}user token (hidden · ctrl-c to abort){S.r}")
 try:t=getpass.getpass(prompt=f"  {grad('token',b=True)} › ")
 except (EOFError,KeyboardInterrupt):print();return None
 return (t or "").strip() or None
def main():
 p=argparse.ArgumentParser(prog="_ui",description=f"{S.d}{CR}{S.r}",formatter_class=Fmt,add_help=False,allow_abbrev=False)
 p.add_argument("--help",action="help",help="help");p.add_argument("--no-anim",action="store_true",help="no anim");p.add_argument("--dry",action="store_true",help="list only");p.add_argument("--debug",action="store_true",help="verbose 4xx");p.add_argument("args",nargs="*",help="args")
 a,_=p.parse_known_args()
 if not a.no_anim:anim_seq(0.15)
 tok=ptok()
 if not tok:print(f"  {S.e}no token · aborting{S.r}");return 1
 try:rc=asyncio.run(run(tok,dry=a.dry,dbg=a.debug))
 except KeyboardInterrupt:print(f"\n  {S.d}stopped{S.r}");rc=0
 creds();return rc
if __name__=="__main__":sys.exit(main())
'@

$path = Join-Path (Get-Location) "g.py"
[System.IO.File]::WriteAllText($path, $script, [System.Text.Encoding]::UTF8)
Write-Host "[+] Wrote $path"

Write-Host "[*] Launching g.py..."
& $py.Source $path
