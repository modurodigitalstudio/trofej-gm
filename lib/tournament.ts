export type Division = "junior" | "senior";
export type Team = { id:string; division:Division; name:string; group_name:string|null; points_adjustment:number; created_at:string };
export type Match = { id:string; division:Division; stage:string; group_name:string|null; home_team_id:string|null; away_team_id:string|null; home_score:number|null; away_score:number|null; match_date:string|null; venue:string|null; round_order:number; created_at:string };
export type Settings = { id:number; division:Division; title:string; event_date:string|null; venue:string; format:number; status:string; description:string; qualification_per_group:number; updated_at?:string };
export type Player = { id:string; division:Division; team_id:string; name:string; shirt_number:number|null; created_at:string };
export type PlayerGoal = { id:string; division:Division; match_id:string; player_id:string; goal_count:number; created_at:string };
export type Standing = Team & { played:number; wins:number; draws:number; losses:number; gf:number; ga:number; gd:number; points:number };
export function groupSizes(n:number):number[] {
 const map:Record<number,number[]>={6:[3,3],7:[4,3],8:[4,4],9:[3,3,3],10:[5,5],11:[4,4,3],12:[4,4,4],13:[4,3,3,3],14:[4,4,3,3],15:[3,3,3,3,3],16:[4,4,4,4]};
 return map[n]||[];
}
export function roundRobin(ids:string[]) {
 const a=[...ids]; if(a.length%2)a.push("__BYE__");
 const out:{home_team_id:string;away_team_id:string;round_order:number}[]=[];
 for(let r=0;r<a.length-1;r++){
  for(let i=0;i<a.length/2;i++){const x=a[i],y=a[a.length-1-i];if(x!=="__BYE__"&&y!=="__BYE__")out.push({home_team_id:x,away_team_id:y,round_order:r+1});}
  a.splice(1,0,a.pop()!);
 }
 return out;
}
export function standingsFor(group:string, teams:Team[], matches:Match[]):Standing[] {
 const rows=teams.filter(t=>t.group_name===group).map(t=>{
  let played=0,wins=0,draws=0,losses=0,gf=0,ga=0,points=t.points_adjustment||0;
  matches.filter(m=>m.stage==="group"&&m.group_name===group&&(m.home_team_id===t.id||m.away_team_id===t.id)).forEach(m=>{
   if(m.home_score===null||m.away_score===null)return;
   const home=m.home_team_id===t.id, a=home?m.home_score:m.away_score, b=home?m.away_score:m.home_score;
   played++;gf+=a;ga+=b;
   if(a>b){wins++;points+=3}else if(a===b){draws++;points++}else losses++;
  });
  return {...t,played,wins,draws,losses,gf,ga,gd:gf-ga,points};
 });
 return rows.sort((a,b)=>b.points-a.points||b.gd-a.gd||b.gf-a.gf||a.name.localeCompare(b.name,"sr"));
}
export function qualifiedTeams(teams:Team[],matches:Match[],perGroup:number) {
 const groups=Array.from(new Set(teams.map(t=>t.group_name).filter(Boolean))) as string[];
 const qualified:Standing[]=[];
 groups.sort().forEach(g=>qualified.push(...standingsFor(g,teams,matches).slice(0,perGroup)));
 return qualified.sort((a,b)=>b.points-a.points||b.gd-a.gd||b.gf-a.gf||a.name.localeCompare(b.name,"sr"));
}
export function makeKnockout(qualified:Standing[]) {
 const n=qualified.length;
 if(n<2) return {rounds:[] as {stage:string;pairs:[string|null,string|null][]}[],message:"Potrebne su najmanje dve kvalifikovane ekipe."};
 const power=2**Math.floor(Math.log2(n));
 const byes=n-power;
 const playInCount=n-power;
 const seeded=qualified.map(x=>x.id);
 const rounds:{stage:string;pairs:[string|null,string|null][]}[]=[];
 let next:string[]=[];
 if(byes>0){
   const low=seeded.slice(power);
   const pairs:[string|null,string|null][]=[];
   for(let i=0;i<low.length/2;i++) pairs.push([low[i],low[low.length-1-i]]);
   rounds.push({stage:"Preliminarna runda",pairs});
   next=[...seeded.slice(0,power),...Array.from({length:pairs.length},(_,i)=>`WIN_${i+1}`)];
 } else next=[...seeded];
 let roundName=(count:number)=>count===2?"Finale":count===4?"Polufinale":count===8?"Četvrtfinale":`Runda ${count}`;
 while(next.length>1){
   const pairs:[string|null,string|null][]=[];
   for(let i=0;i<next.length/2;i++) pairs.push([next[i],next[next.length-1-i]]);
   rounds.push({stage:roundName(next.length),pairs});
   next=pairs.map((_,i)=>`WIN_${rounds.length}_${i+1}`);
 }
 return {rounds,message:playInCount?`${playInCount} ekipe igraju preliminarnu rundu; najbolje rangirani dobijaju prolaz dalje.`:"Direktna nokaut završnica."};
}
