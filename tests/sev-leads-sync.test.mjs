import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtempSync,mkdirSync,writeFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join,resolve} from 'node:path';
import {spawnSync} from 'node:child_process';
const script=resolve('scripts/sync-sev-leads.mjs');
function run(feed){
 const dir=mkdtempSync(join(tmpdir(),'sev-test-'));
 try{
 mkdirSync(join(dir,'data'));writeFileSync(join(dir,'data/sev-leads-feed.json'),JSON.stringify(feed));
 return spawnSync(process.execPath,[script],{cwd:dir,env:{...process.env,SUPABASE_URL:'',SUPABASE_SERVICE_ROLE_KEY:''},encoding:'utf8'});
 }finally{rmSync(dir,{recursive:true,force:true})}
}
const good={lead_code:'TEST-1',name:'Testiyritys',kind:'supplier',province:'Pohjois-Pohjanmaa',segment:'Aurinkoenergia',source_url:'https://example.org'};
test('empty feed exits cleanly without credentials',()=>{const r=run([]);assert.equal(r.status,0,r.stderr);assert.match(r.stdout,/no new leads/)});
test('valid lead requires configured credentials',()=>{const r=run([good]);assert.notEqual(r.status,0);assert.match(r.stderr,/Missing GitHub Actions Supabase secrets/)});
test('unknown province is rejected',()=>{const r=run([{...good,province:'Etelä-Suomi'}]);assert.notEqual(r.status,0);assert.match(r.stderr,/Unknown province/)});
test('missing segment is rejected',()=>{const r=run([{...good,segment:''}]);assert.notEqual(r.status,0);assert.match(r.stderr,/Missing required lead fields/)});
test('duplicate code is rejected',()=>{const r=run([good,good]);assert.notEqual(r.status,0);assert.match(r.stderr,/Duplicate lead_code/)});
