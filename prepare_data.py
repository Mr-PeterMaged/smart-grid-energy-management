"""Build data/feeder.csv: hourly load of a Portuguese feeder and Lisbon weather, 2013-2014.
Needs data/raw/load.zip from https://archive.ics.uci.edu/dataset/321 (249 MB, CC BY 4.0)."""
import datetime as dt, json, os, urllib.request, zipfile, zoneinfo
import numpy as np
S = 'https://archive.ics.uci.edu/static/public/321/electricityloaddiagrams20112014.zip'
os.makedirs('data/raw', exist_ok=True)
if not os.path.exists('data/raw/load.zip'): urllib.request.urlretrieve(S, 'data/raw/load.zip')
f = zipfile.ZipFile('data/raw/load.zip').open('LD2011_2014.txt'); f.readline(); H, T, acc, n = [], [], np.zeros(370), 0
for l in f:
    t = l[1:20].decode()
    if t <= '2013-01-01 00:00:00': continue
    acc += np.array(l.decode()[22:].replace(',', '.').split(';'), float); n += 1
    if t[14:16] == '00': H.append(acc/n); T.append(dt.datetime.fromisoformat(t)-dt.timedelta(hours=1)); acc = np.zeros(370); n = 0     # kW over the hour that starts at T
H = np.array(H); m = H.mean(0); pick = (m > 20) & (m < 150) & ((H == 0).mean(0) < 0.03); L = H[:, pick].sum(1); print(pick.sum(), 'customers, mean %.0f kW, peak %.0f kW' % (L.mean(), L.max()))
u = 'https://archive-api.open-meteo.com/v1/archive?latitude=38.72&longitude=-9.14&start_date=2013-01-01&end_date=2014-12-31&hourly=temperature_2m,shortwave_radiation&timezone=UTC'
w = json.load(urllib.request.urlopen(u, timeout=90))['hourly']; W = dict(zip(w['time'], zip(w['temperature_2m'], w['shortwave_radiation']))); z = zoneinfo.ZoneInfo('Europe/Lisbon'); out = []
for t, x in zip(T, L):
    a = t.replace(tzinfo=z).astimezone(dt.timezone.utc); b = a+dt.timedelta(hours=1)              # radiation is the mean of the hour before its time stamp
    if b.strftime('%Y-%m-%dT%H:00') in W: out.append((t.strftime('%Y-%m-%d %H:00'), x, W[a.strftime('%Y-%m-%dT%H:00')][0], W[b.strftime('%Y-%m-%dT%H:00')][1]))
open('data/feeder.csv', 'w', newline='\n').write('local_time,load_kW,temperature_C,sun_Wm2\n' + ''.join('%s,%.1f,%.1f,%.0f\n' % r for r in out)); print(len(out), 'hours')
