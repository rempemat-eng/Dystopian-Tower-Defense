// Rigid triangle pairs, sampled from Godot. Local BVHs survive every frame.
// Compare edges in both directions. Coplanar contact is allowed, piercing is not.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <set>
#include <string>
#include <vector>
using namespace std;
FILE *in;
void read_all(void *p, size_t n){if (n && fread(p,1,n,in)!=n) {fprintf(stderr,"Incomplete pose stream\n");exit(2);}}
int number(){int x;read_all(&x,4);return x;}
string label(){string s(number(),0);read_all(s.data(),s.size());return s;}
struct V {
 float x,y,z;
 float operator[](int i)const{return i==0?x:i==1?y:z;}
 V operator+(V a)const{return {x+a.x,y+a.y,z+a.z};}
 V operator-(V a)const{return {x-a.x,y-a.y,z-a.z};}
 V operator*(float f)const{return {x*f,y*f,z*f};}
 float dot(V a)const{return x*a.x+y*a.y+z*a.z;}
 V cross(V a)const{return {y*a.z-z*a.y,z*a.x-x*a.z,x*a.y-y*a.x};}
};
struct T {
 V x,y,z,p;
 V apply(V v)const{return p+x*v.x+y*v.y+z*v.z;}
};
struct Box {
 V lo{1e6,1e6,1e6},hi{-1e6,-1e6,-1e6};
 void add(V q){lo={min(lo.x,q.x),min(lo.y,q.y),min(lo.z,q.z)};hi={max(hi.x,q.x),max(hi.y,q.y),max(hi.z,q.z)};}
 bool overlaps(const Box& b)const{
  for(int i=0;i<3;i++)if(lo[i]>b.hi[i]||hi[i]<b.lo[i])return false;
  return true;
 }
 Box pose(const T& t)const{
  V c=t.apply((lo+hi)*.5f),r=(hi-lo)*.5f;
  auto a=[](V v){return V{abs(v.x),abs(v.y),abs(v.z)};};
  V d=a(t.x)*r.x+a(t.y)*r.y+a(t.z)*r.z;
  return {c-d,c+d};
 }
};
// A fitting bolts into the sill. Ignore those mounting contacts up to
// 24 cm in fitting mode only. Operators still need full-height clearance.
float inspect_above=-1e6f;
struct Face {
 V v[3];
 Face pose(const T& t)const{return {t.apply(v[0]),t.apply(v[1]),t.apply(v[2])};}
 bool pierces(const Face& f,V& hit)const{
  V u=f.v[1]-f.v[0],w=f.v[2]-f.v[0],n=u.cross(w);
  float nn=n.dot(n);
  if(nn<1e-17f)return false;
  // Ignore tangent contact within one tenth of a road millimetre.
  float eps=.0001f*sqrtf(nn);
  for(int i=0;i<3;i++){
   V a=v[i]-f.v[0],b=v[(i+1)%3]-f.v[0];
   float h=n.dot(a),k=n.dot(b);
   if(!((h>eps&&k< -eps)||(h< -eps&&k>eps)))continue;
   V p=a+(b-a)*(h/(h-k));
   float s=p.cross(w).dot(n),t=u.cross(p).dot(n);
   if(s>=0&&t>=0&&s+t<=nn){hit=p+f.v[0];if(hit.y>inspect_above)return true;}
  }
  return false;
 }
};
struct Node{Box local,world;int start,end,left=-1,right=-1,frame=-1;};
int tick;
struct Surface{
 Face world;
 Box bounds;
 int frame=-1;
};
struct Mesh{
 vector<Surface> cache;vector<Face> faces;
 vector<Node> tree;
 T transform;string name;int who;bool visible;
 int build(int a,int b){
  int index=tree.size();
  Node q;q.start=a;q.end=b;
  for(int i=a;i<b;i++)for(auto v:faces[i].v)q.local.add(v);
  tree.push_back(q);
  if(b-a>6){
   auto d=q.local.hi-q.local.lo;int k=d.y>d.x?1:0;if(d.z>d[k])k=2;
   int m=(a+b)/2;
   nth_element(faces.begin()+a,faces.begin()+m,faces.begin()+b,[k](const Face& f,const Face& g){
    return f.v[0][k]+f.v[1][k]+f.v[2][k]<g.v[0][k]+g.v[1][k]+g.v[2][k];});
   int l=build(a,m),r=build(m,b);
   tree[index].left=l;tree[index].right=r;
  }
  return index;
 }
 Box& box(Node& n){if(n.frame!=tick){n.world=n.local.pose(transform);n.frame=tick;}return n.world;}
 Surface& posed(int i){
  if(cache.empty()) cache.resize(faces.size());
  auto& s=cache[i];
  if(s.frame!=tick){
   s.frame=tick;
   s.world=faces[i].pose(transform);
   s.bounds=Box();
   for(auto v:s.world.v)s.bounds.add(v);
  }
  return s;
 }
 bool collides(Mesh& m,V& hit,int x=0,int y=0){
  Node& a=tree[x];Node& b=m.tree[y];
  if(box(a).hi.y<=inspect_above||m.box(b).hi.y<=inspect_above||!box(a).overlaps(m.box(b)))return false;
  if(a.left>=0&&(b.left<0||a.end-a.start>b.end-b.start))
   return collides(m,hit,a.left,y)||collides(m,hit,a.right,y);
  if(b.left>=0)return collides(m,hit,x,b.left)||collides(m,hit,x,b.right);
  for(int i=a.start;i<a.end;i++){
   auto& s=posed(i);
   if(!s.bounds.overlaps(m.box(b)))continue;
   auto& f=s.world;
   for(int j=b.start;j<b.end;j++){
    auto& t=m.posed(j);
    if(!s.bounds.overlaps(t.bounds))continue;
    auto& g=t.world;
    if(f.pierces(g,hit)||g.pierces(f,hit))return true;
   }
  }
  return false;
 }
};
int inspect(bool fittings,bool all){
 inspect_above=fittings?.24f:-1e6f;
 int tested=0,cycles=0,errors=0;
 for(;;){
  string key=label();if(key.empty())break;
  int count=number(),frames=number();
  // The wrecking jib reuses the saw controls and the brake hand uses
  // the line gang crank. Their rolling cuffs end in those same grips.
  auto task=key.substr(0,key.find('/'));
  if(task=="ball")task="blade";
  if(task=="ferry_hand")task="gang";
  if(task=="bore")task="flak"; // the pneumatic carriage uses the AA lever grips
  vector<Mesh> parts(count);
  bool staffed=false;
  for(auto& part:parts){
   part.name=label();part.who=number();
   if(fittings)part.who=part.name.rfind("Field_",0)==0||
      part.name.rfind("ArcadeCableTackle",0)==0||part.name.rfind("QuayTender",0)==0||
      part.name.rfind("LoadingTray",0)==0;
   staffed|=part.who>0;
   part.faces.resize(number());read_all(part.faces.data(),part.faces.size()*sizeof(Face));
   if(!part.faces.empty())part.build(0,part.faces.size());
  }
  // An Issue post has no secondary field hardware. Missing stock
  // on any paid step is a fatal error, including automatic posts.
  bool issue=all&&key.substr(key.find('/')+1)=="Issue";
  if(fittings&&(staffed==issue)){
   fprintf(stderr,"%s: incorrect field kit on this revision\n",key.c_str());
   errors++;
  }
  set<pair<int,int>> found;
  for(tick=0;tick<frames;tick++){
   for(auto& part:parts){part.visible=number();read_all(&part.transform,sizeof(T));}
   if(!staffed)continue;
   for(int i=0;i<count;i++){
    auto& a=parts[i];if(a.who<=0||!a.visible||a.tree.empty())continue;
    for(int j=0;j<count;j++){
     auto& b=parts[j];
     if(!b.visible||b.tree.empty()||a.who==b.who||(b.who>0&&j<=i))continue;
     // Integral fittings bolt above sill height on these two frames.
     // Allow the weld to its own stationary anchor only. Still test
     // against every operator, pulley, chain, cable and travelling part.
     if(fittings&&a.name.rfind("ArcadeCableTackle",0)==0&&
         (b.name.rfind("ArcadeCab",0)==0||b.name.rfind("ArcadeTruss",0)==0))continue;
     if(fittings&&a.name.rfind("QuayTender",0)==0&&b.name.rfind("QuayBank",0)==0)continue;
     // The bore tray has two angle irons welded to the bearing. Keep
     // testing against every moving shaft, the breech and operator.
     if(fittings&&a.name.rfind("LoadingTray",0)==0&&b.name.rfind("Bearing",0)==0)continue;
     // The carried load and control terminate inside the matching palm.
     if(b.who== -a.who&&(a.name=="Grip"||a.name=="Cuff"+task+"0")&&b.name!="CrankStand")continue;
     V hit;tested++;
     if(a.collides(b,hit)&&found.insert({i,j}).second){
      printf("%s %d %d %s %s %.3f %.3f %.3f\n",key.c_str(),tick,a.who,a.name.c_str(),b.name.c_str(),hit.x,hit.y,hit.z);
      errors++;
     }
    }
   }
  }
  cycles++;
 }
 printf("%s inspection: %d configurations, %d pairs, %d failed\n",fittings?"Fitting":"Operator",cycles,tested,errors);
 // A filter can select only automatic crews. Their triggers,
 // release and reset are checked by the live recorder.
 return errors||cycles==0||(!all&&tested==0);
}
int main(int argc,char**argv){
 bool fittings=argc==3&&string(argv[2])=="--fittings";
 bool all=argc==3&&string(argv[2])=="--all-stages";
 if((argc!=2&&!fittings&&!all)||!(in=fopen(argv[1],"rb")))return 2;
 if(!all)return inspect(fittings,false);
 int errors=inspect(true,true);
 rewind(in);
 return inspect(false,true)||errors;
}
