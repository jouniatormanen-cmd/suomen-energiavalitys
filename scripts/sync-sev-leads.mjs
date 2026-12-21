import {readFileSync} from 'node:fs';
const provinceToRegion = {
'Uusimaa':'Etelä-Suomi','Kanta-Häme':'Etelä-Suomi','Päijät-Häme':'Etelä-Suomi',
'Varsinais-Suomi':'Lounais- ja Länsi-Suomi','Satakunta':'Lounais- ja Länsi-Suomi','Pirkanmaa':'Lounais- ja Länsi-Suomi','Ahvenanmaa':'Lounais- ja Länsi-Suomi',
'Etelä-Pohjanmaa':'Pohjanmaa ja Keski-Suomi','Pohjanmaa':'Pohjanmaa ja Keski-Suomi','Keski-Pohjanmaa':'Pohjanmaa ja Keski-Suomi','Keski-Suomi':'Pohjanmaa ja Keski-Suomi',
'Kymenlaakso':'Itä- ja Kaakkois-Suomi','Etelä-Karjala':'Itä- ja Kaakkois-Suomi','Etelä-Savo':'Itä- ja Kaakkois-Suomi','Pohjois-Savo':'Itä- ja Kaakkois-Suomi','Pohjois-Karjala':'Itä- ja Kaakkois-Suomi',
'Pohjois-Pohjanmaa':'Pohjois-Suomi','Kainuu':'Pohjois-Suomi','Lappi':'Pohjois-Suomi'};
const kinds=new Set(['supplier','business','housing_company','household_area','energy_company']);
const feed=JSON.parse(readFileSync('data/sev-leads-feed.json','utf8'));
if(!Array.isArray(feed))throw Error('Lead feed must be a JSON array');
const seen=new Set(),rows=[];
for(const [i,raw] of feed.entries()){
 if(!raw||typeof raw!=='object')throw Error('Invalid item '+i);
 const {lead_code,name,kind,province,segment,source_url}=raw;
 if(!lead_code||!name||!kinds.has(kind)||!segment||!source_url)throw Error('Missing required lead fields at item '+i);
 if(!provinceToRegion[province])throw Error('Unknown province at item '+i+': '+province);
 if(seen.has(lead_code))throw Error('Duplicate lead_code in feed: '+lead_code);
 seen.add(lead_code);
 const url=new URL(source_url);if(!['http:','https:'].includes(url.protocol))throw Error('Invalid source protocol');
 // Automatically publish structurally validated leads; potential means not independently verified.
 const allowed=['lead_code','name','kind','province','municipality','address','segment','description','potential_reason','public_contact','source_url','source_checked_at','next_action'];
 const row=Object.fromEntries(allowed.filter(k=>raw[k]!==undefined&&raw[k]!==null).map(k=>[k,raw[k]]));
 row.region=provinceToRegion[province];row.verification='potential';row.review_status='approved';row.pipeline='new';
 rows.push(row);
}
if(!rows.length){console.log('SEV: no new leads in feed; nothing to sync');process.exit(0)}
const base=process.env.SUPABASE_URL,key=process.env.SUPABASE_SERVICE_ROLE_KEY;
if(!base||!key)throw Error('Missing GitHub Actions Supabase secrets');
const headers={apikey:key,Authorization:'Bearer '+key,'Content-Type':'application/json'};
let inserted=0,skipped=0;
for(const row of rows){
 const check=await fetch(base+'/rest/v1/sev_leads?lead_code=eq.'+encodeURIComponent(row.lead_code)+'&select=id',{headers});
 if(!check.ok)throw Error('Lookup failed: HTTP '+check.status);
 const existing=await check.json();
 if(existing.length){skipped++;continue} // Never overwrite reviewed leads or sales progress.
 const response=await fetch(base+'/rest/v1/sev_leads',{method:'POST',headers:{...headers,Prefer:'return=minimal'},body:JSON.stringify(row)});
 if(!response.ok)throw Error('Insert failed for '+row.lead_code+': HTTP '+response.status);
 inserted++;
}
console.log('SEV sync: added '+inserted+' leads; skipped '+skipped+' existing');
