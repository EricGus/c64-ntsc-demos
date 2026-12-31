/* packer for the demo's own format (see eod.py unpack): optimal parse. usage: pack IN OUT  (IN raw data, OUT bit stream without the 3 byte head) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define MAX 70000
static unsigned char s[MAX],out[MAX*2]; static int N;
static const int TAB[8]={4,2,2,2,5,2,2,3};
static int lo[8],hi[8],db[8]; static int M[MAX],L[MAX],Mk[MAX],Ml[MAX],Md[MAX],Lk[MAX],Ld[MAX]; static int glen[300];
static int ml[MAX][4],md[MAX][4],m2[MAX];
static int op,bp,bc;
static void bit(int b){ if(bc==0){bp=op++;out[bp]=0;bc=8;} bc--; out[bp]|=(b&1)<<bc; }
static void gam(int n){ int k=0; while((n>>(k+1)))k++; for(int i=k-1;i>=0;i--){bit(1);bit(n>>i);} if(n<128)bit(0); }
static void dist(int x,int d){ int v[4],st[4],c=0,y=x; for(;;){st[c++]=y; if((y&3)==0)break; y--;} for(int i=c-1;i>=0;i--){ int b=TAB[st[i]]; v[i]=i?d&((1<<b)-1):d; if(i){d>>=b;d--;} } for(int i=0;i<c;i++)for(int j=TAB[st[i]]-1;j>=0;j--)bit(v[i]>>j); }
int main(int a,char**v){ FILE*f=fopen(v[1],"rb"); N=fread(s,1,MAX,f); fclose(f);
 for(int n=1;n<256;n++){int k=0;while(n>>(k+1))k++;glen[n]=2*k+(n<128);}
 for(int x=0;x<8;x++){ int l=0,h=0,y=x,b=0; for(;;){ l=l<<TAB[y]; h=(h<<TAB[y])|((1<<TAB[y])-1); b+=TAB[y]; if((y&3)==0)break; l++;h++;y--; } lo[x]=l;hi[x]=h;db[x]=b; }
 for(int i=0;i<N;i++){ for(int k=0;k<4;k++){ int bl=0,bd=0; for(int d=lo[4+k]?lo[4+k]:1;d<=hi[4+k]&&d<=i;d++){ int n=0; while(n<255&&i+n<N&&s[i+n]==s[i+n-d])n++; if(n>bl){bl=n;bd=d;if(n==255)break;} } ml[i][k]=bl;md[i][k]=bd; }
  m2[i]=0; for(int d=1;d<=hi[3]&&d<=i;d++) if(i+1<N&&s[i]==s[i-d]&&s[i+1]==s[i+1-d]){m2[i]=d;break;} }
 int ec=glen[255]; M[N]=1+ec;Mk[N]=0;L[N]=ec;
 for(int i=N-1;i>=0;i--){ int best=1<<29,bl=0,bd=0;
  for(int k=0;k<4;k++) for(int n=3;n<=ml[i][k];n++){ int c=glen[n-1]+2+db[4+k]+M[i+n]; if(c<best){best=c;bl=n;bd=md[i][k]|(4+k)<<16;} }
  if(m2[i]){ int k=0; while(m2[i]>hi[k])k++; int c=glen[1]+2+db[k]+M[i+2]; if(c<best){best=c;bl=2;bd=m2[i]|k<<16;} }
  L[i]=best;Lk[i]=bl;Ld[i]=bd; M[i]=best+1;Mk[i]=1;
  for(int n=1;n<=255&&i+n<=N;n++){ int c=1+glen[n]+8*n+(n==255?M[i+n]:L[i+n]); if(c<M[i]){M[i]=c;Mk[i]=2;Ml[i]=n;} } }
 int i=0,fresh=1; for(;;){ int kind; if(fresh){ if(i==N){bit(1);gam(255);break;} kind=Mk[i]; bit(kind==1);} else { if(i==N){gam(255);break;} kind=1; }
  if(kind==1){ int n=Lk[i],x=Ld[i]>>16; gam(n-1); bit(x>>1);bit(x); dist(x,Ld[i]&0xffff); i+=n; fresh=1; }
  else { int n=Ml[i]; gam(n); memcpy(out+op,s+i,n); op+=n; i+=n; fresh=n==255; } }
 f=fopen(v[2],"wb"); fwrite(out,1,op,f); fclose(f); return 0; }
